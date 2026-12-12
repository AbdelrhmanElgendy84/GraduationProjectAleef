using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Api.Controllers;

[Authorize]
[ApiController]
[Route("api/search")]
public class SearchController : ControllerBase
{
    private readonly AleefDbContext _db;
    public SearchController(AleefDbContext db) => _db = db;

    /// <summary>Searches clinics, doctors and services. Up to 5 per category.</summary>
    [HttpGet]
    public async Task<IActionResult> Search([FromQuery] string q)
    {
        if (string.IsNullOrWhiteSpace(q) || q.Trim().Length < 2)
            return BadRequest(new { message = "Please enter at least 2 characters." });

        var term = q.Trim();
        var clinicRows = await _db.Clinics
            .Where(c => c.IsActive &&
                (c.Name.Contains(term) || c.City.Contains(term) || c.Address.Contains(term)))
            .Take(5)
            .Select(c => new { c.Id, c.Name, c.City, c.Address, c.AverageRating })
            .ToListAsync();

        var doctorRows = await _db.Doctors
            .Where(d => d.IsAvailable &&
                (d.FullName.Contains(term) || d.Specialization.Contains(term)))
            .Take(5)
            .Select(d => new
            {
                d.Id,
                d.FullName,
                d.Specialization,
                Clinic = d.Clinic.Name,
                d.AverageRating
            })
            .ToListAsync();

        var serviceRows = await _db.ClinicServices
            .Where(s => s.IsActive &&
                (s.NameAr.Contains(term) || s.NameEn.Contains(term)))
            .Take(5)
            .Select(s => new { s.Id, s.NameEn, s.NameAr, Clinic = s.Clinic.Name, s.Price })
            .ToListAsync();

        var clinics = clinicRows.Select(c => new
        {
            type = "clinic",
            c.Id,
            title = c.Name,
            subtitle = $"{c.City} · {c.Address}",
            rating = (double)c.AverageRating
        });

        var doctors = doctorRows.Select(d => new
        {
            type = "doctor",
            d.Id,
            title = d.FullName,
            subtitle = $"{d.Specialization} · {d.Clinic}",
            rating = (double)d.AverageRating
        });

        var services = serviceRows.Select(s => new
        {
            type = "service",
            s.Id,
            title = !string.IsNullOrWhiteSpace(s.NameEn) ? s.NameEn : s.NameAr,
            subtitle = $"{s.Clinic} · {s.Price:0} EGP",
            rating = 0.0
        });

        return Ok(new
        {
            query = term,
            clinics,
            doctors,
            services,
            totalResults = clinicRows.Count + doctorRows.Count + serviceRows.Count
        });
    }

    [HttpGet("suggest")]
    public async Task<IActionResult> Suggest([FromQuery] string q)
    {
        if (string.IsNullOrWhiteSpace(q)) return Ok(new List<string>());
        return Ok(await _db.Clinics
            .Where(c => c.IsActive && c.Name.Contains(q.Trim()))
            .Take(6)
            .Select(c => c.Name)
            .ToListAsync());
    }
}
