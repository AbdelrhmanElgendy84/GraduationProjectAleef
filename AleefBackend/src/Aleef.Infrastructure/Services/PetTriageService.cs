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
"ﺲﻔﻨﺘﻴﺑ ﺶﻣ",
"ﺲﻔﻨﺘﻳ ﻻ",
"ﺲﻔﻨﺘﻟا ﻲﻓ ةﺪﻳﺪﺷ ﺔﺑﻮﻌﺻ",
"ﻲﻋﻮﻟا ﺪﻗﺎﻓ",
"ﻲﻋﻮﻟا ﺪﻘﻓ",
"ﺞﻨﺸﺗ",
"تﺎﺠﻨﺸﺗ",
"ﺪﻳﺪﺷ ﻒﻳﺰﻧ",
"ةراﺰﻐﺑ فﺰﻨﻴﺑ",
"قﺎﻨﺘﺧا",
"ﻢﺳ",
"ﻢﻤﺴﺗ",
"ﺔﻴﺑﺮﻋ ﻪﺘﺴﻫد",
"ةرﺎﻴﺳ ثدﺎﺣ",
"ءﺎﻗرز ﺔﺜﻟ",
"قرزأ نﺎﺴﻠﻟا نﻮﻟ",
"مش قادر يتنفس",
"صعوبة في التنفس",
"فاقد الوعي",
"فقدان الوعي",
"نزيف",
"تسمم",
"اختناق",
"not breathing",
"can't breathe",
"cannot breathe",
"difficulty breathing",
"unconscious",
"seizure",
"seizures",
"choking",
"poisoned"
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
return RulesFallback(completeText);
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
return RulesFallback(completeText);
}
}
private async Task<TriageResult> AnalyzeUsingModelAsync(
string apiKey,
string petInformation,
string answers,
CancellationToken cancellationToken)
{
var baseUrl = _configuration["Ai:BaseUrl"]
?? "https://api.openai.com/v1/";
var model = _configuration["Ai:Model"]
?? "gpt-4o-mini";
_http.BaseAddress = new Uri(baseUrl);
_http.DefaultRequestHeaders.Authorization =
new AuthenticationHeaderValue("Bearer", apiKey);
var systemPrompt = """
ﻒﻴﻟأ ﻖﻴﺒﻄﺗ ﻞﺧاد ﺔﻳﺮﻄﻴﺑ ﺔﻴﻟوأ تﺎﻓﺎﻌﺳإ ﺪﻋﺎﺴﻣ ﺖﻧأ.
ﺎًﻴﺒﻃ ﺎًﺼﻴﺨﺸﺗ ﺖﺴﻴﻟو ﺔﻨﻣآ ﺔﻣﺎﻋ تادﺎﺷرإ ﻢﻳﺪﻘﺗ ﻚﺘﻤﻬﻣ.
ﺔﻴﻣاﺰﻟإ ﺪﻋاﻮﻗ:
1. ضﺮﻣ ﺺﻴﺨﺸﺗ ﻦﻣ ﺪﻛﺄﺘﻣ ﻚﻧإ ﻞﻘﺗ ﻻ.
2. ﺔﻳﺮﻄﻴﺑ وأ ﺔﻳﺮﺸﺑ ﺔﻳودأ تﺎﻋﺮﺟ ﻒﺼﺗ ﻻ.
3. ﻦﻳﺮﺒﺳأ وأ ﻦﻴﻓوﺮﺑﻮﺒﻳإ وأ لﻮﻣﺎﺘﻴﺳارﺎﺒﺑ ﺢﺼﻨﺗ ﻻ.
4. ﻢﻤﺴﺗ وأ ﺪﻳﺪﺷ ﻒﻳﺰﻧ وأ ﺞﻨﺸﺗ وأ ﻲﻋو ﺪﻘﻓ وأ ﺲﻔﻨﺗ ﺔﺑﻮﻌﺻ تﺪﺟوُ اذإ،
ﻞﻌﺟا urgency ﺔﻳوﺎﺴﻣ Emergency.
5. رﺎﺼﺘﺧﺎﺑو ﺔﻳﺮﺼﻤﻟا ﺔﺠﻬﻠﻟﺎﺑ ﺔﺑﺎﺟﻹا ﻞﻌﺟا.
6. ﻊﺟرأ JSON نوﺪﺑ ﻂﻘﻓ Markdown.
ﻞﻜﺷ JSON:
{
"summary": "ضاﺮﻋﻷا ﺺﺨﻠﻣ",
"urgency": "Low|Medium|High|Emergency",
"recommendation": "ﺔﺣﺮﺘﻘﻤﻟا ﺔﻨﻣﻵا تاﻮﻄﺨﻟا",
"shouldBook": true,
"isEmergency": false
}
""";
var userPrompt = $"""
ناﻮﻴﺤﻟا تﺎﻧﺎﻴﺑ:
{petInformation}
مﺪﺨﺘﺴﻤﻟا تﺎﺑﺎﺟإ:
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
using var request = new HttpRequestMessage(
HttpMethod.Post,
"chat/completions");
request.Content = new StringContent(
JsonSerializer.Serialize(requestBody),
Encoding.UTF8,
"application/json");
using var response = await _http.SendAsync(
request,
cancellationToken);
response.EnsureSuccessStatusCode();
var responseText = await response.Content.ReadAsStringAsync(
cancellationToken);
using var responseJson = JsonDocument.Parse(responseText);
var content = responseJson.RootElement
.GetProperty("choices")[0]
.GetProperty("message")
.GetProperty("content")
.GetString();
if (string.IsNullOrWhiteSpace(content))
return RulesFallback(answers);
using var resultJson = JsonDocument.Parse(content);
var root = resultJson.RootElement;
var urgency = root.TryGetProperty("urgency", out var urgencyValue)
? urgencyValue.GetString() ?? "Medium"
: "Medium";
if (urgency is not ("Low" or "Medium" or "High" or "Emergency"))
urgency = "Medium";
return new TriageResult(
root.TryGetProperty("summary", out var summary)
? summary.GetString() ?? "ضاﺮﻋﻷا ﻞﻴﻠﺤﺗ ﻢﺗ"
: "ضاﺮﻋﻷا ﻞﻴﻠﺤﺗ ﻢﺗ",
urgency,
root.TryGetProperty("recommendation", out var recommendation)
? recommendation.GetString() ?? SafeDefaultAdvice()
: SafeDefaultAdvice(),
root.TryGetProperty("shouldBook", out var shouldBook)
? shouldBook.GetBoolean()
: urgency != "Low",
urgency == "Emergency" ||
(root.TryGetProperty("isEmergency", out var emergency)
&& emergency.GetBoolean()));
}
private static TriageResult RulesFallback(string text)
{
var normalizedText = NormalizeForMatch(text);
var highKeywords = new[]
{
"ﻞﻛﺎﻴﺑ ﺶﻣ",
"رﺮﻜﺘﻣ ءﻲﻗ",
"ﺮﻴﺘﻛ ﻊﻴﺟﺮﺗ",
"ﺪﻳﺪﺷ لﺎﻬﺳإ",
"مد",
"ﺪﻳﺪﺷ ﻢﻟأ",
"ﻒﻘﻳ ردﺎﻗ ﺶﻣ",
"ﺪﻳﺪﺷ لﻮﻤﺧ"
};
var mediumKeywords = new[]
{
"ءﻲﻗ",
"ﻊﻴﺟﺮﺗ",
"لﺎﻬﺳإ",
"ﺔﺤﻛ",
"ﺔﻜﺣ",
"لﻮﻤﺧ",
"ﻂﻴﺸﻧ ﺶﻣ"
};
if (highKeywords.Any(x => normalizedText.Contains(
NormalizeForMatch(x), StringComparison.OrdinalIgnoreCase)))
{
return new TriageResult(
"ﺐﻳﺮﻗ يﺮﻄﻴﺑ ﻢﻴﻴﻘﺗ جﺎﺘﺤﺗ ضاﺮﻋﻷا.",
"High",
"هرﺎﺒﺟإ نوﺪﺑ هﺎﻴﻣ ﺮّﻓو ،يدﺎﻫ نﺎﻜﻣ ﻲﻓ ناﻮﻴﺤﻟا ﻲﻠﺧ، "
+ "مﻮﻴﻟا ﺲﻔﻧ ﻲﻓ ﻒﺸﻛ ﺰﺠﺣا .يﺮﺸﺑ ءاود يأ ﺶﻳّﺪﺘﻣو.",
true,
false);
}
if (mediumKeywords.Any(x => normalizedText.Contains(
NormalizeForMatch(x), StringComparison.OrdinalIgnoreCase)))
{
return new TriageResult(
"ﺔﻌﺑﺎﺘﻣ جﺎﺘﺤﺗو ﺔﻄﺳﻮﺘﻣ ضاﺮﻋﻷا.",
"Medium",
"تداز ضاﺮﻋﻷا ﻮﻟ .طﺎﺸﻨﻟاو ﺲﻔﻨﺘﻟاو بﺮﺸﻟاو ﻞﻛﻷا ﺐﻗار "
+ "ﺔﻋﺎﺳ 24 لﻼﺧ ﻒﺸﻛ ﺰﺠﺣا تﺮﻤﺘﺳا وأ.",
true,
false);
}
return new TriageResult(
"ﺔﻴﻟﺎﺤﻟا تﺎﻧﺎﻴﺒﻟا ﻦﻣ ﺔﺤﺿاو ئراﻮﻃ ﺔﻣﻼﻋ ﺪﺟﻮﺗ ﻻ.",
"Low",
"رﻮﻫﺪﺗ ﺮﻬﻇ ﻮﻟ .هﺎﻴﻤﻟاو ﺔﺣاﺮﻟا ﻪﻟ ﺮﻓوو ناﻮﻴﺤﻟا ﺐﻗار "
+ "يﺮﻄﻴﺑ ﺐﻴﺒﻃ ﻊﻣ ﻞﺻاﻮﺗ ضاﺮﻋﻷا تﺮﻤﺘﺳا وأ.",
false,
false);
}
private static TriageResult EmergencyResult()
{
return new TriageResult(
"ﺔﻠﻤﺘﺤﻣ ئراﻮﻃ ﺔﻣﻼﻋ فﺎﺸﺘﻛا ﻢﺗ.",
"Emergency",
"ﺲﻔﻨﺘﻟا ىﺮﺠﻣ ﻰﻠﻋ ﻆﻓﺎﺣ .ﺔﻳﺮﻄﻴﺑ ئراﻮﻃ بﺮﻗﻷ اًرﻮﻓ ﻪﺠﺗا، "
+ "نﺎﻣأو ءوﺪﻬﺑ ناﻮﻴﺤﻟا ﻞﻘﻧاو ،ءاود وأ ﻞﻛأ ﺶﻣﺪﻘﺘﻣو.",
true,
true);
}
private static string SafeDefaultAdvice()
{
return "يﺮﺸﺑ ءاود يأ ﺶﻣﺪﻘﺘﻣو ناﻮﻴﺤﻟا ﺐﻗار. "
+ "تداز وأ ضاﺮﻋﻷا تﺮﻤﺘﺳا اذإ ﺎًﻳﺮﻄﻴﺑ ﺎﻔًﺸﻛ ﺰﺠﺣا.";
}
}
