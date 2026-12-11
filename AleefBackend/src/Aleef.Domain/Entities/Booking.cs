using Aleef.Domain.Enums;
namespace Aleef.Domain.Entities;
public class Booking
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public string BookingNumber { get; set; } = string.Empty;
   public Guid UserId { get; set; }
   public User User { get; set; } = null!;
   public Guid PetId { get; set; }
   public Pet Pet { get; set; } = null!;
   public Guid ClinicId { get; set; }
   public Clinic Clinic { get; set; } = null!;
   public Guid? DoctorId { get; set; }
   public Doctor? Doctor { get; set; }
   public Guid ServiceId { get; set; }
   public ClinicService Service { get; set; } = null!;
   public DateTime ScheduledAt { get; set; }
   public int DurationMinutes { get; set; } = 30;
   public BookingStatus Status { get; set; } = BookingStatus.Pending;
   public PaymentStatus PaymentStatus { get; set; } = PaymentStatus.Unpaid;
   public decimal TotalPrice { get; set; }
   public string? Notes { get; set; }
   public string? CancelReason { get; set; }
   public Guid? FromAiConversationId { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
   public MedicalRecord? MedicalRecord { get; set; }
   public Review? Review { get; set; }
}
