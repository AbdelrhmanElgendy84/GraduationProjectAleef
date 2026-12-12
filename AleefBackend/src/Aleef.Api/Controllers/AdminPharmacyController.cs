using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Api.Controllers;

public record MedicineFormDto(
    string Name,
    string Subtitle,
    string Category,
    string? Description,
    decimal Price,
    int StockQuantity,
    string? ImageUrl,
    bool IsActive = true);

public record OrderStatusDto(string Status);

[Authorize(Policy = "AdminOnly")]
[ApiController]
[Route("api/admin/pharmacy")]
public class AdminPharmacyController : ControllerBase
{
    private readonly AleefDbContext _db;
    public AdminPharmacyController(AleefDbContext db) => _db = db;

    [HttpGet("medicines")]
    public async Task<IActionResult> Medicines()
        => Ok(await _db.Medicines
            .OrderByDescending(m => m.CreatedAt)
            .ToListAsync());

    [HttpPost("medicines")]
    public async Task<IActionResult> CreateMedicine(MedicineFormDto dto)
    {
        var med = new Medicine
        {
            Name = dto.Name.Trim(),
            Subtitle = dto.Subtitle.Trim(),
            Category = dto.Category.Trim(),
            Description = dto.Description,
            Price = dto.Price,
            StockQuantity = dto.StockQuantity,
            ImageUrl = dto.ImageUrl,
            IsActive = dto.IsActive
        };
        _db.Medicines.Add(med);
        await _db.SaveChangesAsync();
        return Ok(med);
    }

    [HttpPut("medicines/{id:guid}")]
    public async Task<IActionResult> UpdateMedicine(Guid id, MedicineFormDto dto)
    {
        var med = await _db.Medicines.FindAsync(id);
        if (med is null) return NotFound();
        med.Name = dto.Name.Trim();
        med.Subtitle = dto.Subtitle.Trim();
        med.Category = dto.Category.Trim();
        med.Description = dto.Description;
        med.Price = dto.Price;
        med.StockQuantity = dto.StockQuantity;
        med.ImageUrl = dto.ImageUrl;
        med.IsActive = dto.IsActive;
        await _db.SaveChangesAsync();
        return Ok(med);
    }

    [HttpPatch("medicines/{id:guid}/toggle")]
    public async Task<IActionResult> ToggleMedicine(Guid id)
    {
        var med = await _db.Medicines.FindAsync(id);
        if (med is null) return NotFound();
        med.IsActive = !med.IsActive;
        await _db.SaveChangesAsync();
        return Ok(new { med.Id, med.IsActive });
    }

    [HttpGet("orders")]
    public async Task<IActionResult> Orders()
    {
        var list = await _db.PharmacyOrders
            .Include(o => o.User)
            .Include(o => o.Items).ThenInclude(i => i.Medicine)
            .OrderByDescending(o => o.CreatedAt)
            .Take(100)
            .Select(o => new
            {
                o.Id,
                o.OrderNumber,
                o.TotalAmount,
                o.Status,
                o.DeliveryAddress,
                o.PhoneNumber,
                o.CreatedAt,
                user = new { o.User.Id, o.User.FullName, o.User.PhoneNumber },
                items = o.Items.Select(i => new
                {
                    name = i.Medicine.Name,
                    i.Quantity,
                    i.UnitPrice
                })
            })
            .ToListAsync();
        return Ok(list);
    }

    [HttpPatch("orders/{id:guid}/status")]
    public async Task<IActionResult> UpdateOrderStatus(Guid id, [FromBody] OrderStatusDto dto)
    {
        var order = await _db.PharmacyOrders.FindAsync(id);
        if (order is null) return NotFound();
        var allowed = new[] { "Pending", "Confirmed", "Delivered", "Cancelled" };
        if (!allowed.Contains(dto.Status))
            return BadRequest(new { message = "Invalid order status." });
        order.Status = dto.Status;
        await _db.SaveChangesAsync();
        return Ok(new { order.Id, order.Status });
    }
}
