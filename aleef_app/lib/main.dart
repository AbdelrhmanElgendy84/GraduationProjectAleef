import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";
import "core/network/providers.dart";
import "core/services/push_service.dart";
import "core/theme/app_theme.dart";
import "features/admin/admin_shell.dart";
import "features/ai_assessment/ai_assessment_screen.dart";
import "features/auth/login_screen.dart";
import "features/clinics/clinics_screen.dart";
import "features/home/shell.dart";
import "features/onboarding/onboarding_screen.dart";
import "features/pets/pets_screen.dart";
import "features/subscriptions/subscriptions_screen.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AleefApp()));
}

class AleefApp extends ConsumerStatefulWidget {
  const AleefApp({super.key});
  @override
  ConsumerState<AleefApp> createState() => _AleefAppState();
}

class _AleefAppState extends ConsumerState<AleefApp> {
  bool _booting = true;
  bool _onboardingDone = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final prefs = await SharedPreferences.getInstance();
      _onboardingDone = prefs.getBool("onboarding_done") ?? false;
      await ref.read(authProvider.notifier).restore();
      if (ref.read(authProvider).isLoggedIn) {
        await ref.read(pushServiceProvider).registerDevice();
      }
      if (mounted) setState(() => _booting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (previous?.isLoggedIn != true && next.isLoggedIn) {
        ref.read(pushServiceProvider).registerDevice();
        ref.invalidate(petsProvider);
      }
    });
    final auth = ref.watch(authProvider);
    Widget home;
    if (_booting) {
      home = const _Splash();
    } else if (!_onboardingDone) {
      home = OnboardingScreen(
        onDone: () => setState(() => _onboardingDone = true),
      );
    } else if (!auth.isLoggedIn) {
      home = const LoginScreen();
    } else if (auth.user!.isAdmin) {
      home = const AdminShell();
    } else {
      final pets = ref.watch(petsProvider);
      home = pets.when(
        loading: () => const _Splash(),
        error: (e, _) => _PetsLoadError(
          error: "$e",
          onRetry: () => ref.invalidate(petsProvider),
          onLogout: () {
            ref.read(authProvider.notifier).logout();
            ref.invalidate(petsProvider);
          },
        ),
        data: (list) => list.isEmpty
            ? const AddPetScreen(isFirstPetFlow: true)
            : const AppShell(),
      );
    }

    return MaterialApp(
      title: "Aleef",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale("en"),
      routes: {
        "/login": (_) => const LoginScreen(),
        "/clinics": (_) => const ClinicsScreen(),
        "/subscriptions": (_) => const SubscriptionsScreen(),
        "/ai-assessment": (_) => const AiAssessmentScreen(),
      },
      builder: (context, child) => Directionality(
        textDirection: TextDirection.ltr,
        child: child!,
      ),
      home: home,
    );
  }
}

class _PetsLoadError extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final VoidCallback onLogout;
  const _PetsLoadError({
    required this.error,
    required this.onRetry,
    required this.onLogout,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 56, color: AppColors.ink400),
                const SizedBox(height: 14),
                Text(error, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: onRetry, child: const Text("Retry")),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onLogout,
                  child: const Text("Sign Out"),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Splash extends StatefulWidget {
  const _Splash();
  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0.65, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pets, size: 76, color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    "Aleef",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "All-in-one care for your pet",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
