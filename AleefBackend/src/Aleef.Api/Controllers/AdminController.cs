using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
[Authorize(Policy = "AdminOnly")]
[ApiController]
[Route("api/admin")]
public class AdminController : ControllerBase
{
   private readonly AleefDbContext _db;
   public AdminController(AleefDbContext db) => _db = db;
   [HttpGet("dashboard")]
   public async Task<IActionResult> Dashboard()
   {
      var today = DateTime.Today;
      return Ok(new
      {
         totalUsers = await _db.Users.CountAsync(u => u.Role == UserRole.User),
         totalPets  = await _db.Pets.CountAsync(p => p.IsActive),
         totalClinics = await _db.Clinics.CountAsync(c => c.IsActive),
         totalBookings = await _db.Bookings.CountAsync(),
         todayBookings = await _db.Bookings.CountAsync(b => b.ScheduledAt.Date ==
today),
         pendingBookings= await _db.Bookings.CountAsync(b => b.Status ==
BookingStatus.Pending),
         totalRevenue = await _db.Bookings
                        .Where(b => b.PaymentStatus == PaymentStatus.Paid)
                        .SumAsync(b => (decimal?)b.TotalPrice) ?? 0,
         aiConversations= await _db.AiConversations.CountAsync(),
         urgentAiCases = await _db.AiConversations.CountAsync(c =>
c.IsFlaggedForReview),
         totalMedicines = await _db.Medicines.CountAsync(m => m.IsActive),
         pharmacyOrders = await _db.PharmacyOrders.CountAsync(),
         pharmacyRevenue = await _db.PharmacyOrders
                        .Where(o => o.Status != "Cancelled")
                        .SumAsync(o => (decimal?)o.TotalAmount) ?? 0
      });
   }
   [HttpGet("users")]
   public async Task<IActionResult> Users([FromQuery] string? search, [FromQuery] int
page = 1)
   {
      var q = _db.Users.Where(u => u.Role == UserRole.User);
      if (!string.IsNullOrWhiteSpace(search))
         q = q.Where(u => u.FullName.Contains(search)
                   || u.Email.Contains(search)
                   || u.PhoneNumber.Contains(search));
      var total = await q.CountAsync();
      var users = await q
         .OrderByDescending(u => u.CreatedAt)
         .Skip((page - 1) * 20).Take(20)
         .Select(u => new
         {
            u.Id, u.FullName, u.Email, u.PhoneNumber, u.City,
            u.AvatarUrl, u.IsBlocked, u.CreatedAt,
            petsCount = u.Pets.Count(p => p.IsActive),
            bookingsCount = u.Bookings.Count()
         })
         .ToListAsync();
      return Ok(new { total, page, users });
   }
   [HttpGet("users/{id:guid}")]
   public async Task<IActionResult> UserDetails(Guid id)
   {
      var user = await _db.Users
         .Include(u => u.Pets)
         .Include(u => u.Bookings).ThenInclude(b => b.Clinic)
         .Include(u => u.AiConversations)
         .FirstOrDefaultAsync(u => u.Id == id);
      if (user is null) return NotFound();
      return Ok(new
      {
         user.Id, user.FullName, user.Email, user.PhoneNumber,
         user.City, user.Address, user.IsBlocked, user.CreatedAt,
         pets = user.Pets.Where(p => p.IsActive).Select(p => new
            { p.Id, p.Name, p.Species, p.Breed, p.ImageUrl }),
         bookings = user.Bookings.Select(b => new
            { b.Id, b.BookingNumber, b.ScheduledAt,
             status = b.Status.ToString(), clinic = b.Clinic.Name }),
         aiConversations = user.AiConversations.Select(c => new
            { c.Id, c.Title, urgency = c.Urgency.ToString(), c.LastMessageAt })
      });
   }
   [HttpPatch("users/{id:guid}/block")]
   public async Task<IActionResult> ToggleBlock(Guid id)
   {
      var user = await _db.Users.FindAsync(id);
      if (user is null) return NotFound();
      user.IsBlocked = !user.IsBlocked;
      await _db.SaveChangesAsync();
      return Ok(new { user.Id, user.IsBlocked });
   }
   [HttpGet("bookings")]
   public async Task<IActionResult> AllBookings(
      [FromQuery] string? status, [FromQuery] Guid? clinicId, [FromQuery] int page = 1)
   {
      var q = _db.Bookings
         .Include(b => b.User).Include(b => b.Pet)
         .Include(b => b.Clinic).Include(b => b.Service)
         .AsQueryable();
      if (Enum.TryParse<BookingStatus>(status, true, out var s))
         q = q.Where(b => b.Status == s);
      if (clinicId is not null)
         q = q.Where(b => b.ClinicId == clinicId);
      var total = await q.CountAsync();
      var items = await q
         .OrderByDescending(b => b.ScheduledAt)
         .Skip((page - 1) * 20).Take(20)
         .Select(b => new
         {
            b.Id, b.BookingNumber, b.ScheduledAt, b.TotalPrice,
            status = b.Status.ToString(),
            paymentStatus = b.PaymentStatus.ToString(),
            user = new { b.User.Id, b.User.FullName, b.User.PhoneNumber },
            pet = new { b.Pet.Name, b.Pet.Species },
            clinic = b.Clinic.Name,
            service = b.Service.NameEn ?? b.Service.NameAr
         })
         .ToListAsync();
      return Ok(new { total, page, items });
   }
   [HttpPatch("bookings/{id:guid}/status")]
   public async Task<IActionResult> UpdateStatus(Guid id, [FromBody] StatusDto dto)
   {
      var b = await _db.Bookings.FindAsync(id);
      if (b is null) return NotFound();
      if (!Enum.TryParse<BookingStatus>(dto.Status, true, out var s))
         return BadRequest(new { message = "Invalid booking status." });
      b.Status = s;
      await _db.SaveChangesAsync();
      return Ok(new { b.Id, status = b.Status.ToString() });
   }
   /// <summary>Admin can read every AI conversation across the platform.</summary>
   [HttpGet("ai-conversations")]
   public async Task<IActionResult> AiConversations(
      [FromQuery] bool flaggedOnly = false, [FromQuery] int page = 1)
   {
      var q = _db.AiConversations
         .Include(c => c.User).Include(c => c.Pet)
         .AsQueryable();
      if (flaggedOnly) q = q.Where(c => c.IsFlaggedForReview);
      var total = await q.CountAsync();
      var items = await q
         .OrderByDescending(c => c.LastMessageAt)
         .Skip((page - 1) * 20).Take(20)
         .Select(c => new
         {
            c.Id, c.Title, c.LastMessageAt, c.IsFlaggedForReview,
            c.IsEscalatedToBooking,
            urgency = c.Urgency.ToString(),
            user = new { c.User.Id, c.User.FullName, c.User.PhoneNumber },
            pet = c.Pet == null ? null : new { c.Pet.Name, c.Pet.Species },
            messageCount = c.Messages.Count
         })
         .ToListAsync();
      return Ok(new { total, page, items });
   }
   [HttpGet("ai-conversations/{id:guid}")]
   public async Task<IActionResult> AiConversationDetails(Guid id)
   {
      var conv = await _db.AiConversations
         .Include(c => c.User).Include(c => c.Pet)
         .Include(c => c.Messages.OrderBy(m => m.SentAt))
         .FirstOrDefaultAsync(c => c.Id == id);
      if (conv is null) return NotFound();
      return Ok(new
      {
         conv.Id, conv.Title, conv.IsFlaggedForReview,
         urgency = conv.Urgency.ToString(),
         user = new { conv.User.Id, conv.User.FullName,
                  conv.User.Email, conv.User.PhoneNumber },
         pet = conv.Pet == null ? null
             : new { conv.Pet.Name, conv.Pet.Species, conv.Pet.Breed },
         messages = conv.Messages.Select(m => new
         {
            m.Id, sender = m.Sender.ToString(), m.Content, m.SentAt
         })
      });
   }
   [HttpGet("clinics")]
   public async Task<IActionResult> Clinics()
      => Ok(await _db.Clinics
         .Select(c => new
         {
            c.Id, c.Name, c.City, c.Address, c.PhoneNumber,
            c.IsActive,
c.IsEmergency24h, c.HasHomeVisit, c.Latitude, c.Longitude, c.AverageRating,
            doctorsCount = c.Doctors.Count,
            bookingsCount = c.Bookings.Count
         })
         .ToListAsync());
}
public record StatusDto(string Status);

