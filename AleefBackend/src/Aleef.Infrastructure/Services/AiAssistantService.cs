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
    Task<AiReply> AnalyzeAsync(string userMessage, string? species, string? petContext = null);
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
        "not breathing", "can't breathe", "cannot breathe", "difficulty breathing",
        "unconscious", "passed out", "fainted", "seizure", "seizures",
        "bleeding heavily", "severe bleeding", "bleeding", "choking",
        "poison", "poisoned", "hit by car", "car accident", "broken bone",
        "فاقد الوعي", "مش بيتنفس", "نزيف", "تسمم", "اختناق", "تشنج"
    };

    public AiAssistantService(AleefDbContext db) => _db = db;

    public async Task<AiReply> AnalyzeAsync(string userMessage, string? species, string? petContext = null)
    {
        var text = userMessage.Trim();
        var petPrefix = string.IsNullOrWhiteSpace(petContext)
            ? string.Empty
            : $"[Pet profile: {petContext}]\n";

        if (EmergencyWords.Any(w => text.Contains(w, StringComparison.OrdinalIgnoreCase)))
        {
            return new AiReply(
                $"{petPrefix}This looks like an emergency. Please head to the nearest veterinary clinic immediately—I will help you find the closest open clinics.",
                UrgencyLevel.Emergency,
                new List<string>
                {
                    "Keep your pet calm and minimize movement.",
                    "Call the nearest emergency vet clinic while on your way.",
                    "Do not give food, water, or any human medication."
                },
                "Any delay in this situation can be dangerous.",
                true,
                null);
        }

        var normalizedSpecies = NormalizeSpecies(species);
        var guides = await _db.FirstAidGuides
            .Where(g => g.Species == "All" || (normalizedSpecies != null && g.Species == normalizedSpecies))
            .ToListAsync();

        FirstAidGuide? best = null;
        var bestScore = 0;
        foreach (var g in guides)
        {
            var score = g.Keywords
                .Split(',', StringSplitOptions.RemoveEmptyEntries)
                .Count(k => text.Contains(k.Trim(), StringComparison.OrdinalIgnoreCase));
            if (score > bestScore)
            {
                bestScore = score;
                best = g;
            }
        }

        if (best is null)
        {
            var askPetHint = string.IsNullOrWhiteSpace(petContext)
                ? "Please also tell me your pet's species (e.g., cat, dog), "
                : string.Empty;
            return new AiReply(
                $"{petPrefix}I need a bit more detail to help you better. {askPetHint}when did the symptoms start, and is your pet eating and drinking normally?",
                UrgencyLevel.Low,
                new List<string>(),
                null,
                false,
                null);
        }

        var title = !string.IsNullOrWhiteSpace(best.TitleEn) ? best.TitleEn : best.TitleAr;
        var steps = best.StepsAr
            .Split('|', StringSplitOptions.RemoveEmptyEntries)
            .Select(s => s.Trim())
            .Where(s => s.Length > 0)
            .ToList();

        var intro = best.Urgency switch
        {
            UrgencyLevel.Emergency => $"{petPrefix}These symptoms point to {title}, which requires immediate veterinary intervention.",
            UrgencyLevel.High => $"{petPrefix}These symptoms are consistent with {title}. It is strongly recommended to see a vet today.",
            UrgencyLevel.Medium => $"{petPrefix}These symptoms may indicate {title}. Follow the steps below and book a checkup within 24 hours if they persist.",
            _ => $"{petPrefix}This looks like {title}. Follow these steps and monitor your pet closely."
        };

        return new AiReply(
            intro,
            best.Urgency,
            steps,
            best.WarningAr,
            best.RequiresVetVisit,
            best.Id);
    }

    private static string? NormalizeSpecies(string? species)
    {
        if (string.IsNullOrWhiteSpace(species)) return null;
        return species.Trim().ToLowerInvariant() switch
        {
            "cat" or "قطة" => "Cat",
            "dog" or "كلب" => "Dog",
            "bird" or "طائر" => "Bird",
            "rabbit" or "أرنب" => "Rabbit",
            _ => species.Trim()
        };
    }
}
