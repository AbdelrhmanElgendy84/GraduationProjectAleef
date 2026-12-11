using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
[ApiController]
[Route("api/clinics")]
public class ClinicsController : ControllerBase
{
   private readonly AleefDbContext _db;
   public ClinicsController(AleefDbContext db) => _db = db;
   /// <summary>Nearby clinics sorted by distance from the given coordinates.</summary>
   [HttpGet("nearby")]
   public async Task<IActionResult> Nearby(
      [FromQuery] double lat,
      [FromQuery] double lng,
      [FromQuery] double radiusKm = 25,
      [FromQuery] bool emergencyOnly = false)
   {
      var clinics = await _db.Clinics
         .Where(c => c.IsActive && (!emergencyOnly || c.IsEmergency24h))
         .ToListAsync();
      var result = clinics
         .Select(c => new
         {
            c.Id, c.Name, c.Address, c.City, c.PhoneNumber, c.ImageUrl,
            c.Latitude, c.Longitude, c.IsEmergency24h, c.HasHomeVisit,
            c.AverageRating, c.TotalReviews,
            OpenTime = c.OpenTime.ToString(@"hh\:mm"),
            CloseTime = c.CloseTime.ToString(@"hh\:mm"),
            DistanceKm = GeoHelper.DistanceKm(lat, lng, c.Latitude, c.Longitude)
         })
         .Where(c => c.DistanceKm <= radiusKm)
         .OrderBy(c => c.DistanceKm)
         .ToList();
      return Ok(result);
   }
   [HttpGet]
   public async Task<IActionResult> All([FromQuery] string? city, [FromQuery] string?
search)
   {
      var q = _db.Clinics.Where(c => c.IsActive);
      if (!string.IsNullOrWhiteSpace(city))
         q = q.Where(c => c.City == city);
      if (!string.IsNullOrWhiteSpace(search))
         q = q.Where(c => c.Name.Contains(search) || c.Address.Contains(search));
      return Ok(await q.OrderByDescending(c => c.AverageRating).ToListAsync());
   }
   [HttpGet("{id:guid}")]
   public async Task<IActionResult> Details(Guid id)
   {
      var clinic = await _db.Clinics
         .Include(c => c.Doctors)
         .Include(c => c.Services.Where(s => s.IsActive))
         .FirstOrDefaultAsync(c => c.Id == id);
      return clinic is null ? NotFound() : Ok(clinic);
   }
   [HttpGet("{id:guid}/slots")]
   public async Task<IActionResult> Slots(Guid id, [FromQuery] DateTime date)
   {
      var clinic = await _db.Clinics.FindAsync(id);
      if (clinic is null) return NotFound();
      var taken = await _db.Bookings
         .Where(b => b.ClinicId == id
               && b.ScheduledAt.Date == date.Date
               && b.Status != Domain.Enums.BookingStatus.Cancelled)
         .Select(b => b.ScheduledAt)
         .ToListAsync();
      var slots = new List<object>();
      var cursor = date.Date + clinic.OpenTime;
      var end = date.Date + clinic.CloseTime;
      while (cursor < end)
      {
         slots.Add(new
         {
            time = cursor.ToString("HH:mm"),
            dateTime = cursor,
            isAvailable = !taken.Contains(cursor) && cursor > DateTime.Now
         });
         cursor = cursor.AddMinutes(clinic.SlotDurationMinutes);
      }
      return Ok(slots);
   }
}
