import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";
import "../../core/theme/app_theme.dart";
import "../auth/register_screen.dart";

class OnboardingScreen extends StatelessWidget {
  final VoidCallback? onDone;
  const OnboardingScreen({super.key, this.onDone});

  Future<void> _goLogin(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_done", true);
    if (!context.mounted) return;
    if (onDone != null) {
      onDone!();
    } else {
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  Future<void> _goSignUp(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_done", true);
    if (!context.mounted) return;
    onDone?.call();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Center(
                child: Image.asset(
                  "assets/images/aleef_logo.png",
                  width: 170,
                  height: 205,
                  fit: BoxFit.contain,
                  semanticLabel: "Aleef logo",
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Welcome to Aleef",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Take care of your pets with confidence\nwe are here to help",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.ink400,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: () => _goLogin(context),
                child: const Text("Login"),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => _goSignUp(context),
                child: const Text("Sign Up"),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}
