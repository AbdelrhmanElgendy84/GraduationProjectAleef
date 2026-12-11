import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";
import "../../core/theme/app_theme.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;
  static const _pages = [
    _OPage(Icons.pets, AppColors.primary, "أضف حيواناتك",
        "سجّل بيانات حيوانك وتابع صحته في مكان واحد"),
    _OPage(Icons.smart_toy_rounded, AppColors.info, "مساعد AI للإسعافات",
        "صف الأعراض واحصل على خطوات إسعافات أولية فورًا"),
    _OPage(Icons.local_hospital_rounded, AppColors.accent, "أقرب عيادة بيطرية",
        "اكتشف العيادات القريبة منك واحجز موعد في دقيقة"),
    _OPage(Icons.vaccines_rounded, AppColors.success, "تذكير التطعيمات",
        "متنساش أي جرعة، هنفكّرك بموعد كل تطعيم"),
  ];
  Future<void> _done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_done", true);
    if (mounted) Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: TextButton(
                onPressed: _done,
                child: const Text("تخطي",
                    style: TextStyle(color: AppColors.ink400)),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                children: _pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color:
                              _page == i ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_page < _pages.length - 1) {
                      _ctrl.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    } else {
                      _done();
                    }
                  },
                  child: Text(
                      _page == _pages.length - 1 ? "التالي" : "ابدأ دلوقتي"),
                ),
              ]),
            ),
          ]),
        ),
      );
}

class _OPage extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, sub;
  const _OPage(this.icon, this.color, this.title, this.sub);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, size: 70, color: color),
            ),
            const SizedBox(height: 40),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Text(sub,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, color: AppColors.ink600, height: 1.6)),
          ],
        ),
      );
}
