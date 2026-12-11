using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Infrastructure.Data;
public static class Wave2Seeder
{
public static async Task SeedAsync(AleefDbContext db)
{
if (await db.VaccineSchedules.AnyAsync()) return;
db.VaccineSchedules.AddRange(
// Cats
new VaccineSchedule { Species = "ﺔﻄﻗ", VaccineName = "ﻂﻄﻘﻠﻟ ﻲﻋﺎﺑﺮﻟا",
FirstDoseAgeWeeks = 8, RepeatEveryMonths = 12, IsRequired = true,
Notes = "ﺎًﻳﻮﻨﺳ ﻢﺛ ﻊﻴﺑﺎﺳأ 3 قرﺎﻔﺑ ﻦﻴﺘﻋﺮﺟ" },
new VaccineSchedule { Species = "ﺔﻄﻗ", VaccineName = "رﺎﻌﺴﻟا",
FirstDoseAgeWeeks = 12, RepeatEveryMonths = 12, IsRequired = true,
Notes = "تﺎﻈﻓﺎﺤﻤﻟا ﺐﻠﻏأ ﻲﻓ ﺎًﻴﻧﻮﻧﺎﻗ يرﺎﺒﺟإ" },
new VaccineSchedule { Species = "ﺔﻄﻗ", VaccineName = "ﻂﻄﻘﻟا ﺎﻴﻤﻴﻛﻮﻟ",
FirstDoseAgeWeeks = 9, RepeatEveryMonths = 12, IsRequired = false,
Notes = "ﺖﻴﺒﻟا ةﺮﺑ جﺮﺨﺘﺑ ﻲﻠﻟا ﻂﻄﻘﻠﻟ ﻢﻬﻣ" },
new VaccineSchedule { Species = "ﺔﻄﻗ", VaccineName = "ناﺪﻳﺪﻟا درﺎﻃ",
FirstDoseAgeWeeks = 3, RepeatEveryMonths = 3, IsRequired = true,
Notes = "ةﺎﻴﺤﻟا ىﺪﻣ رﻮﻬﺷ 3 ﻞﻛ" },
// Dogs
new VaccineSchedule { Species = "ﺐﻠﻛ", VaccineName = "بﻼﻜﻠﻟ ﻲﻧﺎﻤﺜﻟا",
FirstDoseAgeWeeks = 6, RepeatEveryMonths = 12, IsRequired = true,
Notes = "3 ﺎًﻳﻮﻨﺳ ﻢﺛ ﻊﻴﺑﺎﺳأ 3 قرﺎﻔﺑ تﺎﻋﺮﺟ" },
new VaccineSchedule { Species = "ﺐﻠﻛ", VaccineName = "رﺎﻌﺴﻟا",
FirstDoseAgeWeeks = 12, RepeatEveryMonths = 12, IsRequired = true,
Notes = "ﺎًﻴﻧﻮﻧﺎﻗ يرﺎﺒﺟإ" },
new VaccineSchedule { Species = "ﺐﻠﻛ", VaccineName = "ﻲﺒﻠﻜﻟا لﺎﻌﺴﻟا",
FirstDoseAgeWeeks = 8, RepeatEveryMonths = 6, IsRequired = false,
Notes = "ﺔﻴﻧﺎﺗ بﻼﻜﺑ ﻂﻠﺘﺨﻴﺑ ﻮﻟ ﻢﻬﻣ" },
new VaccineSchedule { Species = "ﺐﻠﻛ", VaccineName = "ناﺪﻳﺪﻟا درﺎﻃ",
FirstDoseAgeWeeks = 2, RepeatEveryMonths = 3, IsRequired = true,
Notes = "ةﺎﻴﺤﻟا ىﺪﻣ رﻮﻬﺷ 3 ﻞﻛ" },
// Birds
new VaccineSchedule { Species = "ﺮﺋﺎﻃ", VaccineName = "ﻞﺳﺎﻛﻮﻴﻨﻟا",
FirstDoseAgeWeeks = 4, RepeatEveryMonths = 6, IsRequired = true,
Notes = "ﺮﺋﺎﻄﻟا عﻮﻧ ﺐﺴﺣ" },
// Rabbits
new VaccineSchedule { Species = "ﺐﻧرأ", VaccineName = "ﻲﺳوﺮﻴﻔﻟا ﻲﻓﺰﻨﻟا",
FirstDoseAgeWeeks = 10, RepeatEveryMonths = 12, IsRequired = true,
Notes = "ﺔﻳﻮﻨﺳ ﺔﻋﺮﺟ" });
await db.SaveChangesAsync();
}
}
