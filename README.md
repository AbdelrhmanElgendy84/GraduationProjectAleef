<div align="center">

# 🐾 ALEEF
### AI-Powered Veterinary Clinic & Animal Health Assistant

<p>
  <img src="https://img.shields.io/badge/Project-Graduation%20Project-2563EB?style=for-the-badge" alt="Graduation Project">
  <img src="https://img.shields.io/badge/Domain-Veterinary%20AI-16A34A?style=for-the-badge" alt="Veterinary AI">
  <img src="https://img.shields.io/badge/Platform-Mobile%20Application-7C3AED?style=for-the-badge" alt="Mobile Application">
</p>

**Making animal healthcare more accessible, intelligent, and reliable.**

</div>

---

## 🌱 About ALEEF

Animal owners — from farmers to everyday pet owners — often face challenges when trying to understand what their animals are experiencing. Since animals cannot explain where they feel pain, early symptoms can be vague, difficult to recognize, or easy to overlook.

This can make it hard to decide whether an animal needs basic first aid, routine veterinary care, or urgent medical attention. The challenge becomes even greater in areas where veterinary clinics are difficult to reach or professional care is expensive.

**ALEEF** is an intelligent veterinary clinic system designed to help bridge this gap. Through an AI-powered mobile application, users can enter the symptoms they observe, receive a preliminary prediction of possible diseases, and explore suggested next steps.

## 🎯 Our Goal

To support animal owners in making more informed decisions about animal health by combining AI-assisted symptom analysis with practical veterinary services — all in one accessible platform.

## ✨ Key Features

| Feature | Description |
|:--|:--|
| 🧠 **AI-Powered Diagnosis** | Analyzes user-reported symptoms and predicts possible diseases. |
| 💊 **Medicine & Treatment Suggestions** | Provides relevant medicine information and suggested treatment or first-aid steps. |
| 🏥 **Veterinary Clinic Booking** | Helps users find veterinary support and book a clinic visit when professional care is needed. |
| 🛒 **Veterinary Medication Access** | Connects users with veterinary medications and related products. |
| 📱 **Easy-to-Use Mobile App** | Offers a convenient way for farmers and pet owners to access the platform. |

## 🔄 How ALEEF Works

1. **Enter symptoms** — The owner describes the observable symptoms of the animal.
2. **Analyze with AI** — ALEEF processes the submitted information.
3. **Review possible conditions** — The system presents the most likely disease predictions.
4. **Explore suggested next steps** — Users can review relevant medicine information and suggested first-aid or treatment guidance.
5. **Get veterinary support** — When needed, users can access veterinary medication services or book a clinic appointment.

## 👥 Who Can Use ALEEF?

- **Pet owners** who want help understanding changes in their animals' health.
- **Farmers** who need accessible support when monitoring the health of their animals.
- **Veterinary clinics** that can provide professional care through the booking service.

## 💚 Why ALEEF?

- Makes preliminary animal-health guidance easier to access.
- Helps owners recognize when professional veterinary attention may be needed.
- Brings symptom analysis and veterinary support services together.
- Aims to make animal healthcare more efficient and accessible.

## ⚠️ Important Note

ALEEF is intended to provide **AI-assisted preliminary guidance**, not to replace a qualified veterinarian. AI predictions and suggested treatments should not be treated as a confirmed diagnosis or prescription. In emergencies, or whenever an animal's condition is severe or worsening, users should contact a licensed veterinarian immediately.

---

<div align="center">

### 🐾 ALEEF — Better Care Starts with Understanding.

*An intelligent step toward a healthier future for animals.*

</div>
=======
# GraduationProjectAleef

## Local backend setup

Copy `AleefBackend/src/Aleef.Api/appsettings.Development.example.json` to `appsettings.Development.json` in the same folder, then set your local database connection and a development-only JWT signing key there. The actual `appsettings.Development.json` is ignored by Git. Never use the example key in a deployed environment.

## Password recovery email and deployment

The login screen includes **Forgot password**. The API generates a six-digit code, stores only an HMAC hash, expires it after 10 minutes, and accepts up to five attempts. SMTP is intentionally unconfigured until a sender domain and email provider are selected.

Set these environment variables in the API host's secret settings (do not commit SMTP credentials):

```text
Email__Smtp__Host=smtp-relay.brevo.com
Email__Smtp__Port=587
Email__Smtp__Username=YOUR_PROVIDER_SMTP_LOGIN
Email__Smtp__Password=YOUR_PROVIDER_SMTP_KEY
Email__Smtp__FromAddress=no-reply@YOUR_DOMAIN
Email__Smtp__FromName=Aleef
Email__Smtp__EnableSsl=true
Jwt__Key=REPLACE_WITH_A_RANDOM_SECRET_OF_AT_LEAST_32_CHARACTERS
```

Verify the sender domain with the email provider and add the SPF/DKIM DNS records they give you before expecting delivery. Brevo's SMTP relay uses a separate SMTP key as the password; use the credentials shown in its SMTP settings.

Apply the password-reset migration to the deployed database:

```powershell
cd .\AleefBackend
dotnet ef database update --project .\src\Aleef.Infrastructure\Aleef.Infrastructure.csproj --startup-project .\src\Aleef.Api\Aleef.Api.csproj
```

For a deployed Flutter web build, set the public API URL at build time:

```powershell
cd .\aleef_app
flutter build web --release --dart-define=API_BASE_URL=https://YOUR_API_DOMAIN/api
```

For an Android release APK, use the same API URL:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR_API_DOMAIN/api
```

On the API host, set `Cors__AllowedOrigins__0=https://YOUR_WEB_DOMAIN` (and optionally `Cors__AllowedOrigins__1=https://www.YOUR_WEB_DOMAIN`). Keep the SMTP password, database connection string, and JWT key in the host's secret environment settings, not in this repository.
>>>>>>> e58c0b7 (Add Aleef backend and Flutter application)

