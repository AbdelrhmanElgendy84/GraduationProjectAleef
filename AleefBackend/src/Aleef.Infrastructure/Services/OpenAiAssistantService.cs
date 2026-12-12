using System.Net.Http.Json;
using System.Text.Json;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Aleef.Infrastructure.Services;

/// <summary>
/// Calls an OpenAI compatible chat endpoint for triage.
/// If no API key is configured, or the call fails,
/// it falls back to the local rule based engine so the app never breaks.
/// </summary>
public class OpenAiAssistantService : IAiAssistantService
{
    private readonly IHttpClientFactory _http;
    private readonly IConfiguration _config;
    private readonly AleefDbContext _db;
    private readonly ILogger<OpenAiAssistantService> _log;
    private readonly AiAssistantService _fallback;

    private const string SystemPrompt = """
You are a veterinary first-aid assistant in the Aleef app. Your job:
1. Ask brief clarifying questions if needed to understand the pet's condition.
2. Provide safe, practical first-aid steps in clear, simple English, tailored to the pet's profile if provided.
3. Determine the urgency level.

Mandatory rules:
- You are not a licensed vet: never claim a definitive diagnosis and never prescribe medication doses.
- Never recommend aspirin, ibuprofen, or paracetamol/acetaminophen.
- Treat any red flag (bleeding, seizures, loss of consciousness, difficulty breathing, poisoning, fracture) as Emergency immediately.
- Keep it concise: 3 to 6 steps maximum.
- Respond in English.

Return ONLY valid JSON matching this exact schema:
{"message":"1-2 sentences","urgency":"Low|Medium|High|Emergency","steps":["step 1","step 2"],"warning":"warning text or null","shouldBook":true}
""";

    public OpenAiAssistantService(
        IHttpClientFactory http,
        IConfiguration config,
        AleefDbContext db,
        ILogger<OpenAiAssistantService> log)
    {
        _http = http;
        _config = config;
        _db = db;
        _log = log;
        _fallback = new AiAssistantService(db);
    }

    public async Task<AiReply> AnalyzeAsync(string userMessage, string? species, string? petContext = null)
    {
        var apiKey = _config["Ai:ApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey) || apiKey.StartsWith("YOUR_"))
            return await _fallback.AnalyzeAsync(userMessage, species, petContext);

        try
        {
            var client = _http.CreateClient();
            client.BaseAddress = new Uri(_config["Ai:BaseUrl"] ?? "https://api.openai.com/v1/");
            client.DefaultRequestHeaders.Authorization =
                new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", apiKey);
            client.Timeout = TimeSpan.FromSeconds(25);

            var userText = !string.IsNullOrWhiteSpace(petContext)
                ? $"Pet profile: {petContext}\nCondition: {userMessage}"
                : species is null
                    ? userMessage
                    : $"Pet species: {species}. Condition: {userMessage}";

            var payload = new
            {
                model = _config["Ai:Model"] ?? "gpt-4o-mini",
                temperature = 0.3,
                response_format = new { type = "json_object" },
                messages = new object[]
                {
                    new { role = "system", content = SystemPrompt },
                    new { role = "user", content = userText }
                }
            };

            var res = await client.PostAsJsonAsync("chat/completions", payload);
            if (!res.IsSuccessStatusCode)
            {
                _log.LogWarning("AI call failed with {Status}", res.StatusCode);
                return await _fallback.AnalyzeAsync(userMessage, species, petContext);
            }

            using var doc = JsonDocument.Parse(await res.Content.ReadAsStringAsync());
            var content = doc.RootElement
                .GetProperty("choices")[0]
                .GetProperty("message")
                .GetProperty("content")
                .GetString();

            if (string.IsNullOrWhiteSpace(content))
                return await _fallback.AnalyzeAsync(userMessage, species, petContext);

            using var parsed = JsonDocument.Parse(content);
            var root = parsed.RootElement;
            var message = root.TryGetProperty("message", out var m) ? m.GetString() ?? "" : "";
            var urgencyText = root.TryGetProperty("urgency", out var u) ? u.GetString() ?? "Low" : "Low";
            var urgency = Enum.TryParse<UrgencyLevel>(urgencyText, true, out var parsedUrgency)
                ? parsedUrgency
                : UrgencyLevel.Low;

            var steps = new List<string>();
            if (root.TryGetProperty("steps", out var s) && s.ValueKind == JsonValueKind.Array)
            {
                foreach (var item in s.EnumerateArray())
                {
                    var v = item.GetString();
                    if (!string.IsNullOrWhiteSpace(v)) steps.Add(v);
                }
            }

            string? warning = null;
            if (root.TryGetProperty("warning", out var w) && w.ValueKind == JsonValueKind.String)
                warning = w.GetString();

            var shouldBook = root.TryGetProperty("shouldBook", out var sb) && sb.ValueKind == JsonValueKind.True;
            if (urgency >= UrgencyLevel.High) shouldBook = true;

            return new AiReply(message, urgency, steps, warning, shouldBook, null);
        }
        catch (Exception ex)
        {
            _log.LogError(ex, "AI provider error, falling back to rules engine");
            return await _fallback.AnalyzeAsync(userMessage, species, petContext);
        }
    }
}
