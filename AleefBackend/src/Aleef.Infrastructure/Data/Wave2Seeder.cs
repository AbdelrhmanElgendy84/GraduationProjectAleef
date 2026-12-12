using Aleef.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Infrastructure.Data;

public static class Wave2Seeder
{
    public static async Task SeedAsync(AleefDbContext db)
    {
        if (await db.VaccineSchedules.AnyAsync()) return;

        db.VaccineSchedules.AddRange(
            // Cats
            new VaccineSchedule
            {
                Species = "Cat",
                VaccineName = "FVRCP (4-in-1)",
                FirstDoseAgeWeeks = 8,
                RepeatEveryMonths = 12,
                IsRequired = true,
                Notes = "2 initial doses 3 weeks apart, then annually"
            },
            new VaccineSchedule
            {
                Species = "Cat",
                VaccineName = "Rabies",
                FirstDoseAgeWeeks = 12,
                RepeatEveryMonths = 12,
                IsRequired = true,
                Notes = "Legally required in most regions"
            },
            new VaccineSchedule
            {
                Species = "Cat",
                VaccineName = "FeLV (Feline Leukemia)",
                FirstDoseAgeWeeks = 9,
                RepeatEveryMonths = 12,
                IsRequired = false,
                Notes = "Important for cats that go outdoors"
            },
            new VaccineSchedule
            {
                Species = "Cat",
                VaccineName = "Deworming",
                FirstDoseAgeWeeks = 3,
                RepeatEveryMonths = 3,
                IsRequired = true,
                Notes = "Every 3 months for life"
            },
            // Dogs
            new VaccineSchedule
            {
                Species = "Dog",
                VaccineName = "DHPPi-L (8-in-1)",
                FirstDoseAgeWeeks = 6,
                RepeatEveryMonths = 12,
                IsRequired = true,
                Notes = "3 initial doses 3 weeks apart, then annually"
            },
            new VaccineSchedule
            {
                Species = "Dog",
                VaccineName = "Rabies",
                FirstDoseAgeWeeks = 12,
                RepeatEveryMonths = 12,
                IsRequired = true,
                Notes = "Legally required"
            },
            new VaccineSchedule
            {
                Species = "Dog",
                VaccineName = "Bordetella (Kennel Cough)",
                FirstDoseAgeWeeks = 8,
                RepeatEveryMonths = 6,
                IsRequired = false,
                Notes = "Recommended if socializing with other dogs"
            },
            new VaccineSchedule
            {
                Species = "Dog",
                VaccineName = "Deworming",
                FirstDoseAgeWeeks = 2,
                RepeatEveryMonths = 3,
                IsRequired = true,
                Notes = "Every 3 months for life"
            },
            // Birds
            new VaccineSchedule
            {
                Species = "Bird",
                VaccineName = "Newcastle Disease",
                FirstDoseAgeWeeks = 4,
                RepeatEveryMonths = 6,
                IsRequired = true,
                Notes = "Schedule depends on bird species"
            },
            // Rabbits
            new VaccineSchedule
            {
                Species = "Rabbit",
                VaccineName = "RHD (Rabbit Hemorrhagic Disease)",
                FirstDoseAgeWeeks = 10,
                RepeatEveryMonths = 12,
                IsRequired = true,
                Notes = "Annual booster dose"
            });

        await db.SaveChangesAsync();
    }
}
