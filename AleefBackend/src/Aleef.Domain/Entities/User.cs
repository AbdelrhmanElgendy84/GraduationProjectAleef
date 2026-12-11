using Aleef.Domain.Enums;
namespace Aleef.Domain.Entities;
public class User
{
   public Guid Id { get; set; } = Guid.NewGuid();
   public string FullName { get; set; } = string.Empty;
   public string Email { get; set; } = string.Empty;
   public string PhoneNumber { get; set; } = string.Empty;
   public string PasswordHash { get; set; } = string.Empty;
   public string? Address { get; set; }
   public string? City { get; set; }
   public double? Latitude { get; set; }
   public double? Longitude { get; set; }
   public string? AvatarUrl { get; set; }
   public UserRole Role { get; set; } = UserRole.User;
   public bool IsActive { get; set; } = true;
   public bool IsBlocked { get; set; }
   public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
   public ICollection<Pet> Pets { get; set; } = new List<Pet>();
   public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
   public ICollection<AiConversation> AiConversations { get; set; } = new
List<AiConversation>();
   public ICollection<Review> Reviews { get; set; } = new List<Review>();
}
