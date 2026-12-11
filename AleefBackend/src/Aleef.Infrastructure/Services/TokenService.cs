using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Aleef.Domain.Entities;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
namespace Aleef.Infrastructure.Services;
public interface ITokenService
{
   string CreateToken(User user);
}
public class TokenService : ITokenService
{
   private readonly IConfiguration _config;
   public TokenService(IConfiguration config) => _config = config;
   public string CreateToken(User user)
   {
      var key = new SymmetricSecurityKey(
         Encoding.UTF8.GetBytes(_config["Jwt:Key"]!));
      var claims = new List<Claim>
      {
         new(ClaimTypes.NameIdentifier, user.Id.ToString()),
         new(ClaimTypes.Name, user.FullName),
         new(ClaimTypes.Email, user.Email),
         new(ClaimTypes.Role, user.Role.ToString())
      };
      var token = new JwtSecurityToken(
         issuer: _config["Jwt:Issuer"],
         audience: _config["Jwt:Audience"],
         claims: claims,
         expires: DateTime.UtcNow.AddDays(7),
         signingCredentials: new SigningCredentials(key,
SecurityAlgorithms.HmacSha256));
      return new JwtSecurityTokenHandler().WriteToken(token);
   }
}
