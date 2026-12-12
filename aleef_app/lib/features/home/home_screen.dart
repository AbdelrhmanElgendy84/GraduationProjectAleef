import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../ai/ai_chat_screen.dart";
import "../ai/first_aid_screen.dart";
import "../bookings/bookings_screen.dart";
import "../clinics/clinics_screen.dart";
import "../notifications/notifications_screen.dart";
import "../pets/pet_profile_screen.dart";
import "../search/search_screen.dart";

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  void _go(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final pets = ref.watch(petsProvider);
    final bookings = ref.watch(bookingsProvider(null));
    final vaccines = ref.watch(upcomingVaccinesProvider);
    final unread = ref.watch(unreadCountProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(petsProvider);
            ref.invalidate(bookingsProvider);
            ref.invalidate(upcomingVaccinesProvider);
            ref.invalidate(unreadCountProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              Row(children: [
                const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryLite,
                    child: Icon(Icons.person, color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Welcome back",
                          style:
                              TextStyle(fontSize: 12, color: AppColors.ink400)),
                      Text(user?.fullName ?? "",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _go(context, const SearchScreen()),
                  icon: const Icon(Icons.search_outlined),
                ),
                IconButton(
                  onPressed: () => _go(context, const NotificationsScreen()),
                  icon: Badge(
                    isLabelVisible: (unread.valueOrNull ?? 0) > 0,
                    label: Text("${unread.valueOrNull ?? 0}"),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              vaccines.maybeWhen(
                data: (list) {
                  final urgent = list
                      .where((v) =>
                          v["isOverdue"] == true ||
                          ((v["daysLeft"] as num?) ?? 999) <= 7)
                      .toList();
                  if (urgent.isEmpty) return const SizedBox.shrink();
                  final first = urgent.first;
                  final text = urgent.length == 1
                      ? "Vaccine ${first["vaccineName"]} for ${first["petName"]} "
                          "${first["isOverdue"] == true ? 'overdue' : 'due in ${first["daysLeft"]} days'}"
                      : "${urgent.length} vaccine reminders need attention";
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(AppRadius.card)),
                    child: Row(children: [
                      const Icon(Icons.vaccines, color: AppColors.warning),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(text,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600))),
                      TextButton(
                          onPressed: () => _go(context, const ClinicsScreen()),
                          child: const Text("Book")),
                    ]),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              GestureDetector(
                onTap: () => _go(context, const AiChatScreen()),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark]),
                      borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.medical_services,
                          color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("AI Smart Assistant",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text("Describe symptoms & get instant first-aid steps",
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 16),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              Row(children: [
                _Quick(
                    Icons.emergency_outlined,
                    "First Aid",
                    AppColors.error,
                    () => _go(context, const FirstAidScreen())),
                const SizedBox(width: 12),
                _Quick(Icons.near_me_outlined, "Nearby Clinics", AppColors.info,
                    () => _go(context, const ClinicsScreen())),
                const SizedBox(width: 12),
                _Quick(Icons.event_note_outlined, "My Bookings",
                    AppColors.accent, () => _go(context, const BookingsScreen())),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _Quick(Icons.health_and_safety_outlined, "Symptom Check",
                    AppColors.primary, () {
                  Navigator.pushNamed(context, "/ai-assessment");
                }),
                const SizedBox(width: 12),
                _Quick(Icons.workspace_premium_outlined, "Subscriptions",
                    AppColors.accent, () {
                  Navigator.pushNamed(context, "/subscriptions");
                }),
                const SizedBox(width: 12),
                const Expanded(child: SizedBox.shrink()),
              ]),
              const SizedBox(height: 24),
              const Text("My Pets",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: pets.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text("$e"),
                  data: (list) => list.isEmpty
                      ? const Center(
                          child: Text("No pets added yet",
                              style: TextStyle(color: AppColors.ink400)))
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 14),
                          itemBuilder: (_, i) {
                            final p = list[i];
                            return GestureDetector(
                              onTap: () =>
                                  _go(context, PetProfileScreen(petId: p.id)),
                              child: Column(children: [
                                CircleAvatar(
                                  radius: 34,
                                  backgroundColor: AppColors.primaryLite,
                                  backgroundImage: p.imageUrl != null
                                      ? NetworkImage(p.imageUrl!)
                                      : null,
                                  child: p.imageUrl == null
                                      ? Text(p.name.characters.first,
                                          style: const TextStyle(
                                              fontSize: 24,
                                              color: AppColors.primary))
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                Text(p.name,
                                    style: const TextStyle(fontSize: 12)),
                              ]),
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(height: 24),
              const Text("Upcoming Bookings",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              bookings.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text("$e"),
                data: (list) {
                  final upcoming = list
                      .where((b) => b.scheduledAt.isAfter(DateTime.now()))
                      .take(3)
                      .toList();
                  if (upcoming.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                            child: Text("No upcoming bookings",
                                style: TextStyle(color: AppColors.ink400))),
                      ),
                    );
                  }
                  return Column(
                    children: upcoming
                        .map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                child: ListTile(
                                  leading: const CircleAvatar(
                                      backgroundColor: AppColors.primaryLite,
                                      child: Icon(Icons.event,
                                          color: AppColors.primary)),
                                  title: Text(b.clinicName),
                                  subtitle:
                                      Text("${b.petName} · ${b.serviceName}"),
                                  trailing: Text(b.statusLabel,
                                      style: const TextStyle(fontSize: 12)),
                                ),
                              ),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Quick(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11)),
            ]),
          ),
        ),
      );
}
