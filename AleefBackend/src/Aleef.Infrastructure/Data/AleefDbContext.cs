using Aleef.Domain.Entities;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Infrastructure.Data;
public class AleefDbContext : DbContext
{
// Wave 4
public DbSet<AiAssessment> AiAssessments => Set<AiAssessment>();
public DbSet<UserSubscription> UserSubscriptions => Set<UserSubscription>();
public DbSet<PaymentTransaction> PaymentTransactions => Set<PaymentTransaction>();
// Wave 5 Pharmacy
public DbSet<Medicine> Medicines => Set<Medicine>();
public DbSet<PharmacyOrder> PharmacyOrders => Set<PharmacyOrder>();
public DbSet<PharmacyOrderItem> PharmacyOrderItems => Set<PharmacyOrderItem>();
public AleefDbContext(DbContextOptions<AleefDbContext> options) : base(options) { }
public DbSet<User> Users => Set<User>();
public DbSet<PasswordResetCode> PasswordResetCodes => Set<PasswordResetCode>();
public DbSet<Pet> Pets => Set<Pet>();
public DbSet<Clinic> Clinics => Set<Clinic>();
public DbSet<Doctor> Doctors => Set<Doctor>();
public DbSet<ClinicService> ClinicServices => Set<ClinicService>();
public DbSet<Booking> Bookings => Set<Booking>();
public DbSet<AiConversation> AiConversations => Set<AiConversation>();
public DbSet<AiMessage> AiMessages => Set<AiMessage>();
public DbSet<FirstAidGuide> FirstAidGuides => Set<FirstAidGuide>();
public DbSet<MedicalRecord> MedicalRecords => Set<MedicalRecord>();
public DbSet<Vaccination> Vaccinations => Set<Vaccination>();
public DbSet<Review> Reviews => Set<Review>();
public DbSet<Notification> Notifications => Set<Notification>();
// Wave 2
 public DbSet<DeviceToken> DeviceTokens
=> Set<DeviceToken>();
public DbSet<PrescriptionItem> PrescriptionItems => Set<PrescriptionItem>();
public DbSet<PetDocument> PetDocuments => Set<PetDocument>();
public DbSet<VaccineSchedule> VaccineSchedules => Set<VaccineSchedule>();
protected override void OnModelCreating(ModelBuilder b)
{
b.Entity<User>().HasIndex(x => x.Email).IsUnique();
b.Entity<PasswordResetCode>().HasIndex(x => new { x.UserId, x.CreatedAtUtc });
b.Entity<PasswordResetCode>().Property(x => x.CodeHash).HasMaxLength(64).IsRequired();
b.Entity<PasswordResetCode>()
.HasOne<User>()
.WithMany()
.HasForeignKey(x => x.UserId)
.OnDelete(DeleteBehavior.Cascade);
b.Entity<User>().HasIndex(x => x.PhoneNumber).IsUnique();
b.Entity<Booking>().HasIndex(x => x.BookingNumber).IsUnique();
b.Entity<Booking>().HasIndex(x => new { x.ClinicId, x.ScheduledAt });
b.Entity<Booking>().HasIndex(x => new { x.UserId, x.ScheduledAt });
b.Entity<Booking>()
.HasOne(x => x.User).WithMany(x => x.Bookings)
.HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
b.Entity<Booking>()
.HasOne(x => x.Pet).WithMany(x => x.Bookings)
.HasForeignKey(x => x.PetId).OnDelete(DeleteBehavior.Restrict);
b.Entity<Booking>()
.HasOne(x => x.Clinic).WithMany(x => x.Bookings)
.HasForeignKey(x => x.ClinicId).OnDelete(DeleteBehavior.Restrict);
b.Entity<Booking>()
.HasOne(x => x.Service).WithMany()
.HasForeignKey(x => x.ServiceId).OnDelete(DeleteBehavior.Restrict);
b.Entity<Review>().HasIndex(x => x.BookingId).IsUnique();
b.Entity<Review>()
.HasOne(x => x.Clinic).WithMany(x => x.Reviews)
.HasForeignKey(x => x.ClinicId).OnDelete(DeleteBehavior.Restrict);
b.Entity<AiMessage>().HasIndex(x => new { x.ConversationId, x.SentAt });
b.Entity<Notification>().HasIndex(x => new { x.UserId, x.IsRead });
b.Entity<Vaccination>().HasIndex(x => x.NextDueAt);
b.Entity<PrescriptionItem>()
.HasOne(x => x.MedicalRecord).WithMany()
.HasForeignKey(x => x.MedicalRecordId).OnDelete(DeleteBehavior.Cascade);
b.Entity<PetDocument>()
.HasOne(x => x.Pet).WithMany()
.HasForeignKey(x => x.PetId).OnDelete(DeleteBehavior.Cascade);
b.Entity<Clinic>().Property(x => x.AverageRating).HasPrecision(3, 2);
b.Entity<Doctor>().Property(x => x.ConsultationFee).HasPrecision(10, 2);
b.Entity<Doctor>().Property(x => x.AverageRating).HasPrecision(3, 2);
b.Entity<ClinicService>().Property(x => x.Price).HasPrecision(10, 2);
b.Entity<Booking>().Property(x => x.TotalPrice).HasPrecision(10, 2);
b.Entity<Pet>().Property(x => x.WeightKg).HasPrecision(6, 2);
b.Entity<MedicalRecord>().Property(x => x.WeightKg).HasPrecision(6, 2);
b.Entity<MedicalRecord>().Property(x => x.TemperatureC).HasPrecision(4, 1);
b.Entity<DeviceToken>().HasIndex(x
=> new { x.UserId, x.Token }).IsUnique();
 b.Entity<AiAssessment>()
.HasIndex(x => new { x.UserId, x.CreatedAt })
.HasDatabaseName("IX_AiAssessments_UserId_CreatedAt");
b.Entity<UserSubscription>()
.HasIndex(x => new { x.UserId, x.Status, x.EndsAt })
.HasDatabaseName("IX_UserSubscriptions_User_Status_End");
b.Entity<PaymentTransaction>()
.HasIndex(x => x.CheckoutToken)
.IsUnique();
b.Entity<PaymentTransaction>().Property(x => x.Amount).HasPrecision(10, 2);
b.Entity<UserSubscription>().Property(x => x.Price).HasPrecision(10, 2);
b.Entity<Medicine>().Property(x => x.Price).HasPrecision(10, 2);
b.Entity<PharmacyOrder>().HasIndex(x => x.OrderNumber).IsUnique();
b.Entity<PharmacyOrder>().Property(x => x.TotalAmount).HasPrecision(10, 2);
b.Entity<PharmacyOrder>()
    .HasOne(x => x.User).WithMany()
    .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
b.Entity<PharmacyOrderItem>().Property(x => x.UnitPrice).HasPrecision(10, 2);
b.Entity<PharmacyOrderItem>()
    .HasOne(x => x.Order).WithMany(o => o.Items)
    .HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Cascade);
b.Entity<PharmacyOrderItem>()
    .HasOne(x => x.Medicine).WithMany()
    .HasForeignKey(x => x.MedicineId).OnDelete(DeleteBehavior.Restrict);
base.OnModelCreating(b);
}
}


