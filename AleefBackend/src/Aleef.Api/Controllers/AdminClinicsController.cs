using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Api.Controllers;

public record ClinicFormDto(
    string Name, string? Description, string Address, string City,
    string PhoneNumber, string? Email, string? ImageUrl,
    double Latitude, double Longitude,
    string OpenTime, string CloseTime, int SlotDurationMinutes,
    bool IsEmergency24h, bool HasHomeVisit, bool IsActive = true);

public record ClinicServiceDto(
    string NameAr, string NameEn, string? Description,
    decimal Price, int DurationMinutes, string? IconName);

public record DoctorDto(
    string FullName, string Specialization, string? Bio,
    string? ImageUrl, int ExperienceYears, decimal ConsultationFee);

[Authorize(Policy = "AdminOnly")]
[ApiController]
[Route("api/admin/clinics")]
public class AdminClinicsController : ControllerBase
{
    private readonly AleefDbContext _db;
    public AdminClinicsController(AleefDbContext db) => _db = db;

    private static void Apply(Clinic c, ClinicFormDto d)
    {
        c.Name = d.Name;
        c.Description = d.Description;
        c.Address = d.Address;
        c.City = d.City;
        c.PhoneNumber = d.PhoneNumber;
        c.Email = d.Email;
        c.ImageUrl = d.ImageUrl;
        c.Latitude = d.Latitude;
        c.Longitude = d.Longitude;
        c.OpenTime = TimeSpan.Parse(d.OpenTime);
        c.CloseTime = TimeSpan.Parse(d.CloseTime);
        c.SlotDurationMinutes = d.SlotDurationMinutes;
        c.IsEmergency24h = d.IsEmergency24h;
        c.HasHomeVisit = d.HasHomeVisit;
        c.IsActive = d.IsActive;
    }

    [HttpPost]
    public async Task<IActionResult> Create(ClinicFormDto dto)
    {
        var clinic = new Clinic();
        Apply(clinic, dto);
        _db.Clinics.Add(clinic);
        await _db.SaveChangesAsync();
        return Ok(new { clinic.Id, message = "Clinic created." });
    }

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> Update(Guid id, ClinicFormDto dto)
    {
        var clinic = await _db.Clinics.FindAsync(id);
        if (clinic is null) return NotFound();
        Apply(clinic, dto);
        await _db.SaveChangesAsync();
        return Ok(new { message = "Clinic updated." });
    }

    [HttpPatch("{id:guid}/toggle")]
    public async Task<IActionResult> Toggle(Guid id)
    {
        var clinic = await _db.Clinics.FindAsync(id);
        if (clinic is null) return NotFound();
        clinic.IsActive = !clinic.IsActive;
        await _db.SaveChangesAsync();
        return Ok(new { clinic.Id, clinic.IsActive });
    }

    [HttpPost("{clinicId:guid}/services")]
    public async Task<IActionResult> AddService(Guid clinicId, ClinicServiceDto dto)
    {
        if (!await _db.Clinics.AnyAsync(c => c.Id == clinicId)) return NotFound();
        var svc = new ClinicService
        {
            ClinicId = clinicId,
            NameAr = dto.NameAr,
            NameEn = dto.NameEn,
            Description = dto.Description,
            Price = dto.Price,
            DurationMinutes = dto.DurationMinutes,
            IconName = dto.IconName
        };
        _db.ClinicServices.Add(svc);
        await _db.SaveChangesAsync();
        return Ok(new { svc.Id });
    }

    [HttpPut("services/{id:guid}")]
    public async Task<IActionResult> UpdateService(Guid id, ClinicServiceDto dto)
    {
        var svc = await _db.ClinicServices.FindAsync(id);
        if (svc is null) return NotFound();
        svc.NameAr = dto.NameAr;
        svc.NameEn = dto.NameEn;
        svc.Description = dto.Description;
        svc.Price = dto.Price;
        svc.DurationMinutes = dto.DurationMinutes;
        svc.IconName = dto.IconName;
        await _db.SaveChangesAsync();
        return Ok(new { message = "Service updated." });
    }

    [HttpDelete("services/{id:guid}")]
    public async Task<IActionResult> DeleteService(Guid id)
    {
        var svc = await _db.ClinicServices.FindAsync(id);
        if (svc is null) return NotFound();
        svc.IsActive = false;
        await _db.SaveChangesAsync();
        return Ok(new { message = "Service deleted." });
    }

    [HttpPost("{clinicId:guid}/doctors")]
    public async Task<IActionResult> AddDoctor(Guid clinicId, DoctorDto dto)
    {
        if (!await _db.Clinics.AnyAsync(c => c.Id == clinicId)) return NotFound();
        var doc = new Doctor
        {
            ClinicId = clinicId,
            FullName = dto.FullName,
            Specialization = dto.Specialization,
            Bio = dto.Bio,
            ImageUrl = dto.ImageUrl,
            ExperienceYears = dto.ExperienceYears,
            ConsultationFee = dto.ConsultationFee
        };
        _db.Doctors.Add(doc);
        await _db.SaveChangesAsync();
        return Ok(new { doc.Id });
    }

    [HttpPut("doctors/{id:guid}")]
    public async Task<IActionResult> UpdateDoctor(Guid id, DoctorDto dto)
    {
        var doc = await _db.Doctors.FindAsync(id);
        if (doc is null) return NotFound();
        doc.FullName = dto.FullName;
        doc.Specialization = dto.Specialization;
        doc.Bio = dto.Bio;
        doc.ImageUrl = dto.ImageUrl;
        doc.ExperienceYears = dto.ExperienceYears;
        doc.ConsultationFee = dto.ConsultationFee;
        await _db.SaveChangesAsync();
        return Ok(new { message = "Doctor updated." });
    }

    [HttpPatch("doctors/{id:guid}/toggle")]
    public async Task<IActionResult> ToggleDoctor(Guid id)
    {
        var doc = await _db.Doctors.FindAsync(id);
        if (doc is null) return NotFound();
        doc.IsAvailable = !doc.IsAvailable;
        await _db.SaveChangesAsync();
        return Ok(new { doc.Id, doc.IsAvailable });
    }
}
