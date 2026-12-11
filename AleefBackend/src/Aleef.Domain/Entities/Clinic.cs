namespace Aleef.Domain.Entities;
public class Clinic
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public string Name { get; set; } = string.Empty;
   public string? Description { get; set; }
   public string Address { get; set; } = string.Empty;
   public string City { get; set; } = string.Empty;
   public string PhoneNumber { get; set; } = string.Empty;
   public string? Email { get; set; }
   public string? ImageUrl { get; set; }
   public double Latitude { get; set; }
   public double Longitude { get; set; }
   public TimeSpan OpenTime { get; set; } = new TimeSpan(9, 0, 0);
   public TimeSpan CloseTime { get; set; } = new TimeSpan(21, 0, 0);
   public int SlotDurationMinutes { get; set; } = 30;
   public bool IsEmergency24h { get; set; }
   public bool HasHomeVisit { get; set; }
   public bool IsActive { get; set; } = true;
   public decimal AverageRating { get; set; }
   public int TotalReviews { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
   public ICollection<Doctor> Doctors { get; set; } = new List<Doctor>();
   public ICollection<ClinicService> Services { get; set; } = new List<ClinicService>();
   public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
   public ICollection<Review> Reviews { get; set; } = new List<Review>();
}
