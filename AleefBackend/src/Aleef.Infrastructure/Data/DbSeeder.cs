using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Infrastructure.Data;

public static class DbSeeder
{
    public static async Task SeedAsync(AleefDbContext db)
    {
        await db.Database.MigrateAsync();

        if (!await db.Users.AnyAsync())
        {
            db.Users.AddRange(
                new User
                {
                    FullName = "Aleef Admin",
                    Email = "admin@aleef.com",
                    PhoneNumber = "01000000000",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Admin@123"),
                    Role = UserRole.Admin,
                    City = "Cairo"
                },
                new User
                {
                    FullName = "Ahmed Hassan",
                    Email = "user@aleef.com",
                    PhoneNumber = "01111111111",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("User@123"),
                    Role = UserRole.User,
                    City = "Cairo",
                    Latitude = 30.0444,
                    Longitude = 31.2357
                });
            await db.SaveChangesAsync();
        }

        if (!await db.Clinics.AnyAsync())
        {
            var clinics = new List<Clinic>
            {
                new()
                {
                    Name = "Aleef Maadi Clinic",
                    City = "Cairo",
                    Address = "Maadi, Street 9",
                    PhoneNumber = "0225201111",
                    Latitude = 29.9602,
                    Longitude = 31.2569,
                    IsEmergency24h = true,
                    HasHomeVisit = true,
                    AverageRating = 4.8m,
                    TotalReviews = 124
                },
                new()
                {
                    Name = "Pet Home Clinic - Nasr City",
                    City = "Cairo",
                    Address = "Nasr City, Abbas El Akkad",
                    PhoneNumber = "0224012222",
                    Latitude = 30.0566,
                    Longitude = 31.3303,
                    IsEmergency24h = false,
                    HasHomeVisit = true,
                    AverageRating = 4.5m,
                    TotalReviews = 88
                },
                new()
                {
                    Name = "Veterinary Care Center - Sheikh Zayed",
                    City = "Giza",
                    Address = "Sheikh Zayed, District 2",
                    PhoneNumber = "0238503333",
                    Latitude = 30.0254,
                    Longitude = 30.9760,
                    IsEmergency24h = true,
                    HasHomeVisit = false,
                    AverageRating = 4.9m,
                    TotalReviews = 203
                },
                new()
                {
                    Name = "Friends Vet Clinic - Alexandria",
                    City = "Alexandria",
                    Address = "Alexandria, Smouha",
                    PhoneNumber = "0334204444",
                    Latitude = 31.2156,
                    Longitude = 29.9553,
                    IsEmergency24h = false,
                    HasHomeVisit = true,
                    AverageRating = 4.6m,
                    TotalReviews = 65
                }
            };
            db.Clinics.AddRange(clinics);
            await db.SaveChangesAsync();

            foreach (var c in clinics)
            {
                db.ClinicServices.AddRange(
                    new ClinicService { ClinicId = c.Id, NameAr = "General Checkup", NameEn = "General Checkup", Price = 250, DurationMinutes = 30, IconName = "stethoscope" },
                    new ClinicService { ClinicId = c.Id, NameAr = "Vaccination", NameEn = "Vaccination", Price = 350, DurationMinutes = 20, IconName = "syringe" },
                    new ClinicService { ClinicId = c.Id, NameAr = "Surgery", NameEn = "Surgery", Price = 1500, DurationMinutes = 90, IconName = "scissors" },
                    new ClinicService { ClinicId = c.Id, NameAr = "Lab Tests", NameEn = "Lab Tests", Price = 400, DurationMinutes = 20, IconName = "flask" },
                    new ClinicService { ClinicId = c.Id, NameAr = "X-Ray", NameEn = "X-Ray", Price = 600, DurationMinutes = 30, IconName = "scan" },
                    new ClinicService { ClinicId = c.Id, NameAr = "Grooming & Bath", NameEn = "Grooming", Price = 200, DurationMinutes = 60, IconName = "shower" });

                db.Doctors.AddRange(
                    new Doctor { ClinicId = c.Id, FullName = "Dr. Sarah Mahmoud", Specialization = "Internal Medicine", ExperienceYears = 8, ConsultationFee = 250, AverageRating = 4.9m },
                    new Doctor { ClinicId = c.Id, FullName = "Dr. Karim Adel", Specialization = "Surgery", ExperienceYears = 12, ConsultationFee = 350, AverageRating = 4.7m });
            }
            await db.SaveChangesAsync();
        }

        if (!await db.FirstAidGuides.AnyAsync())
        {
            db.FirstAidGuides.AddRange(
                new FirstAidGuide
                {
                    TitleAr = "External Bleeding",
                    TitleEn = "External Bleeding",
                    Keywords = "bleeding,cut,wound,blood,hemorrhage,نزيف,دم,جرح,قطع",
                    Urgency = UrgencyLevel.Emergency,
                    RequiresVetVisit = true,
                    StepsAr = "Apply direct firm pressure over the bleeding site using clean gauze for 5 continuous minutes.|Keep the pet calm and gently immobilize the area.|Elevate the injured limb if possible.|Do not lift the gauze repeatedly to check—add new gauze on top if blood soaks through.|Wrap with a non-tight bandage and head to the nearest clinic immediately.",
                    WarningAr = "Do not apply a tight tourniquet that cuts off blood circulation, and never put human antiseptics on open wounds.",
                    IconName = "bleeding"
                },
                new FirstAidGuide
                {
                    TitleAr = "Choking or Airway Obstruction",
                    TitleEn = "Choking",
                    Keywords = "choking,gagging,stuck,throat,coughing,not breathing,اختناق,شرقة",
                    Urgency = UrgencyLevel.Emergency,
                    RequiresVetVisit = true,
                    StepsAr = "Gently open your pet's mouth to check if an object is clearly visible and easy to remove by hand.|Do not push your fingers deep into the throat if you cannot see the object.|For small pets: hold them with head angled downward and deliver 5 gentle blows between the shoulder blades.|For large dogs: apply quick upward-and-inward abdominal thrusts just below the ribcage.|Head immediately to the nearest emergency vet clinic.",
                    WarningAr = "If your pet loses consciousness, do not waste time—rush to the emergency vet immediately.",
                    IconName = "choking"
                },
                new FirstAidGuide
                {
                    TitleAr = "Poisoning or Toxic Ingestion",
                    TitleEn = "Poisoning",
                    Keywords = "poison,poisoned,toxic,chocolate,ate something bad,vomiting,تسمم,سم",
                    Urgency = UrgencyLevel.Emergency,
                    RequiresVetVisit = true,
                    StepsAr = "Move your pet away from the source of the toxin immediately.|Keep the packaging, label, or a photo of what they ingested.|Call the clinic right away and describe the symptoms and time of ingestion.|Do NOT induce vomiting unless specifically instructed by a veterinarian.|Head immediately to the clinic and bring the substance container with you.",
                    WarningAr = "Inducing vomiting for certain poisons (like chemicals or sharp items) can cause severe internal damage—ask a vet first.",
                    IconName = "poison"
                },
                new FirstAidGuide
                {
                    TitleAr = "Heat Stroke or High Fever",
                    TitleEn = "Heat Stroke",
                    Keywords = "heat,heat stroke,sun,panting,hot,fever,temperature,حرارة,شمس,سخونية",
                    Urgency = UrgencyLevel.High,
                    RequiresVetVisit = true,
                    StepsAr = "Move your pet immediately to a cool, shaded area.|Provide air circulation using a fan or air conditioning.|Wet their body with cool (lukewarm—NOT ice-cold) water, focusing on belly, armpits, and paws.|Offer small sips of cool (not icy) water.|Even if they seem to improve, visit a vet to check for internal heat effects.",
                    WarningAr = "Only use cool/lukewarm water—ice water can constrict blood vessels and cause thermal shock.",
                    IconName = "heat"
                },
                new FirstAidGuide
                {
                    TitleAr = "Fracture or Sudden Limping",
                    TitleEn = "Fracture",
                    Keywords = "fracture,broken,limp,limping,leg,cannot walk,كسر,عرج",
                    Urgency = UrgencyLevel.High,
                    RequiresVetVisit = true,
                    StepsAr = "Keep your pet as still as possible.|Do NOT attempt to straighten or realign the bone.|Carefully place the pet on a flat rigid surface like a board or sturdy cardboard.|Immobilize the limb gently only if you know how to apply a safe temporary splint.|Take them calmly to the veterinary clinic.",
                    WarningAr = "An injured pet in pain may bite out of fear—use a soft temporary muzzle if safe and needed.",
                    IconName = "bone"
                },
                new FirstAidGuide
                {
                    TitleAr = "Repeated Vomiting or Diarrhea",
                    TitleEn = "Vomiting and Diarrhea",
                    Keywords = "vomiting,vomit,diarrhea,stomach,not eating,nausea,قيء,ترجيع,إسهال",
                    Urgency = UrgencyLevel.Medium,
                    RequiresVetVisit = true,
                    StepsAr = "Provide clean fresh water in small frequent amounts to prevent dehydration.|For adult pets only, withhold food for 6 to 12 hours while allowing water.|Record the frequency, timing, and appearance of vomiting or stool.|Watch carefully for any blood in vomit or stool.|Book a veterinary checkup within 24 hours if symptoms continue.",
                    WarningAr = "Do not withhold food from puppies/kittens under 6 months old, and seek urgent care if blood is present.",
                    IconName = "stomach"
                },
                new FirstAidGuide
                {
                    TitleAr = "Seizures",
                    TitleEn = "Seizures",
                    Keywords = "seizure,seizures,convulsion,shaking,tremors,epilepsy,تشنج,صرع",
                    Urgency = UrgencyLevel.Emergency,
                    RequiresVetVisit = true,
                    StepsAr = "Move any hard or sharp objects away from your pet.|Do NOT put your hands in their mouth or try to hold their tongue.|Turn off bright lights and loud sounds.|Note the exact start and end time of the seizure.|Once calm, keep them warm and head straight to the vet clinic.",
                    WarningAr = "If a seizure lasts more than 3 minutes or repeats, this is a critical emergency requiring immediate vet care.",
                    IconName = "brain"
                },
                new FirstAidGuide
                {
                    TitleAr = "Burns",
                    TitleEn = "Burns",
                    Keywords = "burn,burns,fire,hot water,scald,حرق,حروق,نار",
                    Urgency = UrgencyLevel.High,
                    RequiresVetVisit = true,
                    StepsAr = "Cool the burned area with gentle running lukewarm water for 10 minutes.|Do NOT apply butter, toothpaste, oils, or human creams.|Do NOT pop any blisters.|Loosely cover the area with clean damp sterile gauze.|Take your pet to a veterinary clinic.",
                    WarningAr = "Chemical burns require continuous flushing with water for at least 20 minutes before transport.",
                    IconName = "fire"
                });
            await db.SaveChangesAsync();
        }
    }
}
