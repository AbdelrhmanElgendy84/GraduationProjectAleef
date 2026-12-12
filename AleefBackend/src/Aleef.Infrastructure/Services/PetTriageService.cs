using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Configuration;

namespace Aleef.Infrastructure.Services;

public record TriageResult(
    string Summary,
    string Urgency,
    string Recommendation,
    bool ShouldBook,
    bool IsEmergency);

public class PetTriageService
{
    private readonly HttpClient _http;
    private readonly IConfiguration _configuration;

    private static readonly string[] EmergencyKeywords =
    {
        "not breathing",
        "can't breathe",
        "cannot breathe",
        "difficulty breathing",
        "trouble breathing",
        "unconscious",
        "passed out",
        "seizure",
        "seizures",
        "severe bleeding",
        "heavy bleeding",
        "bleeding heavily",
        "choking",
        "poison",
        "poisoned",
        "hit by car",
        "car accident",
        "blue gums",
        "blue tongue",
        "مش قادر يتنفس",
        "صعوبة في التنفس",
        "فاقد الوعي",
        "فقدان الوعي",
        "نزيف",
        "تسمم",
        "اختناق"
    };

    public PetTriageService(
        HttpClient http,
        IConfiguration configuration)
    {
        _http = http;
        _configuration = configuration;
    }

    public static bool ContainsEmergencyKeyword(string text)
    {
        var normalizedText = NormalizeForMatch(text);
        return EmergencyKeywords.Any(keyword => normalizedText.Contains(
            NormalizeForMatch(keyword), StringComparison.OrdinalIgnoreCase));
    }

    private static string NormalizeForMatch(string value)
    {
        return value.Normalize(NormalizationForm.FormKC)
            .Replace('أ', 'ا')
            .Replace('إ', 'ا')
            .Replace('آ', 'ا')
            .Replace('ى', 'ي')
            .ToLowerInvariant();
    }

    public async Task<TriageResult> AnalyzeAsync(
        string petInformation,
        IReadOnlyDictionary<string, string> answers,
        CancellationToken cancellationToken = default)
    {
        var completeText = string.Join(
            Environment.NewLine,
            answers.Select(x => $"{x.Key}: {x.Value}"));

        if (ContainsEmergencyKeyword(completeText))
        {
            return EmergencyResult();
        }

        var apiKey = _configuration["Ai:ApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey) ||
            apiKey.StartsWith("YOUR_", StringComparison.OrdinalIgnoreCase))
        {
            return RulesFallback(completeText, petInformation);
        }

        try
        {
            return await AnalyzeUsingModelAsync(
                apiKey,
                petInformation,
                completeText,
                cancellationToken);
        }
        catch
        {
            return RulesFallback(completeText, petInformation);
        }
    }

    private async Task<TriageResult> AnalyzeUsingModelAsync(
        string apiKey,
        string petInformation,
        string answers,
        CancellationToken cancellationToken)
    {
        var baseUrl = _configuration["Ai:BaseUrl"] ?? "https://api.openai.com/v1/";
        var model = _configuration["Ai:Model"] ?? "gpt-4o-mini";

        _http.BaseAddress = new Uri(baseUrl);
        _http.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", apiKey);

        var systemPrompt = """
You are a veterinary first-aid triage assistant inside the Aleef app.
Your task is to provide safe general guidance, NOT a medical diagnosis.
Mandatory rules:
1. Never claim certainty about a diagnosis.
2. Never prescribe veterinary or human medication dosages.
3. Never recommend paracetamol, ibuprofen, or aspirin.
4. If there is difficulty breathing, loss of consciousness, seizures, severe bleeding, or suspected poisoning, set urgency to Emergency.
5. Keep the answer concise and clear in English, tailored to the pet's details.
6. Return ONLY valid JSON without Markdown.
JSON format:
{
  "summary": "Brief summary of symptoms",
  "urgency": "Low|Medium|High|Emergency",
  "recommendation": "Safe recommended next steps",
  "shouldBook": true,
  "isEmergency": false
}
""";

        var userPrompt = $"""
Pet Information:
{petInformation}

User Answers:
{answers}
""";

        var requestBody = new
        {
            model,
            temperature = 0.2,
            response_format = new { type = "json_object" },
            messages = new object[]
            {
                new { role = "system", content = systemPrompt },
                new { role = "user", content = userPrompt }
            }
        };

        using var request = new HttpRequestMessage(HttpMethod.Post, "chat/completions");
        request.Content = new StringContent(
            JsonSerializer.Serialize(requestBody),
            Encoding.UTF8,
            "application/json");

        using var response = await _http.SendAsync(request, cancellationToken);
        response.EnsureSuccessStatusCode();

        var responseText = await response.Content.ReadAsStringAsync(cancellationToken);
        using var responseJson = JsonDocument.Parse(responseText);
        var content = responseJson.RootElement
            .GetProperty("choices")[0]
            .GetProperty("message")
            .GetProperty("content")
            .GetString();

        if (string.IsNullOrWhiteSpace(content))
            return RulesFallback(answers, petInformation);

        using var resultJson = JsonDocument.Parse(content);
        var root = resultJson.RootElement;

        var urgency = root.TryGetProperty("urgency", out var urgencyValue)
            ? urgencyValue.GetString() ?? "Medium"
            : "Medium";

        if (urgency is not ("Low" or "Medium" or "High" or "Emergency"))
            urgency = "Medium";

        return new TriageResult(
            root.TryGetProperty("summary", out var summary)
                ? summary.GetString() ?? "Symptoms analyzed."
                : "Symptoms analyzed.",
            urgency,
            root.TryGetProperty("recommendation", out var recommendation)
                ? recommendation.GetString() ?? SafeDefaultAdvice()
                : SafeDefaultAdvice(),
            root.TryGetProperty("shouldBook", out var shouldBook)
                ? shouldBook.GetBoolean()
                : urgency != "Low",
            urgency == "Emergency" ||
            (root.TryGetProperty("isEmergency", out var emergency) && emergency.GetBoolean()));
    }

    private static TriageResult RulesFallback(string text, string petInformation)
    {
        var normalizedText = NormalizeForMatch(text);
        var petPrefix = string.IsNullOrWhiteSpace(petInformation) || petInformation == "No pet selected"
            ? string.Empty
            : $"Pet: {petInformation}. ";

        var highKeywords = new[]
        {
            "not eating", "won't eat", "refusing food", "repeated vomiting", "vomiting a lot",
            "severe diarrhea", "blood", "bloody", "severe pain", "can't stand", "cannot stand",
            "very lethargic", "high fever", "fever"
        };

        var mediumKeywords = new[]
        {
            "vomit", "vomiting", "diarrhea", "cough", "coughing", "scratching",
            "itching", "lethargic", "lethargy", "not active", "limping", "sneezing"
        };

        if (highKeywords.Any(x => normalizedText.Contains(NormalizeForMatch(x), StringComparison.OrdinalIgnoreCase)))
        {
            return new TriageResult(
                $"{petPrefix}Symptoms require prompt veterinary evaluation.",
                "High",
                "Keep your pet in a quiet space, offer fresh water without forcing it, do not give any human medication, and book a vet visit today.",
                true,
                false);
        }

        if (mediumKeywords.Any(x => normalizedText.Contains(NormalizeForMatch(x), StringComparison.OrdinalIgnoreCase)))
        {
            return new TriageResult(
                $"{petPrefix}Moderate symptoms that require close monitoring.",
                "Medium",
                "Monitor appetite, drinking, breathing, and energy levels. Book a checkup within 24 hours if symptoms persist or worsen.",
                true,
                false);
        }

        return new TriageResult(
            $"{petPrefix}No obvious emergency signs detected from the current information.",
            "Low",
            "Monitor your pet closely and provide rest and fresh water. Contact a veterinarian if symptoms continue or worsen.",
            false,
            false);
    }

    private static TriageResult EmergencyResult()
    {
        return new TriageResult(
            "Potential emergency sign detected.",
            "Emergency",
            "Head to the nearest emergency veterinary clinic immediately. Keep the airway clear, avoid giving food or medication, and transport your pet calmly and safely.",
            true,
            true);
    }

    private static string SafeDefaultAdvice()
    {
        return "Monitor your pet closely and do not give any human medication. Book a veterinary checkup if symptoms persist or worsen.";
    }
}
