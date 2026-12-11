using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record DeviceTokenDto(string Token, string Platform);
[Authorize]
[ApiController]
[Route("api/devices")]
public class DevicesController : ControllerBase
{
private readonly AleefDbContext _db;
public DevicesController(AleefDbContext db) => _db = db;
private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
[HttpPost("register")]
public async Task<IActionResult> Register(DeviceTokenDto dto)
{
var row = await _db.DeviceTokens
.FirstOrDefaultAsync(d => d.UserId == UserId && d.Token == dto.Token);
if (row is null)
_db.DeviceTokens.Add(new DeviceToken
{
UserId = UserId, Token = dto.Token, Platform = dto.Platform
});
else
{
row.LastSeenAt = DateTime.UtcNow;
row.Platform = dto.Platform;
}
await _db.SaveChangesAsync();
return Ok(new { message = "Ø²ïºŽï»¬ïº ï»ŸØ§ ï»žï»´ïº ïº´ïº— ï»¢ïº—" });
}
[HttpDelete("unregister")]
public async Task<IActionResult> Unregister([FromQuery] string token)
{
var row = await _db.DeviceTokens
.FirstOrDefaultAsync(d => d.UserId == UserId && d.Token == token);
if (row is null) return NotFound();
_db.DeviceTokens.Remove(row);
await _db.SaveChangesAsync();
return Ok(new { message = "Ø²ïºŽï»¬ïº ï»ŸØ§ ï»žï»´ïº ïº´ïº— Ø¡ïºŽï»ï»ŸØ¥ ï»¢ïº—" });
}
}
