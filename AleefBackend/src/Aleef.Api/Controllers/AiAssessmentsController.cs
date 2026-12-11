using System.Security.Claims;
using System.Text.Json;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record StartAssessmentDto(Guid? PetId);
public record AssessmentAnswerDto(string Answer);
[Authorize]
[ApiController]
[Route("api/ai-assessments")]
public class AiAssessmentsController : ControllerBase
{
private readonly AleefDbContext _db;
private readonly PetTriageService _triage;
private static readonly string[] Questions =
{
"ﻞﻴﺼﻔﺘﻟﺎﺑ ﻪﻔﺻوا ؟ﻚﻧاﻮﻴﺣ ﻰﻠﻋ ﻪُﻈﺣﻼﻣ ﻲﻠﻟا ﻲﺳﺎﺳﻷا ضﺮﻌﻟا ﻪﻳإ.",
"؟ﺔﺘﺑﺎﺛ ﻻو ﺪﻳﺰﺘﺑ ﻞﻫو ؟ﻰﺘﻣإ ﻦﻣ تأﺪﺑ ضاﺮﻋﻷا",
"؟لﺎﻬﺳإ وأ ءﻲﻗ ﻲﻓ ؟ﻲﻌﻴﺒﻃ بﺮﺸﻴﺑو ﻞﻛﺎﻴﺑ ﻚﻧاﻮﻴﺣ",
"؟ﻢﻤﺴﺗ هﺎﺒﺘﺷا وأ ﻒﻳﺰﻧ ،تﺎﺠﻨﺸﺗ ،ﻲﻋو ناﺪﻘﻓ ،ﺲﻔﻨﺗ ﺔﺑﻮﻌﺻ ﻲﻓ ﻞﻫ",
"ﺎﻫﺪﺧﺎﻴﺑ ﺔﻳودأ وأ ﺔﻨﻣﺰﻣ ضاﺮﻣأ يأو ،ﻲﺒﻳﺮﻘﺘﻟا نزﻮﻟاو ﺮﻤﻌﻟا ﺐﺘﻛا."
};
public AiAssessmentsController(
AleefDbContext db,
PetTriageService triage)
{
_db = db;
_triage = triage;
}
private Guid UserId =>
Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
[HttpPost("start")]
public async Task<IActionResult> Start(
StartAssessmentDto dto,
CancellationToken cancellationToken)
{
if (dto.PetId.HasValue)
{
var ownsPet = await _db.Pets.AnyAsync(
p => p.Id == dto.PetId.Value && p.UserId == UserId,
cancellationToken);
if (!ownsPet)
return NotFound(new { message = "دﻮﺟﻮﻣ ﺮﻴﻏ ناﻮﻴﺤﻟا" });
}
var now = DateTime.UtcNow;
var hasSubscription = await _db.UserSubscriptions.AnyAsync(
x => x.UserId == UserId &&
x.Status == "Active" &&
x.EndsAt > now,
cancellationToken);
var monthStart = new DateTime(
now.Year,
now.Month,
1,
0,
0,
0,
DateTimeKind.Utc);
var monthlyUses = await _db.AiAssessments.CountAsync(
x => x.UserId == UserId &&
x.CreatedAt >= monthStart,
cancellationToken);
if (!hasSubscription && monthlyUses >= 3)
{
return StatusCode(402, new
{
message = "ﺮﻬﺸﻟا اﺬﻬﻟ ﺔﻴﻧﺎﺠﻤﻟا تﺎﻤﻴﻴﻘﺘﻟا ﺖﻣﺪﺨﺘﺳا",
requiresSubscription = true
});
}
var assessment = new AiAssessment
{
UserId = UserId,
PetId = dto.PetId,
CurrentStep = 0,
AnswersJson = "{}"
};
_db.AiAssessments.Add(assessment);
await _db.SaveChangesAsync(cancellationToken);
return Ok(new
{
assessment.Id,
question = Questions[0],
currentStep = 1,
totalSteps = Questions.Length,
completed = false
});
}
[HttpPost("{id:guid}/answer")]
public async Task<IActionResult> Answer(
Guid id,
AssessmentAnswerDto dto,
CancellationToken cancellationToken)
{
if (string.IsNullOrWhiteSpace(dto.Answer))
return BadRequest(new { message = "لوﻷا ﻚﺘﺑﺎﺟإ ﺐﺘﻛا" });
var assessment = await _db.AiAssessments.FirstOrDefaultAsync(
x => x.Id == id && x.UserId == UserId,
cancellationToken);
if (assessment is null)
return NotFound();
if (assessment.IsCompleted)
return BadRequest(new { message = "ﻞﻌﻔﻟﺎﺑ ﻞﻤﺘﻜﻣ ﻢﻴﻴﻘﺘﻟا" });
var answers =
JsonSerializer.Deserialize<Dictionary<string, string>>(
assessment.AnswersJson)
?? new Dictionary<string, string>();
var step = Math.Clamp(
assessment.CurrentStep,
0,
Questions.Length - 1);
answers[$"question_{step + 1}"] = dto.Answer.Trim();
assessment.AnswersJson = JsonSerializer.Serialize(answers);
if (PetTriageService.ContainsEmergencyKeyword(dto.Answer))
{
assessment.IsCompleted = true;
assessment.IsEmergency = true;
assessment.Urgency = "Emergency";
assessment.Summary = "ﺔﻠﻤﺘﺤﻣ ئراﻮﻃ ﺔﻣﻼﻋ فﺎﺸﺘﻛا ﻢﺗ.";
assessment.Recommendation =
"ﺔﻳﺮﻄﻴﺑ ئراﻮﻃ بﺮﻗﻷ اًرﻮﻓ ﻪﺠﺗا. "
+ "نﺎﻣﺄﺑ ناﻮﻴﺤﻟا ﻞﻘﻧاو ءاود وأ ﻞﻛأ ﺶﻣﺪﻘﺘﻣ.";
assessment.CompletedAt = DateTime.UtcNow;
await _db.SaveChangesAsync(cancellationToken);
return Ok(ToResult(assessment));
}
assessment.CurrentStep++;
if (assessment.CurrentStep < Questions.Length)
{
await _db.SaveChangesAsync(cancellationToken);
return Ok(new
{
assessment.Id,
question = Questions[assessment.CurrentStep],
currentStep = assessment.CurrentStep + 1,
totalSteps = Questions.Length,
completed = false
});
}
var petInformation = "ناﻮﻴﺣ رﺎﻴﺘﺧا ﻢﺘﻳ ﻢﻟ";
if (assessment.PetId.HasValue)
{
var pet = await _db.Pets
.AsNoTracking()
.FirstOrDefaultAsync(
p => p.Id == assessment.PetId &&
p.UserId == UserId,
cancellationToken);
if (pet is not null)
{
petInformation =
$"ﻢﺳﻻا: {pet.Name}, عﻮﻨﻟا: {pet.Species}, "
+ $"ﺔﻟﻼﺴﻟا: {pet.Breed ?? "ةدﺪﺤﻣ ﺮﻴﻏ"}, "
+ $"نزﻮﻟا: {pet.WeightKg?.ToString() ?? "دﺪﺤﻣ ﺮﻴﻏ"} ﻢﺠﻛ";
}
}
var result = await _triage.AnalyzeAsync(
petInformation,
answers,
cancellationToken);
assessment.Summary = result.Summary;
assessment.Urgency = result.Urgency;
assessment.Recommendation = result.Recommendation;
assessment.IsEmergency = result.IsEmergency;
assessment.IsCompleted = true;
assessment.CompletedAt = DateTime.UtcNow;
await _db.SaveChangesAsync(cancellationToken);
return Ok(new
{
assessment.Id,
completed = true,
result.Summary,
result.Urgency,
result.Recommendation,
result.ShouldBook,
result.IsEmergency
});
}
[HttpGet("{id:guid}")]
public async Task<IActionResult> Get(
Guid id,
CancellationToken cancellationToken)
{
var assessment = await _db.AiAssessments
.AsNoTracking()
.FirstOrDefaultAsync(
x => x.Id == id && x.UserId == UserId,
cancellationToken);
return assessment is null
? NotFound()
: Ok(ToResult(assessment));
}
[HttpGet("history")]
public async Task<IActionResult> History(
CancellationToken cancellationToken)
{
var rows = await _db.AiAssessments
.AsNoTracking()
.Where(x => x.UserId == UserId)
.OrderByDescending(x => x.CreatedAt)
.Take(30)
.Select(x => new
{
x.Id,
x.PetId,
x.Summary,
x.Urgency,
x.IsEmergency,
x.IsCompleted,
x.CreatedAt
})
.ToListAsync(cancellationToken);
return Ok(rows);
}
private static object ToResult(AiAssessment x) => new
{
x.Id,
completed = x.IsCompleted,
x.Summary,
x.Urgency,
x.Recommendation,
x.IsEmergency,
shouldBook = x.Urgency is "Medium" or "High" or "Emergency"
};
}
