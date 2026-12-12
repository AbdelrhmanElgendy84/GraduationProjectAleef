import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../core/network/api_client.dart";
import "../../../core/theme/app_theme.dart";
import "../../../core/widgets/aleef_ui.dart";

class AdminWave4Screen extends ConsumerWidget {
  final bool embedded;
  const AdminWave4Screen({super.key, this.embedded = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = FutureProvider.autoDispose((providerRef) async {
      final response =
          await providerRef.read(dioProvider).get("/admin/wave4/dashboard");
      return Map<String, dynamic>.from(response.data);
    });
    final data = ref.watch(dashboard);
    final body = data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(parseError(error))),
        data: (value) => GridView.count(
          padding: const EdgeInsets.all(AppSpacing.screen),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _Card(
              "Active Subscriptions",
              "${value["activeSubscriptions"]}",
              Icons.verified_user,
              AppColors.success,
            ),
            _Card(
              "Weekly Plans",
              "${value["weeklySubscriptions"]}",
              Icons.date_range,
              AppColors.info,
            ),
            _Card(
              "Monthly Plans",
              "${value["monthlySubscriptions"]}",
              Icons.calendar_month,
              AppColors.primary,
            ),
            _Card(
              "Paid Revenue",
              "${value["paidRevenue"]} EGP",
              Icons.payments,
              AppColors.accent,
            ),
            _Card(
              "AI Assessments",
              "${value["totalAssessments"]}",
              Icons.smart_toy,
              AppColors.info,
            ),
            _Card(
              "Emergency Cases",
              "${value["emergencyAssessments"]}",
              Icons.emergency,
              AppColors.error,
            ),
          ],
        ),
      );
    if (embedded) return body;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "AI & Subscriptions", showBack: true),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _Card(
    this.label,
    this.value,
    this.icon,
    this.color,
  );
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.ink400,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
