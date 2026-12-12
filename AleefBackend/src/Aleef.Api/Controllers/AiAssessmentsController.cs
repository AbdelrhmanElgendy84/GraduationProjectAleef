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
        "What is the main symptom you noticed on your pet? Please describe it in detail.",
        "When did the symptoms start, and are they getting worse or staying the same?",
        "Is your pet eating and drinking normally? Is there any vomiting or diarrhea?",
        "Is there any difficulty breathing, loss of consciousness, seizures, bleeding, or suspected poisoning?",
        "What is your pet's approximate age and weight, and do they have any chronic conditions or medications?"
    };

    public AiAssessmentsController(
        AleefDbContext db,
        PetTriageService triage)
    {
        _db = db;
        _triage = triage;
    }

    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpPost("start")]
    public async Task<IActionResult> Start(
        StartAssessmentDto dto,
        CancellationToken cancellationToken)
    {
        Guid? resolvedPetId = dto.PetId;
        if (resolvedPetId.HasValue)
        {
            var ownsPet = await _db.Pets.AnyAsync(
                p => p.Id == resolvedPetId.Value && p.UserId == UserId && p.IsActive,
                cancellationToken);
            if (!ownsPet)
                return NotFound(new { message = "Pet not found." });
        }
        else
        {
            resolvedPetId = await _db.Pets
                .Where(p => p.UserId == UserId && p.IsActive)
                .OrderByDescending(p => p.CreatedAt)
                .Select(p => (Guid?)p.Id)
                .FirstOrDefaultAsync(cancellationToken);
        }

        var now = DateTime.UtcNow;
        var hasSubscription = await _db.UserSubscriptions.AnyAsync(
            x => x.UserId == UserId &&
                 x.Status == "Active" &&
                 x.EndsAt > now,
            cancellationToken);

        var monthStart = new DateTime(now.Year, now.Month, 1, 0, 0, 0, DateTimeKind.Utc);
        var monthlyUses = await _db.AiAssessments.CountAsync(
            x => x.UserId == UserId && x.CreatedAt >= monthStart,
            cancellationToken);

        if (!hasSubscription && monthlyUses >= 3)
        {
            return StatusCode(402, new
            {
                message = "You have used all free assessments for this month.",
                requiresSubscription = true
            });
        }

        var assessment = new AiAssessment
        {
            UserId = UserId,
            PetId = resolvedPetId,
            CurrentStep = 0,
            AnswersJson = "{}"
        };
        _db.AiAssessments.Add(assessment);
        await _db.SaveChangesAsync(cancellationToken);

        return Ok(new
        {
            assessment.Id,
            petId = resolvedPetId,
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
            return BadRequest(new { message = "Please enter your answer first." });

        var assessment = await _db.AiAssessments.FirstOrDefaultAsync(
            x => x.Id == id && x.UserId == UserId,
            cancellationToken);
        if (assessment is null)
            return NotFound();
        if (assessment.IsCompleted)
            return BadRequest(new { message = "This assessment is already completed." });

        var answers = JsonSerializer.Deserialize<Dictionary<string, string>>(assessment.AnswersJson)
            ?? new Dictionary<string, string>();
        var step = Math.Clamp(assessment.CurrentStep, 0, Questions.Length - 1);
        answers[$"question_{step + 1}"] = dto.Answer.Trim();
        assessment.AnswersJson = JsonSerializer.Serialize(answers);

        if (PetTriageService.ContainsEmergencyKeyword(dto.Answer))
        {
            assessment.IsCompleted = true;
            assessment.IsEmergency = true;
            assessment.Urgency = "Emergency";
            assessment.Summary = "Potential emergency sign detected.";
            assessment.Recommendation =
                "Head to the nearest emergency veterinary clinic immediately. "
                + "Do not give food or medication, and transport your pet calmly and safely.";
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

        var petInformation = "No pet selected";
        if (assessment.PetId.HasValue)
        {
            var pet = await _db.Pets
                .AsNoTracking()
                .FirstOrDefaultAsync(
                    p => p.Id == assessment.PetId && p.UserId == UserId,
                    cancellationToken);
            if (pet is not null)
            {
                petInformation =
                    $"Name: {pet.Name}, Species: {pet.Species}, "
                    + $"Breed: {pet.Breed ?? "Unspecified"}, "
                    + $"Gender: {pet.Gender}, "
                    + $"Weight: {(pet.WeightKg.HasValue ? $"{pet.WeightKg} kg" : "Unspecified")}"
                    + (string.IsNullOrWhiteSpace(pet.Allergies) ? "" : $", Allergies: {pet.Allergies}")
                    + (string.IsNullOrWhiteSpace(pet.ChronicConditions) ? "" : $", Chronic: {pet.ChronicConditions}");
            }
        }

        var result = await _triage.AnalyzeAsync(petInformation, answers, cancellationToken);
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
    public async Task<IActionResult> Get(Guid id, CancellationToken cancellationToken)
    {
        var assessment = await _db.AiAssessments
            .AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId, cancellationToken);
        return assessment is null ? NotFound() : Ok(ToResult(assessment));
    }

    [HttpGet("history")]
    public async Task<IActionResult> History(CancellationToken cancellationToken)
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
