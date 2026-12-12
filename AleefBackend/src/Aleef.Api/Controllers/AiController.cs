using System.Security.Claims;
using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Aleef.Api.Controllers;

public record StartChatDto(Guid? PetId, string FirstMessage);
public record SendMessageDto(string Content);

[Authorize]
[ApiController]
[Route("api/ai")]
public class AiController : ControllerBase
{
    private readonly AleefDbContext _db;
    private readonly IAiAssistantService _ai;

    public AiController(AleefDbContext db, IAiAssistantService ai)
    {
        _db = db;
        _ai = ai;
    }

    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static string? FormatPetContext(Pet? pet)
    {
        if (pet is null) return null;
        var parts = new List<string>
        {
            $"Name: {pet.Name}",
            $"Species: {pet.Species}",
            $"Gender: {pet.Gender}"
        };
        if (!string.IsNullOrWhiteSpace(pet.Breed)) parts.Add($"Breed: {pet.Breed}");
        if (pet.WeightKg.HasValue) parts.Add($"Weight: {pet.WeightKg} kg");
        if (pet.BirthDate.HasValue)
        {
            var days = Math.Max(0, (DateTime.UtcNow.Date - pet.BirthDate.Value.Date).Days);
            var age = days < 30 ? $"{days} days"
                : days < 365 ? $"{days / 30} months"
                : $"{days / 365} years";
            parts.Add($"Age: {age}");
        }
        if (pet.IsNeutered) parts.Add("Neutered/Spayed: Yes");
        if (!string.IsNullOrWhiteSpace(pet.Allergies)) parts.Add($"Allergies: {pet.Allergies}");
        if (!string.IsNullOrWhiteSpace(pet.ChronicConditions)) parts.Add($"Chronic conditions: {pet.ChronicConditions}");
        return string.Join(", ", parts);
    }

    [HttpPost("conversations")]
    public async Task<IActionResult> Start(StartChatDto dto)
    {
        Pet? pet = null;
        if (dto.PetId is not null)
        {
            pet = await _db.Pets.FirstOrDefaultAsync(p => p.Id == dto.PetId && p.UserId == UserId && p.IsActive);
        }
        else
        {
            pet = await _db.Pets
                .Where(p => p.UserId == UserId && p.IsActive)
                .OrderByDescending(p => p.CreatedAt)
                .FirstOrDefaultAsync();
        }

        var conv = new AiConversation
        {
            UserId = UserId,
            PetId = pet?.Id,
            Title = dto.FirstMessage.Length > 40
                ? dto.FirstMessage[..40] + "..."
                : dto.FirstMessage
        };
        _db.AiConversations.Add(conv);
        conv.Messages.Add(new AiMessage
        {
            ConversationId = conv.Id,
            Sender = ChatSender.User,
            Content = dto.FirstMessage
        });

        var reply = await _ai.AnalyzeAsync(dto.FirstMessage, pet?.Species, FormatPetContext(pet));
        var body = reply.Message;
        if (reply.Steps.Count > 0)
            body += "\n\nSteps:\n" + string.Join("\n", reply.Steps.Select((s, i) => $"{i + 1}. {s}"));
        if (!string.IsNullOrWhiteSpace(reply.Warning))
            body += $"\n\nWarning: {reply.Warning}";

        conv.Messages.Add(new AiMessage
        {
            ConversationId = conv.Id,
            Sender = ChatSender.Ai,
            Content = body,
            DetectedUrgency = reply.Urgency
        });
        conv.Urgency = reply.Urgency;
        conv.SuggestedAction = reply.ShouldBook ? "BookAppointment" : "Monitor";
        conv.IsFlaggedForReview = reply.Urgency >= UrgencyLevel.High;
        conv.LastMessageAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        return Ok(new
        {
            conversationId = conv.Id,
            petId = pet?.Id,
            petName = pet?.Name,
            urgency = reply.Urgency.ToString(),
            shouldBook = reply.ShouldBook,
            reply = body,
            steps = reply.Steps
        });
    }

    [HttpPost("conversations/{id:guid}/messages")]
    public async Task<IActionResult> Send(Guid id, SendMessageDto dto)
    {
        var conv = await _db.AiConversations
            .Include(c => c.Pet)
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == UserId);
        if (conv is null) return NotFound();

        _db.AiMessages.Add(new AiMessage
        {
            ConversationId = conv.Id,
            Sender = ChatSender.User,
            Content = dto.Content
        });

        var reply = await _ai.AnalyzeAsync(dto.Content, conv.Pet?.Species, FormatPetContext(conv.Pet));
        var body = reply.Message;
        if (reply.Steps.Count > 0)
            body += "\n\nSteps:\n" + string.Join("\n", reply.Steps.Select((s, i) => $"{i + 1}. {s}"));
        if (!string.IsNullOrWhiteSpace(reply.Warning))
            body += $"\n\nWarning: {reply.Warning}";

        _db.AiMessages.Add(new AiMessage
        {
            ConversationId = conv.Id,
            Sender = ChatSender.Ai,
            Content = body,
            DetectedUrgency = reply.Urgency
        });
        if (reply.Urgency > conv.Urgency) conv.Urgency = reply.Urgency;
        if (reply.Urgency >= UrgencyLevel.High) conv.IsFlaggedForReview = true;
        conv.LastMessageAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        return Ok(new
        {
            urgency = reply.Urgency.ToString(),
            shouldBook = reply.ShouldBook,
            reply = body,
            steps = reply.Steps
        });
    }

    [HttpGet("conversations")]
    public async Task<IActionResult> MyConversations()
    {
        var list = await _db.AiConversations
            .Where(c => c.UserId == UserId)
            .OrderByDescending(c => c.LastMessageAt)
            .Select(c => new
            {
                c.Id,
                c.Title,
                c.LastMessageAt,
                urgency = c.Urgency.ToString(),
                messageCount = c.Messages.Count
            })
            .ToListAsync();
        return Ok(list);
    }

    [HttpGet("conversations/{id:guid}")]
    public async Task<IActionResult> Messages(Guid id)
    {
        var conv = await _db.AiConversations
            .Include(c => c.Messages.OrderBy(m => m.SentAt))
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == UserId);
        if (conv is null) return NotFound();
        return Ok(new
        {
            conv.Id,
            conv.Title,
            urgency = conv.Urgency.ToString(),
            messages = conv.Messages.Select(m => new
            {
                m.Id,
                sender = m.Sender.ToString(),
                m.Content,
                m.SentAt
            })
        });
    }

    [HttpGet("first-aid")]
    [AllowAnonymous]
    public async Task<IActionResult> FirstAidList()
    {
        var guides = await _db.FirstAidGuides
            .OrderByDescending(g => g.Urgency)
            .Select(g => new
            {
                g.Id,
                g.TitleAr,
                g.TitleEn,
                g.IconName,
                urgency = g.Urgency.ToString(),
                g.RequiresVetVisit,
                steps = g.StepsAr.Split('|', StringSplitOptions.RemoveEmptyEntries),
                g.WarningAr
            })
            .ToListAsync();
        return Ok(guides);
    }
}
