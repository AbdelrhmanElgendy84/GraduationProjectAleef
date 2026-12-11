namespace Aleef.Domain.Entities;
public class MedicalRecord
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid BookingId { get; set; }
   public Booking Booking { get; set; } = null!;
   public Guid PetId { get; set; }
   public Pet Pet { get; set; } = null!;
   public string Diagnosis { get; set; } = string.Empty;
   public string? Symptoms { get; set; }
   public string? Treatment { get; set; }
   public string? Prescription { get; set; }
   public decimal? WeightKg { get; set; }
   public decimal? TemperatureC { get; set; }
   public string? DoctorNotes { get; set; }
   public DateTime? FollowUpDate { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
public class Vaccination
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid PetId { get; set; }
   public Pet Pet { get; set; } = null!;
   public string VaccineName { get; set; } = string.Empty;
   public DateTime AdministeredAt { get; set; }
   public DateTime? NextDueAt { get; set; }
   public string? BatchNumber { get; set; }
   public string? ClinicName { get; set; }
   public string? Notes { get; set; }
}
public class Review
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid BookingId { get; set; }
   public Booking Booking { get; set; } = null!;
   public Guid UserId { get; set; }
   public User User { get; set; } = null!;
   public Guid ClinicId { get; set; }
   public Clinic Clinic { get; set; } = null!;
   public int Rating { get; set; }
   public string? Comment { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
public class Notification
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid UserId { get; set; }
   public User User { get; set; } = null!;
   public string Title { get; set; } = string.Empty;
   public string Body { get; set; } = string.Empty;
   public string Type { get; set; } = "System";
   public Guid? RelatedId { get; set; }
   public bool IsRead { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
