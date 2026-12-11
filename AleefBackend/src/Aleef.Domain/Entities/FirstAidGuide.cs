using Aleef.Domain.Enums;
namespace Aleef.Domain.Entities;
public class FirstAidGuide
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public string TitleAr { get; set; } = string.Empty;
   public string TitleEn { get; set; } = string.Empty;
   public string Species { get; set; } = "All";
   public string Keywords { get; set; } = string.Empty; // comma separated
   public UrgencyLevel Urgency { get; set; }
   public string StepsAr { get; set; } = string.Empty; // steps separated by |
   public string? WarningAr { get; set; }
   public string? IconName { get; set; }
   public bool RequiresVetVisit { get; set; } = true;
}
