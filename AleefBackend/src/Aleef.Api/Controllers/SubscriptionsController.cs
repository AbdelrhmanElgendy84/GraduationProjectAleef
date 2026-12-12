using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record CreateCheckoutDto(string PlanCode);
public record ConfirmMockPaymentDto(Guid TransactionId, bool Success);
[Authorize]
[ApiController]
[Route("api/subscriptions")]
public class SubscriptionsController : ControllerBase
{
private readonly AleefDbContext _db;
private readonly IConfiguration _configuration;
public SubscriptionsController(
AleefDbContext db,
IConfiguration configuration)
{
_db = db;
_configuration = configuration;
}
private Guid UserId =>
Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
private decimal WeeklyPrice =>
decimal.TryParse(
_configuration["Subscriptions:WeeklyPrice"],
out var value)
? value
: 49m;
private decimal MonthlyPrice =>
decimal.TryParse(
_configuration["Subscriptions:MonthlyPrice"],
out var value)
? value
: 149m;
[AllowAnonymous]
[HttpGet("plans")]
public IActionResult Plans()
{
return Ok(new object[]
{
new
{
code = "free",
nameAr = "Free",
nameEn = "Free",
durationDays = 0,
price = 0m,
currency = "EGP",
aiLimit = 3,
features = new[]
{
"3 AI assessments per month",
"Clinic appointment booking",
"Pet profile management"
}
},
new
{
code = "weekly",
nameAr = "Weekly",
nameEn = "Weekly",
durationDays = 7,
price = WeeklyPrice,
currency = "EGP",
aiLimit = 30,
features = new[]
{
"30 AI assessments",
"Priority support",
"Full AI assessment history"
}
},
new
{
code = "monthly",
nameAr = "Monthly",
nameEn = "Monthly",
durationDays = 30,
price = MonthlyPrice,
currency = "EGP",
aiLimit = 150,
features = new[]
{
"150 AI assessments",
"Priority support",
"Full AI assessment history",
"Health reports"
}
}
});
}
[HttpGet("current")]
public async Task<IActionResult> Current(
CancellationToken cancellationToken)
{
var now = DateTime.UtcNow;
var subscription = await _db.UserSubscriptions
.AsNoTracking()
.Where(x => x.UserId == UserId &&
x.Status == "Active" &&
x.EndsAt > now)
.OrderByDescending(x => x.EndsAt)
.FirstOrDefaultAsync(cancellationToken);
if (subscription is null)
{
return Ok(new
{
active = false,
planCode = "free",
endsAt = (DateTime?)null
});
}
return Ok(new
{
active = true,
subscription.Id,
subscription.PlanCode,
subscription.StartsAt,
subscription.EndsAt,
subscription.Price,
subscription.Currency,
daysLeft = Math.Max(
0,
(int)Math.Ceiling(
(subscription.EndsAt - now).TotalDays))
});
}
[HttpPost("checkout")]
public async Task<IActionResult> Checkout(
CreateCheckoutDto dto,
CancellationToken cancellationToken)
{
var plan = dto.PlanCode.Trim().ToLowerInvariant();
if (plan is not ("weekly" or "monthly"))
{
return BadRequest(new
{
message = "Plan must be weekly or monthly."
});
}
var amount = plan == "weekly"
? WeeklyPrice
: MonthlyPrice;
var transaction = new PaymentTransaction
{
UserId = UserId,
Provider = "Mock",
PlanCode = plan,
Amount = amount,
Currency = "EGP",
Status = "Pending",
CheckoutToken =
Convert.ToHexString(
System.Security.Cryptography.RandomNumberGenerator
.GetBytes(24))
};
_db.PaymentTransactions.Add(transaction);
await _db.SaveChangesAsync(cancellationToken);
return Ok(new
{
transaction.Id,
transaction.PlanCode,
transaction.Amount,
transaction.Currency,
transaction.CheckoutToken,
provider = "Mock",
requiresCardData = false
});
}
[HttpPost("confirm-mock")]
public async Task<IActionResult> ConfirmMock(
ConfirmMockPaymentDto dto,
CancellationToken cancellationToken)
{
var transaction = await _db.PaymentTransactions
.FirstOrDefaultAsync(
x => x.Id == dto.TransactionId &&
x.UserId == UserId,
cancellationToken);
if (transaction is null)
return NotFound();
if (transaction.Status == "Paid")
{
return BadRequest(new
{
message = "This payment has already been confirmed."
});
}
if (!dto.Success)
{
transaction.Status = "Failed";
transaction.FailureReason =
"Mock payment was declined.";
await _db.SaveChangesAsync(cancellationToken);
return BadRequest(new
{
message = "Mock payment failed."
});
}
transaction.Status = "Paid";
transaction.PaidAt = DateTime.UtcNow;
transaction.ProviderReference =
$"MOCK-{DateTime.UtcNow:yyyyMMddHHmmss}";
var now = DateTime.UtcNow;
var latestSubscription = await _db.UserSubscriptions
.Where(x => x.UserId == UserId &&
x.Status == "Active" &&
x.EndsAt > now)
.OrderByDescending(x => x.EndsAt)
.FirstOrDefaultAsync(cancellationToken);
var startsAt = latestSubscription?.EndsAt ?? now;
var durationDays =
transaction.PlanCode == "weekly" ? 7 : 30;
var subscription = new UserSubscription
{
UserId = UserId,
PlanCode = transaction.PlanCode,
Status = "Active",
Price = transaction.Amount,
Currency = transaction.Currency,
StartsAt = startsAt,
EndsAt = startsAt.AddDays(durationDays),
PaymentTransactionId = transaction.Id,
AutoRenew = false
};
_db.UserSubscriptions.Add(subscription);
await _db.SaveChangesAsync(cancellationToken);
return Ok(new
{
message = "Payment confirmed and subscription activated.",
transactionId = transaction.Id,
subscription.Id,
subscription.PlanCode,
subscription.StartsAt,
subscription.EndsAt
});
}
[HttpGet("payments")]
public async Task<IActionResult> Payments(
CancellationToken cancellationToken)
{
var rows = await _db.PaymentTransactions
.AsNoTracking()
.Where(x => x.UserId == UserId)
.OrderByDescending(x => x.CreatedAt)
.Take(50)
.Select(x => new
{
x.Id,
x.PlanCode,
x.Amount,
x.Currency,
x.Status,
x.Provider,
x.ProviderReference,
x.CreatedAt,
x.PaidAt
})
.ToListAsync(cancellationToken);
return Ok(rows);
}
}
