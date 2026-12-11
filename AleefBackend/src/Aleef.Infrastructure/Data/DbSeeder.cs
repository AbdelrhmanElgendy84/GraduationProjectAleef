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
            new() { Name = "يدﺎﻌﻤﻟا ﻒﻴﻟأ ةدﺎﻴﻋ", City = "ةﺮﻫﺎﻘﻟا",
                  Address = "يدﺎﻌﻤﻟا ،9 عرﺎﺷ", PhoneNumber = "0225201111",
                  Latitude = 29.9602, Longitude = 31.2569,
                  IsEmergency24h = true, HasHomeVisit = true,
                  AverageRating = 4.8m, TotalReviews = 124 },
            new() { Name = "ﺮﺼﻧ ﺔﻨﻳﺪﻣ - ناﻮﻴﺤﻟا ﺖﻴﺑ ةدﺎﻴﻋ", City = "ةﺮﻫﺎﻘﻟا",
                  Address = "ﺮﺼﻧ ﺔﻨﻳﺪﻣ ،دﺎﻘﻌﻟا سﺎﺒﻋ", PhoneNumber = "0224012222",
                  Latitude = 30.0566, Longitude = 31.3303,
                  IsEmergency24h = false, HasHomeVisit = true,
                  AverageRating = 4.5m, TotalReviews = 88 },
            new() { Name = "ﺪﻳاز ﺦﻴﺸﻟا - ﺔﻳﺮﻄﻴﺒﻟا ﺔﻳﺎﻋﺮﻟا ﺰﻛﺮﻣ", City = "ةﺰﻴﺠﻟا",
                  Address = "ﺪﻳاز ﺦﻴﺸﻟا ،ﻲﻧﺎﺜﻟا ﻲﺤﻟا", PhoneNumber = "0238503333",
                  Latitude = 30.0254, Longitude = 30.9760,
                  IsEmergency24h = true, HasHomeVisit = false,
                  AverageRating = 4.9m, TotalReviews = 203 },
            new() { Name = "ﺔﻳرﺪﻨﻜﺳﻹا - ءﺎﻗﺪﺻﻷا ةدﺎﻴﻋ", City = "ﺔﻳرﺪﻨﻜﺳﻹا",
                  Address = "ﺔﻳرﺪﻨﻜﺳﻹا ،ﺔﺣﻮﻤﺳ", PhoneNumber = "0334204444",
                  Latitude = 31.2156, Longitude = 29.9553,
                  IsEmergency24h = false, HasHomeVisit = true,
                  AverageRating = 4.6m, TotalReviews = 65 }
         };
         db.Clinics.AddRange(clinics);
         await db.SaveChangesAsync();
         foreach (var c in clinics)
         {
            db.ClinicServices.AddRange(
               new ClinicService { ClinicId = c.Id, NameAr = "مﺎﻋ ﻒﺸﻛ", NameEn =
"General Checkup", Price = 250, DurationMinutes = 30, IconName = "stethoscope" },
               new ClinicService { ClinicId = c.Id, NameAr = "ﻢﻴﻌﻄﺗ", NameEn =
"Vaccination", Price = 350, DurationMinutes = 20, IconName = "syringe" },
               new ClinicService { ClinicId = c.Id, NameAr = "ﺔﺣاﺮﺟ", NameEn =
"Surgery",    Price = 1500, DurationMinutes = 90, IconName = "scissors" },
               new ClinicService { ClinicId = c.Id, NameAr = "ﻞﻴﻟﺎﺤﺗ", NameEn =
"Lab Tests",  Price = 400, DurationMinutes = 20, IconName = "flask" },
               new ClinicService { ClinicId = c.Id, NameAr = "ﺔﻌﺷأ", NameEn =
"X-Ray",      Price = 600, DurationMinutes = 30, IconName = "scan" },
               new ClinicService { ClinicId = c.Id, NameAr = "ﻒﻴﻈﻨﺗو مﺎﻤﺤﺘﺳا",
NameEn = "Grooming", Price = 200, DurationMinutes = 60, IconName = "shower" });
            db.Doctors.AddRange(
               new Doctor { ClinicId = c.Id, FullName = "دﻮﻤﺤﻣ ةرﺎﺳ .د",
Specialization = "ﺔﻨﻃﺎﺑ", ExperienceYears = 8, ConsultationFee = 250, AverageRating =
4.9m },
               new Doctor { ClinicId = c.Id, FullName = "لدﺎﻋ ﻢﻳﺮﻛ .د",
Specialization = "ﺔﺣاﺮﺟ", ExperienceYears = 12, ConsultationFee = 350, AverageRating =
4.7m });
         }
         await db.SaveChangesAsync();
      }
      if (!await db.FirstAidGuides.AnyAsync())
      {
         db.FirstAidGuides.AddRange(
            new FirstAidGuide {
               TitleAr = "ﻲﺟرﺎﺧ ﻒﻳﺰﻧ", TitleEn = "External Bleeding",
               Keywords = "فﺰﻨﻳ,ﻊﻄﻗ,حﺮﺟ,مد,ﻒﻳﺰﻧ",
               Urgency = UrgencyLevel.Emergency, RequiresVetVisit = true,
               StepsAr = "ةﺪﻤﻟ ﻒﻳﺰﻨﻟا نﺎﻜﻣ ﻰﻠﻋ ﻒﻴﻈﻧ شﺎﺸﺑ ﻂﻐﺿا|ﻒﻄﻠﺑ ناﻮﻴﺤﻟا ﺖّﺒﺛو أﺪﻫا ﺮﻴﻏ طﺎﺑﺮﺑ حﺮﺠﻟا ﻒﻟ|ﻦﻜﻣأ ﻮﻟ بﺎﺼﻤﻟا فﺮﻄﻟا ﻊﻓرا|ﺔﻳﻮﺷ ﻞﻛ ﺪﻛﺄﺘﻠﻟ شﺎﺸﻟا ﻊﻓﺮﺗ ﻻ|ﺔﻠﺻاﻮﺘﻣ ﻖﺋﺎﻗد 5 اًرﻮﻓ ةدﺎﻴﻋ بﺮﻗﻷ ﻪّﺟﻮﺗ|ﻢﻜﺤﻣ",
               WarningAr = "يأ ﻊﻀﺗ ﻻو ،ﺔﻳﻮﻣﺪﻟا ةروﺪﻟا ﻊﻄﻘﻳ اًﺪﺟ ﻂﻏﺎﺿ طﺎﺑر مﺪﺨﺘﺴﺗ ﻻ حﺮﺠﻟا ﻰﻠﻋ يﺮﺸﺑ ﺮﻬﻄﻣ",
               IconName = "bleeding"
            },
            new FirstAidGuide {
               TitleAr = "ﻖﻠﺤﻟا ﻲﻓ ﻖﻟﺎﻋ ءﻲﺷ وأ قﺎﻨﺘﺧا", TitleEn = "Choking",
               Keywords = "هروز ﻲﻓ ﺔﺟﺎﺣ,ﺲﻔﻨﺘﻴﺑ ﺶﻣ,ﺢﻜﻴﺑ,ﻖﻟﺎﻋ,قﺎﻨﺘﺧا",
               Urgency = UrgencyLevel.Emergency, RequiresVetVisit = true,
               StepsAr = "ﺮﻫﺎﻇ ﺶﻣ ﻮﻟ|ﺪﻳﻹﺎﺑ ﻪﻠﻴﺸﺗ رﺪﻘﺗو ﺮﻫﺎﻇ ﻢﺴﺠﻟا ﻮﻟ فﻮﺷو ﻢﻔﻟا ﺢﺘﻓا ناﻮﻴﺤﻠﻟ|تﺎﺑﺮﺿ 5 ﻦﻴﻔﺘﻜﻟا ﻦﻴﺑ بﺮﺿاو ﺖﺤﺘﻟ ﻪﺳأرو ﻪﻜﺴﻣا :ﺮﻴﻐﺼﻟا ناﻮﻴﺤﻠﻟ|ﻖﻴﻤﻋ كﺪﻳإ ﻞﺧﺪﺗ لوﺎﺤﺗ ﻻ ئراﻮﻃ ةدﺎﻴﻋ بﺮﻗﻷ اًرﻮﻓ ﻪّﺟﻮﺗ|ﻰﻠﻋﻸﻟو ﻞﺧاﺪﻠﻟ يرﺪﺼﻟا ﺺﻔﻘﻟا ﺖﺤﺗ ﻊﻓدا :ﺮﻴﺒﻜﻟا",
               WarningAr = "ﺖﻗو ﻊﻴﻀﺗ ﻻو ةدﺎﻴﻌﻠﻟ اًرﻮﻓ ﻪﺟﻮﺗ ﻲﻋﻮﻟا ﺪﻘﻓ ناﻮﻴﺤﻟا ﻮﻟ",
               IconName = "choking"
            },
            new FirstAidGuide {
               TitleAr = "رﺎﺿ ءﻲﺷ ﻞﻛأ وأ ﻢﻤﺴﺗ", TitleEn = "Poisoning",
               Keywords = "ﻊﻴﺟﺮﺗ,ءﻲﻗ,ﺔﺟﺎﺣ ﻞﻛأ,ﺔﺗﻻﻮﻛﻮﺷ,ﻢﺳ ﻞﻛأ,ﻢﻤﺴﺗ",
               Urgency = UrgencyLevel.Emergency, RequiresVetVisit = true,
               StepsAr = "ةرﻮﺻ وأ ةدﺎﻤﻟا ﺔﺒﻠﻌﺑ ﻆﻔﺘﺣا|اًرﻮﻓ ﻢﺴﻟا رﺪﺼﻣ ﻦﻋ ناﻮﻴﺤﻟا ﺪﻌﺑا كﺎﻌﻣو اًرﻮﻓ ﻪّﺟﻮﺗ|ﺔﻗﺪﺑ ضاﺮﻋﻷا ﻒّﺻوو ةدﺎﻴﻌﻟﺎﺑ ﻞﺼﺗا|ﺐﻴﺒﻄﻟا ﺮﻣﺄﺑ ﻻإ ﻊّﺟﺮﻳ ﻪﻴﻠﺨﺗ لوﺎﺤﺗ ﻻ|ﺎﻬﻨﻣ ﺎﻬﻠﻛأ ﻲﻠﻟا ةدﺎﻤﻟا",
               WarningAr = "ﺐﻴﺒﻄﻟا لﺄﺳا ،ﺮﺒﻛأ رﺮﺿ ﺐﺒﺴﻳ مﻮﻤﺴﻟا ﺾﻌﺑ ﻲﻓ ءﻲﻘﻟا ﺰﻴﻔﺤﺗ لوﻷا",
               IconName = "poison"
            },
            new FirstAidGuide {
               TitleAr = "ةراﺮﺣ عﺎﻔﺗرا وأ ﺲﻤﺷ ﺔﺑﺮﺿ", TitleEn = "Heat Stroke",
               Keywords = "ﺚﻬﻠﻴﺑ,ﺔﻴﻧﻮﺨﺳ,ﺚﻬﻟ,ﺲﻤﺷ,ةراﺮﺣ",
               Urgency = UrgencyLevel.High, RequiresVetVisit = true,
               StepsAr = "|ﺔﺠﻠﺜﻣ ﺶﻣ ةﺮﺗﺎﻓ هﺎﻴﻤﺑ ﻪﻤﺴﺟ ﻞﻠّﺑ|اًرﻮﻓ درﺎﺑو ﻞﻠﻈﻣ نﺎﻜﻤﻟ ﻪﻠﻘﻧا ةدﺎﻴﻌﻠﻟ ﻪّﺟﻮﺗ|ﺞﻠﺜﻣ ﺶﻣ درﺎﺑ ﻞﻴﻠﻗ ءﺎﻣ مّﺪﻗ|ﺔﺣوﺮﻣ وأ ﺔﻳﻮﻬﺗ ﺮّﻓو|ﻦﻴﻣﺪﻘﻟاو ﻦﻴﻄﺑﻹاو ﻦﻄﺒﻟا ﻰﻠﻋ ﺰّﻛر ﻦّﺴﺤﺗ ﻮﻟ ﻰﺘﺣ",
               WarningAr = "ﻂﻘﻓ ةﺮﺗﺎﻓ هﺎﻴﻣ مﺪﺨﺘﺳا ،ﺔﻳراﺮﺣ ﺔﻣﺪﺻ ﺐﺒﺴﺗ ﺔﺠﻠﺜﻤﻟا هﺎﻴﻤﻟا",
               IconName = "heat"
            },
            new FirstAidGuide {
               TitleAr = "ﺊﺟﺎﻔﻣ جﺮﻋ وأ ﺮﺴﻛ", TitleEn = "Fracture",
               Keywords = "جﺮﻌﻴﺑ,ﻪﻠﺟر,ﻲﺸﻤﻴﺑ ﺶﻣ,جﺮﻋ,ﺮﺴﻛ",
               Urgency = UrgencyLevel.High, RequiresVetVisit = true,
               StepsAr = "فﺮﻄﻟا ﺖّﺒﺛ|ﺔﻤﻈﻌﻟا لّﺪﻌﺗ لوﺎﺤﺗ ﻻ|ﺎًﻣﺎﻤﺗ ناﻮﻴﺤﻟا ﺔﻛﺮﺣ ﻞﻠّﻗ ءوﺪﻬﺑ ةدﺎﻴﻌﻠﻟ ﻪّﺟﻮﺗ|ﺔﻧﻮﺗﺮﻛ وأ حﻮﻟ ﻞﺜﻣ ٍﻮﺘﺴﻣ ﺢﻄﺳ ﻰﻠﻋ ﻪﻠﻤﺣا|فﺮﻌﺗ ﻮﻟ ﺔﺘﻗﺆﻣ ةﺮﻴﺒﺠﺑ",
               WarningAr = "ﻮﻟ ﺔﺘﻗﺆﻣ ﺔﻣﺎﻤﻛ مﺪﺨﺘﺳا ،ﻢﻟﻷا ﻦﻣ ﺾﻌﻳ ﻦﻜﻤﻣ بﺎﺼﻤﻟا ناﻮﻴﺤﻟا مزﻻ",
               IconName = "bone"
            },
            new FirstAidGuide {
               TitleAr = "رﺮﻜﺘﻣ ءﻲﻗ وأ لﺎﻬﺳإ", TitleEn = "Vomiting and Diarrhea",
               Keywords = "ﻞﻛﺎﻴﺑ ﺶﻣ,ﻪﻨﻄﺑ,ﻊﻴﺟﺮﺗ,ءﻲﻗ,لﺎﻬﺳإ",
               Urgency = UrgencyLevel.Medium, RequiresVetVisit = true,
               StepsAr = "تﺎﻴﻤﻜﺑ ﺔﻔﻴﻈﻧ هﺎﻴﻣ ﺮّﻓو|ﻂﻘﻓ ﻦﻴﻐﻟﺎﺒﻠﻟ ﺔﻋﺎﺳ 12 ﻰﻟإ 6 ﻞﻛﻷا ﻊﻨﻣا ﺔﻋﺎﺳ 24 لﻼﺧ ﻒﺸﻛ ﺰﺠﺣا|ﺖﻗﻮﻟاو تاﺮﻤﻟا دﺪﻋ ﻞّﺠﺳ|زاﺮﺒﻟا وأ ءﻲﻘﻟا ﻲﻓ مد دﻮﺟو ﺐﻗار|ةرﺮﻜﺘﻣ ةﺮﻴﻐﺻ",
               WarningAr = "ﻪﻴﻓ ﻮﻟ اًرﻮﻓ ﻪّﺟﻮﺗو ،رﻮﻬﺷ 6 ﻦﻣ ﻞﻗأ رﺎﻐﺼﻟا ﻦﻋ ﻞﻛﻷا ﻊﻨﻤﺗ ﻻ مد",
               IconName = "stomach"
            },
            new FirstAidGuide {
               TitleAr = "تﺎﺠﻨﺸﺗ", TitleEn = "Seizures",
               Keywords = "عﺮﺻ,ﺶﻌﺗﺮﻴﺑ,ﺔﺸﻋر,ﺞﻨﺸﺗ",
               Urgency = UrgencyLevel.Emergency, RequiresVetVisit = true,
               StepsAr = "|ﻪﻤﻓ ﻲﻓ كﺪﻳإ ﻂﺤﺗ ﻻو ﻪﻧﺎﺴﻟ ﻚﺴﻤﺗ ﻻ|ﻪﻴﻟاﻮﺣ ﺔﺒﻠﺻ ﺔﺟﺎﺣ يأ ﺪﻌﺑا ﻪّﺟﻮﺗ|ءفد ﻪﻟ ﺮّﻓوو ﻪﻴّﻄﻏ أﺪﻬﻳ ﺎﻣ ﺪﻌﺑ|تاﻮﺻﻷاو ﺔﻳﻮﻘﻟا راﻮﻧﻷا ﻲﻔﻃا|ﺞﻨﺸﺘﻟا ﺔﻳﺎﻬﻧو ﺔﻳاﺪﺑ ﺖﻗو ﻞّﺠﺳ اًرﻮﻓ ةدﺎﻴﻌﻠﻟ",
               WarningAr = "ىﻮﺼﻗ ئراﻮﻃ ﺔﻟﺎﺣ يد ،رﺮﻜﺗ وأ ﻖﺋﺎﻗد 3 ﻦﻋ داز ﺞﻨﺸﺘﻟا ﻮﻟ",
               IconName = "brain"
            },
            new FirstAidGuide {
               TitleAr = "قوﺮﺣ", TitleEn = "Burns",
               Keywords = "ﺔﻨﺨﺳ هﺎﻴﻣ,رﺎﻧ,قﺮﺤﺗا,قوﺮﺣ,قﺮﺣ",
               Urgency = UrgencyLevel.High, RequiresVetVisit = true,
               StepsAr = "ﻒﻴﻈﻧ شﺎﺸﺑ ﻪﻴّﻄﻏ|ﻖﺋﺎﻗد 10 ةﺮﺗﺎﻓ ﺔﻳرﺎﺟ هﺎﻴﻤﺑ قﺮﺤﻟا نﺎﻜﻣ دّﺮﺑ ةدﺎﻴﻌﻠﻟ ﻪّﺟﻮﺗ|نﺎﻨﺳأ نﻮﺠﻌﻣ وأ ةﺪﺑز وأ ﻢﻳﺮﻛ ﻊﻀﺗ ﻻ|تﺎﻋﺎﻘﻓ يأ ﻊﻘﻔﺗ ﻻ|لﻮﻠﺒﻣ",
               WarningAr = "ﻞﻘﻨﻟا ﻞﺒﻗ ﺔﻘﻴﻗد 20 ﺮﻤﺘﺴﻣ ﻞﻴﺴﻏ جﺎﺘﺤﺗ ﺔﻴﺋﺎﻴﻤﻴﻜﻟا قوﺮﺤﻟا",
               IconName = "fire"
            });
         await db.SaveChangesAsync();
      }
   }
}
