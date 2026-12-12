using System.Text;
using Aleef.Infrastructure.Data;
using Aleef.Infrastructure.Services;
using Aleef.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddDbContext<AleefDbContext>(o =>
o.UseSqlServer(builder.Configuration.GetConnectionString("Default")));
builder.Services.AddHttpClient();
builder.Services.AddScoped<IEmailSender, SmtpEmailSender>();
builder.Services.AddScoped<ITokenService, TokenService>();
// Real AI when a key is present, rules engine otherwise.
builder.Services.AddScoped<IAiAssistantService>(sp =>
{
var cfg = sp.GetRequiredService<IConfiguration>();
var key = cfg["Ai:ApiKey"];
var db = sp.GetRequiredService<AleefDbContext>();
if (string.IsNullOrWhiteSpace(key) || key.StartsWith("YOUR_"))
return new AiAssistantService(db);
return new OpenAiAssistantService(
sp.GetRequiredService<IHttpClientFactory>(),
cfg, db,
sp.GetRequiredService<ILogger<OpenAiAssistantService>>());
});
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
.AddJwtBearer(o =>
{
o.TokenValidationParameters = new TokenValidationParameters
{
ValidateIssuer = true,
ValidateAudience = true,
ValidateLifetime = true,
ValidateIssuerSigningKey = true,
ValidIssuer = builder.Configuration["Jwt:Issuer"],
ValidAudience = builder.Configuration["Jwt:Audience"],
IssuerSigningKey = new SymmetricSecurityKey(
Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!))
};
});
builder.Services.AddAuthorization(o =>
{
o.AddPolicy("AdminOnly", p => p.RequireRole("Admin"));
});
var allowedOrigins = builder.Configuration
    .GetSection("Cors:AllowedOrigins")
    .Get<string[]>() ?? [];
builder.Services.AddCors(o => o.AddPolicy("All", p =>
{
    if (builder.Environment.IsDevelopment())
        p.AllowAnyOrigin();
    else if (allowedOrigins.Length > 0)
        p.WithOrigins(allowedOrigins);
    p.AllowAnyHeader().AllowAnyMethod();
}));
builder.Services.AddControllers().AddJsonOptions(o =>
o.JsonSerializerOptions.ReferenceHandler =
System.Text.Json.Serialization.ReferenceHandler.IgnoreCycles);
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
c.SwaggerDoc("v1", new OpenApiInfo { Title = "Aleef API", Version = "v1" });
c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
{
In = ParameterLocation.Header,
Description = "Enter: Bearer {token}",
Name = "Authorization",
Type = SecuritySchemeType.ApiKey
});
c.AddSecurityRequirement(new OpenApiSecurityRequirement
{
{
new OpenApiSecurityScheme
{
Reference = new OpenApiReference
{ Type = ReferenceType.SecurityScheme, Id = "Bearer" }
},
Array.Empty<string>()
}
});
});
builder.Services.AddHttpClient<Aleef.Infrastructure.Services.PetTriageService>();var app = builder.Build();
// Serve uploaded files from wwwroot/uploads
var uploadsRoot = Path.Combine(app.Environment.ContentRootPath, "wwwroot");
Directory.CreateDirectory(Path.Combine(uploadsRoot, "uploads"));
Directory.CreateDirectory(Path.Combine(uploadsRoot, "admin"));
app.UseDefaultFiles(new DefaultFilesOptions
{
FileProvider = new PhysicalFileProvider(uploadsRoot),
RequestPath = ""
});
app.UseStaticFiles(new StaticFileOptions
{
FileProvider = new PhysicalFileProvider(uploadsRoot),
RequestPath = ""
});
app.UseSwagger();
app.UseSwaggerUI();
app.UseCors("All");
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapGet("/admin/{*path}", async ctx =>
{
    var adminIndex = Path.Combine(uploadsRoot, "admin", "index.html");
    if (File.Exists(adminIndex))
    {
        ctx.Response.ContentType = "text/html; charset=utf-8";
        await ctx.Response.SendFileAsync(adminIndex);
        return;
    }
    ctx.Response.StatusCode = 404;
});
using (var scope = app.Services.CreateScope())
{
var db = scope.ServiceProvider.GetRequiredService<AleefDbContext>();
await DbSeeder.SeedAsync(db);
await Wave2Seeder.SeedAsync(db);
await Wave5Seeder.SeedAsync(db);
}
app.Run();


