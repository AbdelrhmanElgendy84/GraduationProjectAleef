using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record CreateBookingDto(Guid PetId, Guid ClinicId, Guid ServiceId,
   Guid? DoctorId, DateTime ScheduledAt, string? Notes, Guid? FromAiConversationId);
[Authorize]
[ApiController]
[Route("api/bookings")]
public class BookingsController : ControllerBase
{
   private readonly AleefDbContext _db;
   public BookingsController(AleefDbContext db) => _db = db;
   private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
   [HttpPost]
   public async Task<IActionResult> Create(CreateBookingDto dto)
   {
      var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == dto.PetId && p.UserId
== UserId);
      if (pet is null) return BadRequest(new { message = "Pet not found." });
      var service = await _db.ClinicServices.FindAsync(dto.ServiceId);
      if (service is null) return BadRequest(new { message = "Service not found." });
      var conflict = await _db.Bookings.AnyAsync(b =>
         b.ClinicId == dto.ClinicId &&
         b.ScheduledAt == dto.ScheduledAt &&
         b.Status != BookingStatus.Cancelled);
      if (conflict) return BadRequest(new { message = "This time slot is already booked. Please choose another time." });
      var count = await _db.Bookings.CountAsync();
      var booking = new Booking
      {
         BookingNumber = $"ALF-{DateTime.UtcNow:yyyyMM}-{count + 1:D5}",
         UserId = UserId,
         PetId = dto.PetId,
         ClinicId = dto.ClinicId,
         DoctorId = dto.DoctorId,
         ServiceId = dto.ServiceId,
         ScheduledAt = dto.ScheduledAt,
         DurationMinutes = service.DurationMinutes,
         TotalPrice = service.Price,
         Notes = dto.Notes,
         FromAiConversationId = dto.FromAiConversationId,
         Status = BookingStatus.Pending
      };
      _db.Bookings.Add(booking);
      _db.Notifications.Add(new Notification
      {
         UserId = UserId,
         Title = "Booking Created",
         Body = $"Your booking {booking.BookingNumber} is pending confirmation.",
         Type = "Booking",
         RelatedId = booking.Id
      });
      if (dto.FromAiConversationId is not null)
      {
         var conv = await _db.AiConversations.FindAsync(dto.FromAiConversationId);
         if (conv is not null) conv.IsEscalatedToBooking = true;
      }
      await _db.SaveChangesAsync();
      return Ok(booking);
   }
   [HttpGet]
   public async Task<IActionResult> MyBookings([FromQuery] string? status)
   {
      var q = _db.Bookings
         .Include(b => b.Pet)
         .Include(b => b.Clinic)
         .Include(b => b.Doctor)
         .Include(b => b.Service)
         .Where(b => b.UserId == UserId);
      if (Enum.TryParse<BookingStatus>(status, true, out var s))
         q = q.Where(b => b.Status == s);
      var list = await q.OrderByDescending(b => b.ScheduledAt).ToListAsync();
      return Ok(list.Select(b => new
      {
         b.Id, b.BookingNumber, b.ScheduledAt, b.TotalPrice,
         Status = b.Status.ToString(),
         PaymentStatus = b.PaymentStatus.ToString(),
         Pet = new { b.Pet.Id, b.Pet.Name, b.Pet.Species, b.Pet.ImageUrl },
         Clinic = new { b.Clinic.Id, b.Clinic.Name, b.Clinic.Address,
b.Clinic.PhoneNumber,
                    b.Clinic.Latitude, b.Clinic.Longitude },
         Doctor = b.Doctor == null ? null : new { b.Doctor.Id, b.Doctor.FullName,
b.Doctor.Specialization },
         Service = new { b.Service.Id, b.Service.NameAr, b.Service.NameEn, b.Service.Price }
      }));
   }
   [HttpGet("{id:guid}")]
   public async Task<IActionResult> Details(Guid id)
   {
      var b = await _db.Bookings
         .Include(x => x.Pet).Include(x => x.Clinic)
         .Include(x => x.Doctor).Include(x => x.Service)
         .Include(x => x.MedicalRecord)
         .FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
      return b is null ? NotFound() : Ok(b);
   }
   [HttpPatch("{id:guid}/cancel")]
   public async Task<IActionResult> Cancel(Guid id, [FromBody] CancelDto dto)
   {
      var b = await _db.Bookings.FirstOrDefaultAsync(x => x.Id == id && x.UserId ==
UserId);
      if (b is null) return NotFound();
      if (b.Status is BookingStatus.Completed or BookingStatus.Cancelled)
         return BadRequest(new { message = "This booking cannot be cancelled." });
      b.Status = BookingStatus.Cancelled;
      b.CancelReason = dto.Reason;
      await _db.SaveChangesAsync();
      return Ok(new { message = "Booking cancelled." });
   }
}
public record CancelDto(string? Reason);
