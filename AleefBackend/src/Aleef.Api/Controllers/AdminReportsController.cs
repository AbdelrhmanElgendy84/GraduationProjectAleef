using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
[Authorize(Policy = "AdminOnly")]
[ApiController]
[Route("api/admin/reports")]
public class AdminReportsController : ControllerBase
{
private readonly AleefDbContext _db;
public AdminReportsController(AleefDbContext db) => _db = db;
/// <summary>Bookings and revenue per day for the last N days.</summary>
[HttpGet("daily")]
public async Task<IActionResult> Daily([FromQuery] int days = 14)
{
var from = DateTime.Today.AddDays(-days + 1);
var raw = await _db.Bookings
.Where(b => b.ScheduledAt >= from)
.GroupBy(b => b.ScheduledAt.Date)
.Select(g => new
{
Date = g.Key,
Count = g.Count(),
Revenue = g.Where(x => x.PaymentStatus == PaymentStatus.Paid)
.Sum(x => (decimal?)x.TotalPrice) ?? 0
})
.ToListAsync();
var series = Enumerable.Range(0, days).Select(i =>
{
var d = from.AddDays(i);
var row = raw.FirstOrDefault(r => r.Date == d);
return new
{
date = d.ToString("yyyy-MM-dd"),
label = d.ToString("dd/MM"),
bookings = row?.Count ?? 0,
revenue = row?.Revenue ?? 0
};
});
return Ok(series);
}
/// <summary>Top services by booking count.</summary>
[HttpGet("services")]
public async Task<IActionResult> Services()
=> Ok(await _db.Bookings
.Include(b => b.Service)
.GroupBy(b => b.Service.NameEn ?? b.Service.NameAr)
.Select(g => new
{
service = g.Key,
count = g.Count(),
revenue = g.Where(x => x.PaymentStatus == PaymentStatus.Paid)
.Sum(x => (decimal?)x.TotalPrice) ?? 0
})
.OrderByDescending(x => x.count)
.ToListAsync());
/// <summary>Performance per clinic.</summary>
[HttpGet("clinics")]
public async Task<IActionResult> Clinics()
=> Ok(await _db.Clinics
.Select(c => new
{
c.Id, c.Name, c.City, c.AverageRating, c.TotalReviews,
bookings = c.Bookings.Count(),
completed = c.Bookings.Count(b => b.Status == BookingStatus.Completed),
cancelled = c.Bookings.Count(b => b.Status == BookingStatus.Cancelled),
revenue = c.Bookings
.Where(b => b.PaymentStatus == PaymentStatus.Paid)
.Sum(b => (decimal?)b.TotalPrice) ?? 0
})
.OrderByDescending(x => x.bookings)
.ToListAsync());
/// <summary>AI triage breakdown by urgency level.</summary>
[HttpGet("ai-urgency")]
public async Task<IActionResult> AiUrgency()
{
var rows = await _db.AiConversations
.GroupBy(c => c.Urgency)
.Select(g => new { urgency = g.Key, count = g.Count() })
.ToListAsync();
var all = Enum.GetValues<UrgencyLevel>().Select(u => new
{
urgency = u.ToString(),
label = u switch
{
UrgencyLevel.Emergency => "Emergency",
UrgencyLevel.High => "High",
UrgencyLevel.Medium => "Medium",
_ => "Low"
},
count = rows.FirstOrDefault(r => r.urgency == u)?.count ?? 0
});
var escalated = await _db.AiConversations
.CountAsync(c => c.IsEscalatedToBooking);
return Ok(new { breakdown = all, escalatedToBooking = escalated });
}
/// <summary>Species distribution across all registered pets.</summary>
[HttpGet("species")]
public async Task<IActionResult> Species()
=> Ok(await _db.Pets
.Where(p => p.IsActive)
.GroupBy(p => p.Species)
.Select(g => new { species = g.Key, count = g.Count() })
.OrderByDescending(x => x.count)
.ToListAsync());
/// <summary>Booking status distribution.</summary>
[HttpGet("statuses")]
public async Task<IActionResult> Statuses()
{
var rows = await _db.Bookings
.GroupBy(b => b.Status)
.Select(g => new { status = g.Key, count = g.Count() })
.ToListAsync();
return Ok(rows.Select(r => new
{
status = r.status.ToString(),
label = r.status switch
{
BookingStatus.Pending => "Pending",
BookingStatus.Confirmed => "Confirmed",
BookingStatus.Completed => "Completed",
BookingStatus.Cancelled => "Cancelled",
_ => "No Show"
},
r.count
}));
}
}
