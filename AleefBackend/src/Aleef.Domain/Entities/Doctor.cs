namespace Aleef.Domain.Entities;
public class Doctor
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid ClinicId { get; set; }
   public Clinic Clinic { get; set; } = null!;
   public string FullName { get; set; } = string.Empty;
   public string Specialization { get; set; } = string.Empty;
   public string? Bio { get; set; }
   public string? ImageUrl { get; set; }
   public int ExperienceYears { get; set; }
   public decimal ConsultationFee { get; set; }
   public decimal AverageRating { get; set; }
   public bool IsAvailable { get; set; } = true;
   public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
}
