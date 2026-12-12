using Aleef.Domain.Enums;
namespace Aleef.Domain.Entities;
public class AiConversation
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid UserId { get; set; }
   public User User { get; set; } = null!;
   public Guid? PetId { get; set; }
   public Pet? Pet { get; set; }
   public string Title { get; set; } = "New Conversation";
   public UrgencyLevel Urgency { get; set; } = UrgencyLevel.Low;
   public string? AiSummary { get; set; }
   public string? SuggestedAction { get; set; }
   public bool IsEscalatedToBooking { get; set; }
   public bool IsFlaggedForReview { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
   public DateTime LastMessageAt { get; set; } = DateTime.UtcNow;
   public ICollection<AiMessage> Messages { get; set; } = new List<AiMessage>();
}
public class AiMessage
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid ConversationId { get; set; }
   public AiConversation Conversation { get; set; } = null!;
   public ChatSender Sender { get; set; }
   public string Content { get; set; } = string.Empty;
   public string? AttachmentUrl { get; set; }
   public UrgencyLevel? DetectedUrgency { get; set; }
   public DateTime SentAt { get; set; } = DateTime.UtcNow;
}
