namespace Aleef.Domain.Entities;
public class ClinicService
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public Guid ClinicId { get; set; }
   public Clinic Clinic { get; set; } = null!;
   public string NameAr { get; set; } = string.Empty;
   public string NameEn { get; set; } = string.Empty;
   public string? Description { get; set; }
   public decimal Price { get; set; }
   public int DurationMinutes { get; set; } = 30;
   public string? IconName { get; set; }
   public bool IsActive { get; set; } = true;
}
