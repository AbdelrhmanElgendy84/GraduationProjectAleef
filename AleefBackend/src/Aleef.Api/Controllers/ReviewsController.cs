using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record CreateReviewDto(Guid BookingId, int Rating, string? Comment);
[Authorize]
[ApiController]
[Route("api/reviews")]
public class ReviewsController : ControllerBase
{
private readonly AleefDbContext _db;
public ReviewsController(AleefDbContext db) => _db = db;
private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
[HttpPost]
public async Task<IActionResult> Create(CreateReviewDto dto)
{
if (dto.Rating is < 1 or > 5)
return BadRequest(new { message = "Rating must be between 1 and 5." });
var booking = await _db.Bookings
.FirstOrDefaultAsync(b => b.Id == dto.BookingId && b.UserId == UserId);
if (booking is null) return NotFound();
if (booking.Status != BookingStatus.Completed)
return BadRequest(new { message = "Reviews are only available after the visit is completed." });
if (await _db.Reviews.AnyAsync(r => r.BookingId == dto.BookingId))
return BadRequest(new { message = "This visit has already been reviewed." });
var review = new Review
{
BookingId = booking.Id,
UserId = UserId,
ClinicId = booking.ClinicId,
Rating = dto.Rating,
Comment = dto.Comment
};
_db.Reviews.Add(review);
await _db.SaveChangesAsync();
var clinic = await _db.Clinics.FindAsync(booking.ClinicId);
if (clinic is not null)
{
var stats = await _db.Reviews
.Where(r => r.ClinicId == clinic.Id)
.GroupBy(r => 1)
.Select(g => new { Avg = g.Average(x => (double)x.Rating), Count = g.Count()
})
.FirstAsync();
clinic.AverageRating = Math.Round((decimal)stats.Avg, 2);
clinic.TotalReviews = stats.Count;
await _db.SaveChangesAsync();
}
return Ok(new { review.Id, message = "Thank you for your review!" });
}
[HttpGet("clinics/{clinicId:guid}")]
[AllowAnonymous]
public async Task<IActionResult> ClinicReviews(Guid clinicId)
=> Ok(await _db.Reviews
.Where(r => r.ClinicId == clinicId)
.Include(r => r.User)
.OrderByDescending(r => r.CreatedAt)
.Take(50)
.Select(r => new
{
r.Id, r.Rating, r.Comment, r.CreatedAt,
userName = r.User.FullName
})
.ToListAsync());
[HttpGet("mine")]
public async Task<IActionResult> Mine()
=> Ok(await _db.Reviews
.Where(r => r.UserId == UserId)
.Include(r => r.Clinic)
.OrderByDescending(r => r.CreatedAt)
.Select(r => new
{
r.Id, r.Rating, r.Comment, r.CreatedAt,
r.BookingId, clinic = r.Clinic.Name
})
.ToListAsync());
[HttpGet("recent")]
[AllowAnonymous]
public async Task<IActionResult> Recent()
=> Ok(await _db.Reviews
.Include(r => r.User)
.Include(r => r.Clinic)
.OrderByDescending(r => r.CreatedAt)
.Take(10)
.Select(r => new
{
r.Id, r.Rating, r.Comment, r.CreatedAt,
userName = r.User.FullName,
clinicName = r.Clinic.Name
})
.ToListAsync());
}
