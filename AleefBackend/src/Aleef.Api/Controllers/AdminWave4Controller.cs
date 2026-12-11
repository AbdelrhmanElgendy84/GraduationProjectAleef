using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
[Authorize(Policy = "AdminOnly")]
[ApiController]
[Route("api/admin/wave4")]
public class AdminWave4Controller : ControllerBase
{
private readonly AleefDbContext _db;
public AdminWave4Controller(AleefDbContext db)
{
_db = db;
}
[HttpGet("dashboard")]
public async Task<IActionResult> Dashboard(
CancellationToken cancellationToken)
{
var now = DateTime.UtcNow;
var activeSubscriptions =
await _db.UserSubscriptions.CountAsync(
x => x.Status == "Active" && x.EndsAt > now,
cancellationToken);
var weeklySubscriptions =
await _db.UserSubscriptions.CountAsync(
x => x.PlanCode == "weekly",
cancellationToken);
var monthlySubscriptions =
await _db.UserSubscriptions.CountAsync(
x => x.PlanCode == "monthly",
cancellationToken);
var paidRevenue =
await _db.PaymentTransactions
.Where(x => x.Status == "Paid")
.SumAsync(x => (decimal?)x.Amount, cancellationToken)
?? 0m;
var totalAssessments =
await _db.AiAssessments.CountAsync(cancellationToken);
var emergencyAssessments =
await _db.AiAssessments.CountAsync(
x => x.IsEmergency,
cancellationToken);
return Ok(new
{
activeSubscriptions,
weeklySubscriptions,
monthlySubscriptions,
paidRevenue,
currency = "EGP",
totalAssessments,
emergencyAssessments
});
}
[HttpGet("payments")]
public async Task<IActionResult> Payments(
CancellationToken cancellationToken)
{
var rows = await _db.PaymentTransactions
.AsNoTracking()
.OrderByDescending(x => x.CreatedAt)
.Take(200)
.Select(x => new
{
x.Id,
x.UserId,
x.PlanCode,
x.Amount,
x.Currency,
x.Provider,
x.Status,
x.ProviderReference,
x.CreatedAt,
x.PaidAt
})
.ToListAsync(cancellationToken);
return Ok(rows);
}
[HttpGet("ai-emergencies")]
public async Task<IActionResult> AiEmergencies(
CancellationToken cancellationToken)
{
var rows = await _db.AiAssessments
.AsNoTracking()
.Where(x => x.IsEmergency)
.OrderByDescending(x => x.CreatedAt)
.Take(100)
.Select(x => new
{
x.Id,
x.UserId,
x.PetId,
x.Summary,
x.Urgency,
x.CreatedAt
})
.ToListAsync(cancellationToken);
return Ok(rows);
}
}
