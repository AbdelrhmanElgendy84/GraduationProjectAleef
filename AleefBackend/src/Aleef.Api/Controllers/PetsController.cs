using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record PetDto(string Name, string Species, string? Breed, string Gender,
   DateTime? BirthDate, decimal? WeightKg, string? Color, string? MicrochipNumber,
   bool IsNeutered, string? Allergies, string? ChronicConditions, string? Notes, string?
ImageUrl);
[Authorize]
[ApiController]
[Route("api/pets")]
public class PetsController : ControllerBase
{
   private readonly AleefDbContext _db;
   public PetsController(AleefDbContext db) => _db = db;
   private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
   [HttpGet]
   public async Task<IActionResult> GetMyPets()
   {
      var pets = await _db.Pets
         .Where(p => p.UserId == UserId && p.IsActive)
         .OrderByDescending(p => p.CreatedAt)
         .ToListAsync();
      return Ok(pets);
   }
   [HttpGet("{id:guid}")]
   public async Task<IActionResult> GetPet(Guid id)
   {
      var pet = await _db.Pets
         .Include(p => p.Vaccinations)
         .Include(p => p.MedicalRecords)
         .FirstOrDefaultAsync(p => p.Id == id && p.UserId == UserId);
      return pet is null ? NotFound() : Ok(pet);
   }
   [HttpPost]
   public async Task<IActionResult> Create(PetDto dto)
   {
      var pet = new Pet
      {
         UserId = UserId,
         Name = dto.Name,
         Species = dto.Species,
         Breed = dto.Breed,
         Gender = dto.Gender,
         BirthDate = dto.BirthDate,
         WeightKg = dto.WeightKg,
         Color = dto.Color,
         MicrochipNumber = dto.MicrochipNumber,
         IsNeutered = dto.IsNeutered,
         Allergies = dto.Allergies,
         ChronicConditions = dto.ChronicConditions,
         Notes = dto.Notes,
         ImageUrl = dto.ImageUrl
      };
      _db.Pets.Add(pet);
      await _db.SaveChangesAsync();
      return Ok(pet);
   }
   [HttpPut("{id:guid}")]
   public async Task<IActionResult> Update(Guid id, PetDto dto)
   {
      var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == id && p.UserId ==
UserId);
      if (pet is null) return NotFound();
      pet.Name = dto.Name;
      pet.Species = dto.Species;
      pet.Breed = dto.Breed;
      pet.Gender = dto.Gender;
      pet.BirthDate = dto.BirthDate;
      pet.WeightKg = dto.WeightKg;
      pet.Color = dto.Color;
      pet.MicrochipNumber = dto.MicrochipNumber;
      pet.IsNeutered = dto.IsNeutered;
      pet.Allergies = dto.Allergies;
      pet.ChronicConditions = dto.ChronicConditions;
      pet.Notes = dto.Notes;
      pet.ImageUrl = dto.ImageUrl;
      await _db.SaveChangesAsync();
      return Ok(pet);
   }
   [HttpDelete("{id:guid}")]
   public async Task<IActionResult> Delete(Guid id)
   {
      var pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == id && p.UserId ==
UserId);
      if (pet is null) return NotFound();
      pet.IsActive = false;
      await _db.SaveChangesAsync();
      return Ok(new { message = "ناﻮﻴﺤﻟا فﺬﺣ ﻢﺗ" });
   }
}
