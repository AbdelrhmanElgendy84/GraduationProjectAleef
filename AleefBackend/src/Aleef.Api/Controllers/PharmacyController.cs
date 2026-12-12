using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Api.Controllers;

public record OrderItemInputDto(Guid MedicineId, int Quantity);
public record CreatePharmacyOrderDto(
    List<OrderItemInputDto> Items,
    string? DeliveryAddress,
    string? PhoneNumber,
    string? Notes);

[ApiController]
[Route("api/pharmacy")]
public class PharmacyController : ControllerBase
{
    private readonly AleefDbContext _db;
    public PharmacyController(AleefDbContext db) => _db = db;

    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [AllowAnonymous]
    [HttpGet("medicines")]
    public async Task<IActionResult> Medicines([FromQuery] string? category, [FromQuery] string? search)
    {
        var q = _db.Medicines.Where(m => m.IsActive);
        if (!string.IsNullOrWhiteSpace(category) && !category.Equals("All", StringComparison.OrdinalIgnoreCase))
            q = q.Where(m => m.Category == category);
        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim();
            q = q.Where(m => m.Name.Contains(term) || m.Subtitle.Contains(term) || m.Category.Contains(term));
        }

        var items = await q
            .OrderBy(m => m.Name)
            .Select(m => new
            {
                m.Id,
                m.Name,
                m.Subtitle,
                m.Category,
                m.Description,
                m.Price,
                m.StockQuantity,
                inStock = m.StockQuantity > 0,
                m.ImageUrl
            })
            .ToListAsync();

        return Ok(items);
    }

    [Authorize]
    [HttpPost("orders")]
    public async Task<IActionResult> CreateOrder(CreatePharmacyOrderDto dto)
    {
        if (dto.Items is null || dto.Items.Count == 0)
            return BadRequest(new { message = "Your cart is empty." });

        var ids = dto.Items.Select(x => x.MedicineId).Distinct().ToList();
        var meds = await _db.Medicines
            .Where(m => ids.Contains(m.Id) && m.IsActive)
            .ToDictionaryAsync(m => m.Id);

        decimal total = 0;
        var orderItems = new List<PharmacyOrderItem>();

        foreach (var item in dto.Items)
        {
            if (item.Quantity <= 0)
                return BadRequest(new { message = "Quantity must be at least 1." });
            if (!meds.TryGetValue(item.MedicineId, out var med))
                return BadRequest(new { message = "One or more medicines were not found." });
            if (med.StockQuantity < item.Quantity)
                return BadRequest(new { message = $"Insufficient stock for {med.Name}." });

            med.StockQuantity -= item.Quantity;
            total += med.Price * item.Quantity;
            orderItems.Add(new PharmacyOrderItem
            {
                MedicineId = med.Id,
                Quantity = item.Quantity,
                UnitPrice = med.Price
            });
        }

        var count = await _db.PharmacyOrders.CountAsync();
        var order = new PharmacyOrder
        {
            OrderNumber = $"PHM-{DateTime.UtcNow:yyyyMM}-{count + 1:D5}",
            UserId = UserId,
            TotalAmount = total,
            Status = "Pending",
            DeliveryAddress = dto.DeliveryAddress,
            PhoneNumber = dto.PhoneNumber,
            Notes = dto.Notes,
            Items = orderItems
        };

        _db.PharmacyOrders.Add(order);
        _db.Notifications.Add(new Notification
        {
            UserId = UserId,
            Title = "Pharmacy Order Placed",
            Body = $"Order {order.OrderNumber} ({total:0} EGP) has been received and is being prepared.",
            Type = "Payment",
            RelatedId = order.Id
        });

        await _db.SaveChangesAsync();

        return Ok(new
        {
            order.Id,
            order.OrderNumber,
            order.TotalAmount,
            order.Status,
            order.CreatedAt
        });
    }

    [Authorize]
    [HttpGet("orders/mine")]
    public async Task<IActionResult> MyOrders()
    {
        var orders = await _db.PharmacyOrders
            .Where(o => o.UserId == UserId)
            .Include(o => o.Items).ThenInclude(i => i.Medicine)
            .OrderByDescending(o => o.CreatedAt)
            .Take(30)
            .Select(o => new
            {
                o.Id,
                o.OrderNumber,
                o.TotalAmount,
                o.Status,
                o.DeliveryAddress,
                o.CreatedAt,
                items = o.Items.Select(i => new
                {
                    i.MedicineId,
                    name = i.Medicine.Name,
                    i.Quantity,
                    i.UnitPrice
                })
            })
            .ToListAsync();

        return Ok(orders);
    }
}
