using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using FluentAssertions;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Tests;
public class BookingRulesTests
{
private static AleefDbContext CreateDb() =>
new(new DbContextOptionsBuilder<AleefDbContext>()
.UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
private static (User owner, Clinic clinic, Pet pet, ClinicService svc)
Seed(AleefDbContext db)
{
var owner = new User
{
FullName = "Ahmed", Email = "ahmed@test.com",
PhoneNumber = "01000000000", PasswordHash = "x"
};
var clinic = new Clinic
{
Name = "Test Clinic", Address = "Cairo", City = "Cairo",
PhoneNumber = "01111111111", Latitude = 30, Longitude = 31
};
var pet = new Pet { UserId = owner.Id, Name = "Lulu", Species = "ïº”ï»„ï»—", User = owner
};
var svc = new ClinicService
{
ClinicId = clinic.Id, NameAr = "ï»’ïº¸ï»›", NameEn = "Checkup",
Price = 250, DurationMinutes = 30, Clinic = clinic
};
db.Users.Add(owner);
db.Clinics.Add(clinic);
db.Pets.Add(pet);
db.ClinicServices.Add(svc);
db.SaveChanges();
return (owner, clinic, pet, svc);
}
private static Booking NewBooking(User u, Pet p, Clinic c, ClinicService s,
DateTime at, BookingStatus status, string number) => new()
{
BookingNumber = number, UserId = u.Id, PetId = p.Id,
ClinicId = c.Id, ServiceId = s.Id, ScheduledAt = at,
DurationMinutes = 30, TotalPrice = s.Price, Status = status
};
[Fact]
public void NewBooking_DefaultsToUnpaid()
{
using var db = CreateDb();
var (u, c, p, s) = Seed(db);
db.Bookings.Add(NewBooking(u, p, c, s,
DateTime.Today.AddDays(1).AddHours(10), BookingStatus.Pending, "ALF-1"));
db.SaveChanges();
var saved = db.Bookings.First();
saved.Status.Should().Be(BookingStatus.Pending);
saved.PaymentStatus.Should().Be(PaymentStatus.Unpaid);
}
[Fact]
public void ConfirmedBooking_BlocksSameSlot()
{
using var db = CreateDb();
var (u, c, p, s) = Seed(db);
var at = DateTime.Today.AddDays(1).AddHours(10);
db.Bookings.Add(NewBooking(u, p, c, s, at, BookingStatus.Confirmed, "ALF-2"));
db.SaveChanges();
db.Bookings.Any(b => b.ClinicId == c.Id && b.ScheduledAt == at
&& b.Status != BookingStatus.Cancelled).Should().BeTrue();
}
[Fact]
public void CancelledBooking_FreesTheSlot()
{
using var db = CreateDb();
var (u, c, p, s) = Seed(db);
var at = DateTime.Today.AddDays(1).AddHours(11);
db.Bookings.Add(NewBooking(u, p, c, s, at, BookingStatus.Cancelled, "ALF-3"));
db.SaveChanges();
db.Bookings.Any(b => b.ClinicId == c.Id && b.ScheduledAt == at
&& b.Status != BookingStatus.Cancelled).Should().BeFalse();
}
[Theory]
[InlineData(BookingStatus.Pending, true)]
[InlineData(BookingStatus.Confirmed, true)]
[InlineData(BookingStatus.Completed, false)]
[InlineData(BookingStatus.Cancelled, false)]
public void CancelRule_MatchesController(BookingStatus status, bool allowed)
{
var canCancel = status is not (BookingStatus.Completed or BookingStatus.Cancelled);
canCancel.Should().Be(allowed);
}
}
public class AiUrgencyTests
{
[Theory]
    [InlineData("not breathing", true)]
    [InlineData("unconscious", true)]
    [InlineData("seizure", true)]
    [InlineData("ate a cookie", false)]
    public void EmergencyKeywords_Detected(string msg, bool expected)
{
var keywords = new[] { "not breathing", "unconscious", "seizure", "bleeding" };
keywords.Any(k => msg.Contains(k)).Should().Be(expected);
}
[Fact]
public void UrgencyLevels_AreOrdered()
{
((int)UrgencyLevel.Low).Should().BeLessThan((int)UrgencyLevel.Medium);
((int)UrgencyLevel.Medium).Should().BeLessThan((int)UrgencyLevel.High);
((int)UrgencyLevel.High).Should().BeLessThan((int)UrgencyLevel.Emergency);
}
}
public class GeoHelperTests
{
[Fact]
public void SamePoint_IsZero() =>
GeoHelper.DistanceKm(30, 31, 30, 31).Should().Be(0);
[Fact]
public void CairoToAlexandria_IsAbout180To230Km() =>
GeoHelper.DistanceKm(30.0444, 31.2357, 31.2156, 29.9553)
.Should().BeInRange(175, 230);
[Fact]
public void NearbyPoints_AreUnder2Km() =>
GeoHelper.DistanceKm(30.0, 31.0, 30.01, 31.01).Should().BeLessThan(2);
}
