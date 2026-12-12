import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "../bookings/bookings_screen.dart";
import "../pets/pets_screen.dart";
import "../subscriptions/subscriptions_screen.dart";

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "My Profile", showBack: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.primaryLite,
                          child: Icon(Icons.person,
                              size: 42, color: AppColors.primaryDark),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.fullName ?? "",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        user?.email ?? "",
                        style: const TextStyle(color: AppColors.ink400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.15),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading:
                            const Icon(Icons.pets, color: AppColors.primary),
                        title: const Text("My Pets",
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right,
                            color: AppColors.primary),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PetsScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.event_note_outlined,
                            color: AppColors.primary),
                        title: const Text("My Bookings",
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right,
                            color: AppColors.primary),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const BookingsScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.workspace_premium_outlined,
                            color: AppColors.primary),
                        title: const Text("Subscriptions",
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        trailing: const Icon(Icons.chevron_right,
                            color: AppColors.primary),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SubscriptionsScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined,
                            color: AppColors.primary),
                        title: Text(user?.phoneNumber ?? "Not set"),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_city_outlined,
                            color: AppColors.primary),
                        title: Text(user?.city ?? "City not set"),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error, width: 1.3),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () {
                    ref.read(authProvider.notifier).logout();
                    ref.invalidate(petsProvider);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Sign Out"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
