import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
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
              const Center(child: AleefLogo(size: 104, showWordmark: true)),
              const SizedBox(height: 36),
              const Text(
                "Welcome to Aleef",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Take care of your pets with confidence\nwe are here to help",
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.ink400,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 44),
              ElevatedButton(
                onPressed: () => _goLogin(context),
                child: const Text("Login"),
              ),
              const SizedBox(height: 18),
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
