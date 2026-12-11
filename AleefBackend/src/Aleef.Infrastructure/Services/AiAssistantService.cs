using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Infrastructure.Services;
public record AiReply(
   string Message,
   UrgencyLevel Urgency,
   List<string> Steps,
   string? Warning,
   bool ShouldBook,
   Guid? MatchedGuideId);
public interface IAiAssistantService
{
   Task<AiReply> AnalyzeAsync(string userMessage, string? species);
}
/// <summary>
/// Rule based triage engine. Matches the user message against the
/// FirstAidGuides keyword table, returns steps and an urgency level.
/// Swap this implementation with an LLM call later; the interface stays.
/// </summary>
public class AiAssistantService : IAiAssistantService
{
   private readonly AleefDbContext _db;
   private static readonly string[] EmergencyWords =
   {
      "ﺔﻴﺑﺮﻋ ﻪﺘﺴﻫد" ,"ﻢﺳ" ,"قﺎﻨﺘﺧا" ,"ﺞﻨﺸﺗ" ,"ةراﺰﻐﺑ فﺰﻨﻴﺑ" ,"ﻲﻋﻮﻟا ﺪﻗﺎﻓ" ,"ﺲﻔﻨﺘﻴﺑ ﺶﻣ"
   };
   public AiAssistantService(AleefDbContext db) => _db = db;
   public async Task<AiReply> AnalyzeAsync(string userMessage, string? species)
   {
      var text = userMessage.Trim();
      if (EmergencyWords.Any(w => text.Contains(w,
StringComparison.OrdinalIgnoreCase)))
      {
         return new AiReply(
            "ﺔﺣﻮﺘﻔﻤﻟا تادﺎﻴﻌﻟا بﺮﻗأ ﻚﻠﺿﺮﻌﻫ ﺎﻧأو ،اًرﻮﻓ ةدﺎﻴﻋ بﺮﻗﻷ ﻪّﺟﻮﺗ .ئراﻮﻃ ﺔﻟﺎﺣ يد ﻲﺘﻗﻮﻟد.",
            UrgencyLevel.Emergency,
            new List<string> { "ﺖّﺒﺛ" ,"ﻖﻳﺮﻄﻟا ﻲﻓ ﺎﻨﺣإو ةدﺎﻴﻌﻟﺎﺑ ﻞﺼﺗا" ,"ﺮﻈﺘﻨﺗ ﻻ ﻪﺘﻛﺮﺣ ﻞﻠﻗو ناﻮﻴﺤﻟا" },
            "اًﺮﻴﻄﺧ نﻮﻜﻳ ﺪﻗ ﺔﻟﺎﺤﻟا هﺬﻫ ﻲﻓ ﺮﻴﺧﺄﺘﻟا",
            true, null);
      }
      var guides = await _db.FirstAidGuides
         .Where(g => g.Species == "All" || g.Species == (species ?? "All"))
         .ToListAsync();
      FirstAidGuide? best = null;
      var bestScore = 0;
      foreach (var g in guides)
      {
         var score = g.Keywords
            .Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Count(k => text.Contains(k.Trim(), StringComparison.OrdinalIgnoreCase));
         if (score > bestScore) { bestScore = score; best = g; }
      }
      if (best is null)
      {
         return new AiReply(
            "ﻞﻫو ،ﻰﺘﻣإ تأﺪﺑ ضاﺮﻋﻷا ،ناﻮﻴﺤﻟا عﻮﻧ ﻲﻟﻮﻗ .كﺪﻋﺎﺳأ نﺎﺸﻋ ﺮﺘﻛأ ﻞﻴﺻﺎﻔﺗ جﺎﺘﺤﻣ ؟يدﺎﻋ بﺮﺸﻳو ﻞﻛﺎﻴﺑ",
            UrgencyLevel.Low,
            new List<string>(),
            null,
            false, null);
      }
      var steps = best.StepsAr.Split('|',
StringSplitOptions.RemoveEmptyEntries).ToList();
      var intro = best.Urgency switch
      {
         UrgencyLevel.Emergency => $"ﻰﻟإ ﺮﻴﺸﺗ يد ضاﺮﻋﻷا {best.TitleAr}، ﻞﺧﺪﺗ جﺎﺘﺤﻳ هدو يرﻮﻓ.",
         UrgencyLevel.High => $"ﻦﻣ ﺔﺒﻳﺮﻗ يد ضاﺮﻋﻷا {best.TitleAr}، فﻮﺸﺗ ﻞﻀﻔﻳو ةدرﺎﻬﻨﻟا ﺐﻴﺒﻃ.",
         UrgencyLevel.Medium => $"نﻮﻜﺗ ﻦﻜﻤﻣ يد ضاﺮﻋﻷا {best.TitleAr}. تاﻮﻄﺨﻟا ﻊﺒﺗا ﺔﻋﺎﺳ 24 لﻼﺧ ﻒﺸﻛ ﺰﺠﺣاو يد.",
         _                => $"ﺎًﺒﻟﺎﻏ {best.TitleAr}. ﺐﻗارو يد تاﻮﻄﺨﻟا ﻊﺒﺗا ﺔﻟﺎﺤﻟا."
      };
      return new AiReply(
         intro,
         best.Urgency,
         steps,
         best.WarningAr,
         best.RequiresVetVisit,
         best.Id);
   }
}
