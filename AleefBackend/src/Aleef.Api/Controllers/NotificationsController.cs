using System.Security.Claims;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
[Authorize]
[ApiController]
[Route("api/notifications")]
public class NotificationsController : ControllerBase
{
private readonly AleefDbContext _db;
public NotificationsController(AleefDbContext db) => _db = db;
private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
[HttpGet]
public async Task<IActionResult> All([FromQuery] int page = 1)
{
var items = await _db.Notifications
.Where(n => n.UserId == UserId)
.OrderByDescending(n => n.CreatedAt)
.Skip((page - 1) * 30).Take(30)
.Select(n => new
{
n.Id, n.Title, n.Body, n.Type,
n.RelatedId, n.IsRead, n.CreatedAt
})
.ToListAsync();
var unread = await _db.Notifications
.CountAsync(n => n.UserId == UserId && !n.IsRead);
return Ok(new { unread, items });
}
[HttpGet("unread-count")]
public async Task<IActionResult> UnreadCount()
=> Ok(new
{
count = await _db.Notifications
.CountAsync(n => n.UserId == UserId && !n.IsRead)
});
[HttpPatch("{id:guid}/read")]
public async Task<IActionResult> Read(Guid id)
{
var n = await _db.Notifications
.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
if (n is null) return NotFound();
n.IsRead = true;
await _db.SaveChangesAsync();
return Ok(new { message = "Marked as read." });
}
[HttpPatch("read-all")]
public async Task<IActionResult> ReadAll()
{
await _db.Notifications
.Where(n => n.UserId == UserId && !n.IsRead)
   .ExecuteUpdateAsync(s => s.SetProperty(n => n.IsRead, true));
return Ok(new { message = "All notifications marked as read." });
}
[HttpDelete("{id:guid}")]
public async Task<IActionResult> Delete(Guid id)
{
var n = await _db.Notifications
.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
if (n is null) return NotFound();
_db.Notifications.Remove(n);
await _db.SaveChangesAsync();
return Ok(new { message = "Notification deleted." });
}
}

