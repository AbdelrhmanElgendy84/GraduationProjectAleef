using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
namespace Aleef.Api.Controllers;
[Authorize]
[ApiController]
[Route("api/uploads")]
public class UploadsController : ControllerBase
{
private readonly IWebHostEnvironment _env;
private static readonly string[] Allowed =
{ ".jpg", ".jpeg", ".png", ".webp", ".heic", ".pdf" };
private const long MaxBytes = 8 * 1024 * 1024;
public UploadsController(IWebHostEnvironment env) => _env = env;
[HttpPost]
[RequestSizeLimit(10_000_000)]
public async Task<IActionResult> Upload(IFormFile file, [FromQuery] string folder =
"general")
{
if (file is null || file.Length == 0)
return BadRequest(new { message = "No file was selected." });
if (file.Length > MaxBytes)
return BadRequest(new { message = "File size exceeds 8 MB." });
var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
if (!Allowed.Contains(ext))
return BadRequest(new { message = "Unsupported file type." });
var safeFolder = string.Join("_",
folder.Split(Path.GetInvalidFileNameChars()));
var root = Path.Combine(
_env.ContentRootPath, "wwwroot", "uploads", safeFolder);
Directory.CreateDirectory(root);
var name = $"{Guid.NewGuid():N}{ext}";
var fullPath = Path.Combine(root, name);
await using (var stream = System.IO.File.Create(fullPath))
await file.CopyToAsync(stream);
var url = $"{Request.Scheme}://{Request.Host}/uploads/{safeFolder}/{name}";
return Ok(new { url, fileName = name, sizeBytes = file.Length });
}
}
