using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Aleef.Api.Services;
using Aleef.Domain.Entities;
using Aleef.Domain.Enums;
using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
namespace Aleef.Api.Controllers;
public record RegisterDto(string FullName, string Email, string PhoneNumber,
   string Password, string? City, double? Latitude, double? Longitude);
public record LoginDto(string EmailOrPhone, string Password);
public record ForgotPasswordDto(string Email);
public record ResetPasswordDto(string Email, string Code, string NewPassword);
[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
   private readonly AleefDbContext _db;
   private readonly ITokenService _tokens;
   private readonly IEmailSender _emailSender;
   private readonly IConfiguration _configuration;
   public AuthController(
      AleefDbContext db,
      ITokenService tokens,
      IEmailSender emailSender,
      IConfiguration configuration)
   {
      _db = db;
      _tokens = tokens;
      _emailSender = emailSender;
      _configuration = configuration;
   }
   [HttpPost("forgot-password")]
   public async Task<IActionResult> ForgotPassword(ForgotPasswordDto dto, CancellationToken cancellationToken)
   {
      if (!_emailSender.IsConfigured)
         return StatusCode(503, new { message = "Email sending is not configured on the server yet." });

      var email = dto.Email.Trim();
      var user = await _db.Users.FirstOrDefaultAsync(u => u.Email == email, cancellationToken);
      const string genericMessage = "If this email is registered, a reset code will be sent shortly.";
      if (user is null) return Ok(new { message = genericMessage });

      var now = DateTime.UtcNow;
      var recentRequest = await _db.PasswordResetCodes.AnyAsync(
         c => c.UserId == user.Id && c.CreatedAtUtc > now.AddSeconds(-60), cancellationToken);
      if (recentRequest) return Ok(new { message = genericMessage });

      var previousCodes = await _db.PasswordResetCodes
         .Where(c => c.UserId == user.Id && c.UsedAtUtc == null)
         .ToListAsync(cancellationToken);
      foreach (var previous in previousCodes) previous.UsedAtUtc = now;

      var code = RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");
      var reset = new PasswordResetCode
      {
         UserId = user.Id,
         CodeHash = HashResetCode(user.Id, code),
         CreatedAtUtc = now,
         ExpiresAtUtc = now.AddMinutes(10)
      };
      _db.PasswordResetCodes.Add(reset);
      await _db.SaveChangesAsync(cancellationToken);

      try
      {
         await _emailSender.SendPasswordResetCodeAsync(email, code, cancellationToken);
      }
      catch
      {
         reset.UsedAtUtc = DateTime.UtcNow;
         await _db.SaveChangesAsync(cancellationToken);
         return StatusCode(503, new { message = "Could not send the email right now. Please try again later." });
      }

      return Ok(new { message = genericMessage });
   }

   [HttpPost("reset-password")]
   public async Task<IActionResult> ResetPassword(ResetPasswordDto dto, CancellationToken cancellationToken)
   {
      if (dto.NewPassword.Length < 8)
         return BadRequest(new { message = "The new password must contain at least 8 characters." });

      var user = await _db.Users.FirstOrDefaultAsync(
         u => u.Email == dto.Email.Trim(), cancellationToken);
      var now = DateTime.UtcNow;
      var reset = user is null ? null : await _db.PasswordResetCodes
         .Where(c => c.UserId == user.Id && c.UsedAtUtc == null &&
                     c.ExpiresAtUtc > now && c.FailedAttempts < 5)
         .OrderByDescending(c => c.CreatedAtUtc)
         .FirstOrDefaultAsync(cancellationToken);
      if (user is null || reset is null)
         return BadRequest(new { message = "The reset code is invalid or expired." });

      var expected = Convert.FromHexString(HashResetCode(user.Id, dto.Code.Trim()));
      var actual = Convert.FromHexString(reset.CodeHash);
      if (expected.Length != actual.Length ||
          !CryptographicOperations.FixedTimeEquals(expected, actual))
      {
         reset.FailedAttempts++;
         if (reset.FailedAttempts >= 5) reset.UsedAtUtc = now;
         await _db.SaveChangesAsync(cancellationToken);
         return BadRequest(new { message = "The reset code is invalid or expired." });
      }

      user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.NewPassword);
      reset.UsedAtUtc = now;
      var otherCodes = await _db.PasswordResetCodes
         .Where(c => c.UserId == user.Id && c.Id != reset.Id && c.UsedAtUtc == null)
         .ToListAsync(cancellationToken);
      foreach (var other in otherCodes) other.UsedAtUtc = now;
      await _db.SaveChangesAsync(cancellationToken);
      return Ok(new { message = "Password updated. You can sign in with the new password." });
   }

   private string HashResetCode(Guid userId, string code)
   {
      var key = _configuration["Jwt:Key"];
      if (string.IsNullOrWhiteSpace(key))
         throw new InvalidOperationException("A JWT signing key is required to hash reset codes.");
      var value = Encoding.UTF8.GetBytes($"{userId:N}:{code}");
      return Convert.ToHexString(HMACSHA256.HashData(Encoding.UTF8.GetBytes(key), value));
   }
   [HttpPost("register")]
   public async Task<IActionResult> Register(RegisterDto dto)
   {
      if (await _db.Users.AnyAsync(u => u.Email == dto.Email))
         return BadRequest(new { message = "Email is already registered." });
      if (await _db.Users.AnyAsync(u => u.PhoneNumber == dto.PhoneNumber))
         return BadRequest(new { message = "Phone number is already registered." });
      var user = new User
      {
         FullName = dto.FullName,
         Email = dto.Email,
         PhoneNumber = dto.PhoneNumber,
         PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
         City = dto.City,
         Latitude = dto.Latitude,
         Longitude = dto.Longitude,
         Role = UserRole.User
      };
      _db.Users.Add(user);
      await _db.SaveChangesAsync();
      return Ok(new
      {
         token = _tokens.CreateToken(user),
         user = new { user.Id, user.FullName, user.Email, role = user.Role.ToString()
}
      });
   }
   [HttpPost("login")]
   public async Task<IActionResult> Login(LoginDto dto)
   {
      var user = await _db.Users.FirstOrDefaultAsync(u =>
         u.Email == dto.EmailOrPhone || u.PhoneNumber == dto.EmailOrPhone);
      if (user is null || !BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
         return Unauthorized(new { message = "Invalid login credentials." });
      if (user.IsBlocked)
         return Unauthorized(new { message = "Account is blocked. Please contact support." });
      return Ok(new
      {
         token = _tokens.CreateToken(user),
         user = new { user.Id, user.FullName, user.Email, user.AvatarUrl, role =
user.Role.ToString() }
      });
   }
   [Authorize]
   [HttpGet("me")]
   public async Task<IActionResult> Me()
   {
      var id = Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
      var user = await _db.Users.FindAsync(id);
      if (user is null) return NotFound();
      return Ok(new
      {
         user.Id, user.FullName, user.Email, user.PhoneNumber,
         user.City, user.Address, user.AvatarUrl,
         user.Latitude, user.Longitude,
         role = user.Role.ToString()
      });
   }
   [Authorize]
   [HttpPut("me/location")]
   public async Task<IActionResult> UpdateLocation([FromBody] LocationDto dto)
   {
      var id = Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
      var user = await _db.Users.FindAsync(id);
      if (user is null) return NotFound();
      user.Latitude = dto.Latitude;
      user.Longitude = dto.Longitude;
      await _db.SaveChangesAsync();
      return Ok(new { message = "Location updated." });
   }
}
public record LocationDto(double Latitude, double Longitude);
