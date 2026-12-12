import "package:flutter/material.dart";
import "home_screen.dart";
import "../tips/care_guides_screen.dart";
import "../vaccinations/vaccinations_screen.dart";
import "../pharmacy/pharmacy_screen.dart";
import "../clinics/clinics_screen.dart";

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final _pages = const [
    HomeScreen(),
    AnimalsCareGuidesScreen(showBack: false),
    VaccinationsHubScreen(showBack: false),
    PharmacyScreen(showBack: false),
    ClinicsScreen(showBack: false),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: _pages[_index],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined),
              activeIcon: Icon(Icons.article),
              label: "Tips",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.vaccines_outlined),
              activeIcon: Icon(Icons.vaccines),
              label: "Vaccination",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined),
              activeIcon: Icon(Icons.medication),
              label: "Pharmacy",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_hospital_outlined),
              activeIcon: Icon(Icons.local_hospital),
              label: "Clinic",
            ),
          ],
        ),
      );
}
