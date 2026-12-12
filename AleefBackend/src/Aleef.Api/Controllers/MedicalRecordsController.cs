using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record MedicineDto(string MedicineName, string Dosage,
string Frequency, int DurationDays, string? Instructions);
public record CreateRecordDto(Guid BookingId, string Diagnosis, string? Symptoms,
string? Treatment, decimal? WeightKg, decimal? TemperatureC,
string? DoctorNotes, DateTime? FollowUpDate, List<MedicineDto>? Medicines);
public record DocumentDto(string Title, string FileUrl, string FileType, long
FileSizeBytes);
[Authorize]
[ApiController]
[Route("api/medical")]
public class MedicalRecordsController : ControllerBase
{
private readonly AleefDbContext _db;
public MedicalRecordsController(AleefDbContext db) => _db = db;
private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
private bool IsAdmin => User.IsInRole("Admin");
/// <summary>Full medical timeline for one pet.</summary>
[HttpGet("pets/{petId:guid}/records")]
public async Task<IActionResult> PetRecords(Guid petId)
{
var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == petId);
if (pet is null) return NotFound();
if (pet.UserId != UserId && !IsAdmin) return Forbid();
var records = await _db.MedicalRecords
.Where(r => r.PetId == petId)
.Include(r => r.Booking).ThenInclude(b => b.Clinic)
.Include(r => r.Booking).ThenInclude(b => b.Doctor)
.OrderByDescending(r => r.CreatedAt)
.ToListAsync();
var ids = records.Select(r => r.Id).ToList();
var meds = await _db.PrescriptionItems
.Where(p => ids.Contains(p.MedicalRecordId))
.ToListAsync();
return Ok(records.Select(r => new
{
r.Id, r.Diagnosis, r.Symptoms, r.Treatment,
r.WeightKg, r.TemperatureC, r.DoctorNotes,
r.FollowUpDate, r.CreatedAt,
clinic = r.Booking.Clinic.Name,
doctor = r.Booking.Doctor == null ? null : r.Booking.Doctor.FullName,
medicines = meds.Where(m => m.MedicalRecordId == r.Id)
.Select(m => new
{
m.MedicineName, m.Dosage, m.Frequency,
m.DurationDays, m.Instructions
})
}));
}
[HttpGet("records/{id:guid}")]
public async Task<IActionResult> RecordDetails(Guid id)
{
var r = await _db.MedicalRecords
.Include(x => x.Pet)
.Include(x => x.Booking).ThenInclude(b => b.Clinic)
.Include(x => x.Booking).ThenInclude(b => b.Doctor)
.Include(x => x.Booking).ThenInclude(b => b.Service)
.FirstOrDefaultAsync(x => x.Id == id);
if (r is null) return NotFound();
if (r.Pet.UserId != UserId && !IsAdmin) return Forbid();
var meds = await _db.PrescriptionItems
.Where(m => m.MedicalRecordId == id).ToListAsync();
return Ok(new
{
r.Id, r.Diagnosis, r.Symptoms, r.Treatment,
r.WeightKg, r.TemperatureC, r.DoctorNotes,
r.FollowUpDate, r.CreatedAt,
pet = new { r.Pet.Id, r.Pet.Name, r.Pet.Species },
clinic = r.Booking.Clinic.Name,
service = r.Booking.Service.NameEn ?? r.Booking.Service.NameAr,
doctor = r.Booking.Doctor == null ? null : r.Booking.Doctor.FullName,
medicines = meds.Select(m => new
{
m.MedicineName, m.Dosage, m.Frequency,
m.DurationDays, m.Instructions
})
});
}
/// <summary>Admin creates the record after a visit is completed.</summary>
[Authorize(Policy = "AdminOnly")]
[HttpPost("records")]
public async Task<IActionResult> Create(CreateRecordDto dto)
{
var booking = await _db.Bookings
.Include(b => b.Pet)
.FirstOrDefaultAsync(b => b.Id == dto.BookingId);
if (booking is null) return NotFound(new { message = "Booking not found." });
if (await _db.MedicalRecords.AnyAsync(r => r.BookingId == dto.BookingId))
return BadRequest(new { message = "A medical record already exists for this booking." });
var record = new MedicalRecord
{
BookingId = booking.Id,
PetId = booking.PetId,
Diagnosis = dto.Diagnosis,
Symptoms = dto.Symptoms,
Treatment = dto.Treatment,
WeightKg = dto.WeightKg,
TemperatureC = dto.TemperatureC,
DoctorNotes = dto.DoctorNotes,
FollowUpDate = dto.FollowUpDate
};
_db.MedicalRecords.Add(record);
if (dto.Medicines is { Count: > 0 })
{
foreach (var m in dto.Medicines)
{
_db.PrescriptionItems.Add(new PrescriptionItem
{
MedicalRecordId = record.Id,
MedicineName = m.MedicineName,
Dosage = m.Dosage,
Frequency = m.Frequency,
DurationDays = m.DurationDays,
Instructions = m.Instructions
});
}
}
if (dto.WeightKg is not null)
booking.Pet.WeightKg = dto.WeightKg;
booking.Status = Domain.Enums.BookingStatus.Completed;
_db.Notifications.Add(new Notification
{
UserId = booking.UserId,
Title = "Medical Record Added",
Body = $"A new visit record for {booking.Pet.Name} is now available in their profile.",
Type = "Medical",
RelatedId = record.Id
});
await _db.SaveChangesAsync();
return Ok(new { record.Id, message = "Medical record saved." });
}
// -------- Documents --------
[HttpGet("pets/{petId:guid}/documents")]
public async Task<IActionResult> Documents(Guid petId)
{
var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == petId);
if (pet is null) return NotFound();
if (pet.UserId != UserId && !IsAdmin) return Forbid();
return Ok(await _db.PetDocuments
.Where(d => d.PetId == petId)
.OrderByDescending(d => d.UploadedAt)
.ToListAsync());
}
[HttpPost("pets/{petId:guid}/documents")]
public async Task<IActionResult> AddDocument(Guid petId, DocumentDto dto)
{
var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == petId);
if (pet is null) return NotFound();
if (pet.UserId != UserId && !IsAdmin) return Forbid();
var doc = new PetDocument
{
PetId = petId,
Title = dto.Title,
FileUrl = dto.FileUrl,
FileType = dto.FileType,
FileSizeBytes = dto.FileSizeBytes
};
_db.PetDocuments.Add(doc);
await _db.SaveChangesAsync();
return Ok(doc);
}
[HttpDelete("documents/{id:guid}")]
public async Task<IActionResult> DeleteDocument(Guid id)
{
var doc = await _db.PetDocuments
.Include(d => d.Pet).FirstOrDefaultAsync(d => d.Id == id);
if (doc is null) return NotFound();
if (doc.Pet.UserId != UserId && !IsAdmin) return Forbid();
_db.PetDocuments.Remove(doc);
await _db.SaveChangesAsync();
return Ok(new { message = "Document deleted." });
}
}
