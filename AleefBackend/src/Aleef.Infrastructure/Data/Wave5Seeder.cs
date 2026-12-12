using Aleef.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Infrastructure.Data;

public static class Wave5Seeder
{
    public static async Task SeedAsync(AleefDbContext db)
    {
        if (await db.Medicines.AnyAsync()) return;

        db.Medicines.AddRange(
            new Medicine
            {
                Name = "Sulfadimidine",
                Subtitle = "Oral Suspension · 100 ml",
                Category = "Antibiotics",
                Description = "Broad-spectrum veterinary antibacterial oral suspension for bacterial infections.",
                Price = 120m,
                StockQuantity = 35,
                IsActive = true
            },
            new Medicine
            {
                Name = "Enrofloxacin",
                Subtitle = "Vet Tablets · 200 mg",
                Category = "Antibiotics",
                Description = "Fluoroquinolone antibiotic formulated for dogs and cats.",
                Price = 250m,
                StockQuantity = 24,
                IsActive = true
            },
            new Medicine
            {
                Name = "Sulfadimidine Drops",
                Subtitle = "Oral Drops · 150 ml",
                Category = "Antibiotics",
                Description = "Gentle oral drops for small pets, kittens, and birds.",
                Price = 150m,
                StockQuantity = 18,
                IsActive = true
            },
            new Medicine
            {
                Name = "PetVite Multi-Boost",
                Subtitle = "Vitamin Syrup · 120 ml",
                Category = "Vitamins",
                Description = "Daily multivitamin and immune support formula for healthy coat and energy.",
                Price = 180m,
                StockQuantity = 40,
                IsActive = true
            },
            new Medicine
            {
                Name = "Calcium + D3 Chews",
                Subtitle = "Chewable Tablets · 60 pcs",
                Category = "Vitamins",
                Description = "Supports strong bones and joints for growing puppies and kittens.",
                Price = 140m,
                StockQuantity = 28,
                IsActive = true
            },
            new Medicine
            {
                Name = "Fipronil Spot-On",
                Subtitle = "Topical Solution · 3 Pipettes",
                Category = "Parasite Care",
                Description = "Fast-acting flea and tick protection for up to 30 days per dose.",
                Price = 195m,
                StockQuantity = 30,
                IsActive = true
            },
            new Medicine
            {
                Name = "Ivermectin Plus",
                Subtitle = "Oral Solution · 50 ml",
                Category = "Parasite Care",
                Description = "Effective internal and external parasite control under veterinary guidance.",
                Price = 210m,
                StockQuantity = 15,
                IsActive = true
            }
        );

        await db.SaveChangesAsync();
    }
}
