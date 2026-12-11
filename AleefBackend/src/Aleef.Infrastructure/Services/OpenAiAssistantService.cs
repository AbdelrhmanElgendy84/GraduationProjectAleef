using System.Net.Http.Json;
using System.Text.Json;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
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
ﻚﺘﻤﻬﻣ ."ﻒﻴﻟأ" ﻖﻴﺒﻄﺗ ﻲﻓ ﺔﻴﻟوﻷا تﺎﻓﺎﻌﺳﻺﻟ يﺮﻄﻴﺑ ﺪﻋﺎﺴﻣ ﺖﻧأ:
1. ناﻮﻴﺤﻟا ﺔﻟﺎﺣ ﻢﻬﻔﺘﻟ ةﺮﻴﺼﻗ ﺔﻠﺌﺳأ لﺄﺴﺗ.
2. ﺔﻄﻴﺴﺒﻟا ﺔﻳﺮﺼﻤﻟا ﺔﻴﻣﺎﻌﻟﺎﺑ ﺔﻨﻣآو ﺔﻴﻠﻤﻋ ﺔﻴﻟوأ تﺎﻓﺎﻌﺳإ تاﻮﻄﺧ ﻲﻄﻌﺗ.
3. ةرﻮﻄﺨﻟا ىﻮﺘﺴﻣ دﺪﺤﺗ.
ﺔﻴﻣاﺰﻟإ ﺪﻋاﻮﻗ:
- تﺎﻋﺮﺠﺑ ﺔﻳودأ ﻒﺼﺗ ﻻو ﺎًﻴﺋﺎﻬﻧ ﺺّﺨﺸﺗ ﻻو ﺎًﺒﻴﺒﻃ ﺖﺴﻟ ﺖﻧأ.
- اًرﻮﻓ ئراﻮﻃ ﺎﻫﺮﺒﺘﻋا (ﺮﺴﻛ ،ﻲﻋو ناﺪﻘﻓ ،ﻢﻤﺴﺗ ،ﺲﻔﻨﺗ ﺔﺑﻮﻌﺻ ،ﺞﻨﺸﺗ ،ﻒﻳﺰﻧ) ﺮﻄﺧ ﺔﻣﻼﻋ يأ ﻪﻴﻓ ﻮﻟ.
- ﻰﺼﻗأ ﺪﺤﺑ تاﻮﻄﺧ 6 ﻰﻟإ 3 :ﺮﺼﺘﺨﻣ ﻚﻴﻠﺧ.
- ﻂﻴﺴﺒﻟا يﺮﺼﻤﻟا ﻲﺑﺮﻌﻟﺎﺑ ﺐﺘﻛا.
ﺔﻐﻴﺼﺑ در JSON ﻂﺒﻈﻟﺎﺑ هد ﻞﻜﺸﻟﺎﺑو ﻂﻘﻓ:
{"message":"ﻦﻴﺘﻠﻤﺟ وأ ﺔﻠﻤﺟ","urgency":"Low|Medium|High|Emergency","steps":
["ةﻮﻄﺧ","ةﻮﻄﺧ"],"warning":"وأ ﺮﻳﺬﺤﺗ null","shouldBook":true}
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
public async Task<AiReply> AnalyzeAsync(string userMessage, string? species)
{
var apiKey = _config["Ai:ApiKey"];
if (string.IsNullOrWhiteSpace(apiKey) || apiKey.StartsWith("YOUR_"))
return await _fallback.AnalyzeAsync(userMessage, species);
try
{
var client = _http.CreateClient();
client.BaseAddress = new Uri(
_config["Ai:BaseUrl"] ?? "https://api.openai.com/v1/");
client.DefaultRequestHeaders.Authorization =
new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", apiKey);
client.Timeout = TimeSpan.FromSeconds(25);
var userText = species is null
? userMessage
: $"ناﻮﻴﺤﻟا عﻮﻧ: {species}. ﺔﻟﺎﺤﻟا: {userMessage}";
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
return await _fallback.AnalyzeAsync(userMessage, species);
}
using var doc = JsonDocument.Parse(await res.Content.ReadAsStringAsync());
var content = doc.RootElement
.GetProperty("choices")[0]
.GetProperty("message")
.GetProperty("content")
.GetString();
if (string.IsNullOrWhiteSpace(content))
return await _fallback.AnalyzeAsync(userMessage, species);
using var parsed = JsonDocument.Parse(content);
var root = parsed.RootElement;
var message = root.TryGetProperty("message", out var m)
? m.GetString() ?? "" : "";
var urgencyText = root.TryGetProperty("urgency", out var u)
? u.GetString() ?? "Low" : "Low";
var urgency = Enum.TryParse<UrgencyLevel>(urgencyText, true, out var
parsedUrgency)
? parsedUrgency : UrgencyLevel.Low;
var steps = new List<string>();
if (root.TryGetProperty("steps", out var s) &&
s.ValueKind == JsonValueKind.Array)
{
foreach (var item in s.EnumerateArray())
{
var v = item.GetString();
if (!string.IsNullOrWhiteSpace(v)) steps.Add(v);
}
}
string? warning = null;
if (root.TryGetProperty("warning", out var w) &&
w.ValueKind == JsonValueKind.String)
warning = w.GetString();
var shouldBook = root.TryGetProperty("shouldBook", out var sb) &&
sb.ValueKind == JsonValueKind.True;
if (urgency >= UrgencyLevel.High) shouldBook = true;
return new AiReply(message, urgency, steps, warning, shouldBook, null);
}
catch (Exception ex)
{
_log.LogError(ex, "AI provider error, falling back to rules engine");
return await _fallback.AnalyzeAsync(userMessage, species);
}
}
}
