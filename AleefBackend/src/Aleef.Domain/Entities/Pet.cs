namespace Aleef.Domain.Entities;
public class Pet
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid UserId { get; set; }
   public User User { get; set; } = null!;
   public string Name { get; set; } = string.Empty;
   public string Species { get; set; } = string.Empty; // Cat, Dog, Bird, Other
   public string? Breed { get; set; }
   public string Gender { get; set; } = "Male";
   public DateTime? BirthDate { get; set; }
   public decimal? WeightKg { get; set; }
   public string? Color { get; set; }
   public string? MicrochipNumber { get; set; }
   public bool IsNeutered { get; set; }
   public string? Allergies { get; set; }
   public string? ChronicConditions { get; set; }
   public string? Notes { get; set; }
   public string? ImageUrl { get; set; }
   public bool IsActive { get; set; } = true;
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
   public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
   public ICollection<MedicalRecord> MedicalRecords { get; set; } = new
List<MedicalRecord>();
   public ICollection<Vaccination> Vaccinations { get; set; } = new List<Vaccination>();
}
