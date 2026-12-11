namespace Aleef.Domain.Entities;
public class AiAssessment
{
public Guid Id { get; set; } = Guid.NewGuid();
public Guid UserId { get; set; }
public Guid? PetId { get; set; }
public int CurrentStep { get; set; }
public string AnswersJson { get; set; } = "{}";
public string? Summary { get; set; }
public string Urgency { get; set; } = "Low";
public string? Recommendation { get; set; }
public bool IsCompleted { get; set; }
public bool IsEmergency { get; set; }
public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
public DateTime? CompletedAt { get; set; }
}
public class UserSubscription
{
public Guid Id { get; set; } = Guid.NewGuid();
public Guid UserId { get; set; }
public string PlanCode { get; set; } = "weekly";
public string Status { get; set; } = "Active";
public decimal Price { get; set; }
public string Currency { get; set; } = "EGP";
public DateTime StartsAt { get; set; } = DateTime.UtcNow;
public DateTime EndsAt { get; set; }
public Guid? PaymentTransactionId { get; set; }
public bool AutoRenew { get; set; }
public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
public class PaymentTransaction
{
public Guid Id { get; set; } = Guid.NewGuid();
public Guid UserId { get; set; }
public string Provider { get; set; } = "Mock";
public string PlanCode { get; set; } = "weekly";
public decimal Amount { get; set; }
public string Currency { get; set; } = "EGP";
public string Status { get; set; } = "Pending";
public string CheckoutToken { get; set; } = string.Empty;
public string? ProviderReference { get; set; }
public string? FailureReason { get; set; }
public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
public DateTime? PaidAt { get; set; }
}
