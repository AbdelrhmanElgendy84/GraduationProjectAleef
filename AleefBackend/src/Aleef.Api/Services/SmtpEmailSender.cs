using System.Net;
using System.Net.Mail;
using System.Text;

namespace Aleef.Api.Services;

public interface IEmailSender
{
    bool IsConfigured { get; }
    Task SendPasswordResetCodeAsync(string recipient, string code, CancellationToken cancellationToken);
}

public sealed class SmtpEmailSender(IConfiguration configuration) : IEmailSender
{
    private string? Value(string key) => configuration[$"Email:Smtp:{key}"];

    public bool IsConfigured =>
        !string.IsNullOrWhiteSpace(Value("Host")) &&
        !string.IsNullOrWhiteSpace(Value("Username")) &&
        !string.IsNullOrWhiteSpace(Value("Password")) &&
        !string.IsNullOrWhiteSpace(Value("FromAddress"));

    public async Task SendPasswordResetCodeAsync(
        string recipient,
        string code,
        CancellationToken cancellationToken)
    {
        if (!IsConfigured)
            throw new InvalidOperationException("SMTP email is not configured.");

        using var message = new MailMessage
        {
            From = new MailAddress(Value("FromAddress")!, Value("FromName") ?? "Aleef"),
            Subject = "Password Reset Code - Aleef",
            SubjectEncoding = Encoding.UTF8,
            BodyEncoding = Encoding.UTF8,
            IsBodyHtml = true,
            Body = $"""
                <!doctype html>
                <html lang="en" dir="ltr">
                  <body style="font-family:Arial,sans-serif;color:#263238">
                    <h2>Aleef Password Reset</h2>
                    <p>Enter the following verification code in the app. It expires in 10 minutes.</p>
                    <p style="font-size:30px;font-weight:bold;letter-spacing:8px">{WebUtility.HtmlEncode(code)}</p>
                    <p>If you did not request a password reset, you can safely ignore this email.</p>
                  </body>
                </html>
                """
        };
        message.To.Add(new MailAddress(recipient));

        var port = int.TryParse(Value("Port"), out var configuredPort) ? configuredPort : 587;
        using var client = new SmtpClient(Value("Host")!, port)
        {
            EnableSsl = !bool.TryParse(Value("EnableSsl"), out var enableSsl) || enableSsl,
            UseDefaultCredentials = false,
            Credentials = new NetworkCredential(Value("Username"), Value("Password")),
            DeliveryMethod = SmtpDeliveryMethod.Network,
            Timeout = 15000
        };

        await client.SendMailAsync(message, cancellationToken);
    }
}
