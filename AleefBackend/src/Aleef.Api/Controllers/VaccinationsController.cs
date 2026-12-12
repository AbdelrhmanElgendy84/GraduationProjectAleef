using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record AddVaccinationDto(Guid PetId, string VaccineName,
DateTime AdministeredAt, DateTime? NextDueAt,
string? BatchNumber, string? ClinicName, string? Notes);
[Authorize]
[ApiController]
[Route("api/vaccinations")]
public class VaccinationsController : ControllerBase
{
private readonly AleefDbContext _db;
public VaccinationsController(AleefDbContext db) => _db = db;
private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
private bool IsAdmin => User.IsInRole("Admin");
/// <summary>Vaccination card for one pet: done, due and upcoming.</summary>
[HttpGet("pets/{petId:guid}")]
public async Task<IActionResult> PetCard(Guid petId)
{
var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == petId);
if (pet is null) return NotFound();
if (pet.UserId != UserId && !IsAdmin) return Forbid();
var done = await _db.Vaccinations
.Where(v => v.PetId == petId)
.OrderByDescending(v => v.AdministeredAt)
.ToListAsync();
var schedule = await _db.VaccineSchedules
.Where(s => s.Species == pet.Species)
.ToListAsync();
var today = DateTime.Today;
var items = schedule.Select(s =>
{
var last = done
.Where(v => v.VaccineName == s.VaccineName)
.OrderByDescending(v => v.AdministeredAt)
.FirstOrDefault();
DateTime? due = last?.NextDueAt
?? (last is null && pet.BirthDate is not null
? pet.BirthDate.Value.AddDays(s.FirstDoseAgeWeeks * 7)
: null);
var status = last is null
? (due is not null && due < today ? "Overdue" : "Pending")
: (due is null ? "Done"
: due < today ? "Overdue"
: due < today.AddDays(30) ? "DueSoon" : "Done");
return new
{
s.VaccineName, s.IsRequired, s.Notes,
lastDoseAt = last?.AdministeredAt,
nextDueAt = due,
status,
daysLeft = due is null ? (int?)null : (due.Value - today).Days
};
})
.OrderBy(x => x.status == "Overdue" ? 0
: x.status == "DueSoon" ? 1
: x.status == "Pending" ? 2 : 3)
.ToList();
return Ok(new
{
pet = new { pet.Id, pet.Name, pet.Species, pet.BirthDate },
schedule = items,
history = done.Select(v => new
{
v.Id, v.VaccineName, v.AdministeredAt,
v.NextDueAt, v.BatchNumber, v.ClinicName, v.Notes
})
});
}
/// <summary>All upcoming or overdue doses across every pet of this user.</summary>
[HttpGet("upcoming")]
public async Task<IActionResult> Upcoming()
{
var petIds = await _db.Pets
.Where(p => p.UserId == UserId && p.IsActive)
.Select(p => p.Id).ToListAsync();
var today = DateTime.Today;
var list = await _db.Vaccinations
.Where(v => petIds.Contains(v.PetId)
&& v.NextDueAt != null
&& v.NextDueAt < today.AddDays(45))
.Include(v => v.Pet)
.OrderBy(v => v.NextDueAt)
.Select(v => new
{
v.Id, v.VaccineName, v.NextDueAt,
petId = v.PetId,
petName = v.Pet.Name,
isOverdue = v.NextDueAt < today,
daysLeft = EF.Functions.DateDiffDay(today, v.NextDueAt)
})
.ToListAsync();
return Ok(list);
}
[HttpPost]
public async Task<IActionResult> Add(AddVaccinationDto dto)
{
var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == dto.PetId);
if (pet is null) return NotFound();
if (pet.UserId != UserId && !IsAdmin) return Forbid();
var next = dto.NextDueAt;
if (next is null)
{
var sched = await _db.VaccineSchedules.FirstOrDefaultAsync(s =>
s.Species == pet.Species && s.VaccineName == dto.VaccineName);
if (sched is not null && sched.RepeatEveryMonths > 0)
next = dto.AdministeredAt.AddMonths(sched.RepeatEveryMonths);
}
var v = new Vaccination
{
PetId = dto.PetId,
VaccineName = dto.VaccineName,
AdministeredAt = dto.AdministeredAt,
NextDueAt = next,
BatchNumber = dto.BatchNumber,
ClinicName = dto.ClinicName,
Notes = dto.Notes
};
_db.Vaccinations.Add(v);
if (next is not null)
{
_db.Notifications.Add(new Notification
{
UserId = pet.UserId,
Title = "Vaccination Recorded",
Body = $"{dto.VaccineName} for {pet.Name}. Next dose due: {next.Value:yyyy/MM/dd}",
Type = "Vaccine",
RelatedId = v.Id
});
}
await _db.SaveChangesAsync();
return Ok(v);
}
[HttpDelete("{id:guid}")]
public async Task<IActionResult> Delete(Guid id)
{
var v = await _db.Vaccinations
.Include(x => x.Pet).FirstOrDefaultAsync(x => x.Id == id);
if (v is null) return NotFound();
if (v.Pet.UserId != UserId && !IsAdmin) return Forbid();
_db.Vaccinations.Remove(v);
await _db.SaveChangesAsync();
return Ok(new { message = "Vaccination deleted." });
}
[HttpGet("schedule")]
[AllowAnonymous]
public async Task<IActionResult> Schedule([FromQuery] string? species)
{
var q = _db.VaccineSchedules.AsQueryable();
if (!string.IsNullOrWhiteSpace(species))
q = q.Where(s => s.Species == species);
return Ok(await q
.OrderBy(s => s.Species)
.ThenBy(s => s.FirstDoseAgeWeeks)
.ToListAsync());
}
}
