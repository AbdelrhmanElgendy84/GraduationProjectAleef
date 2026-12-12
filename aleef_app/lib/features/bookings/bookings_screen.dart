import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "booking_details_screen.dart";

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  Widget _badge(String s) => switch (s) {
        "Confirmed" || "Completed" => AleefStatusBadge.teal(s),
        "Pending" => AleefStatusBadge.amber("Pending"),
        "Cancelled" || "NoShow" => AleefStatusBadge.danger(s),
        _ => AleefStatusBadge.teal(s),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider(null));
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "My Bookings", showBack: true),
          Expanded(
            child: bookings.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (list) => list.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_note_outlined,
                              size: 72, color: AppColors.primaryLite),
                          SizedBox(height: 16),
                          Text(
                            "No bookings yet",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final b = list[i];
                        return InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BookingDetailsScreen(bookingId: b.id),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.primary, width: 1.15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        b.clinicName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: AppColors.ink900,
                                        ),
                                      ),
                                    ),
                                    _badge(b.status),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.pets,
                                        size: 15, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Text(b.petName,
                                        style: const TextStyle(fontSize: 13)),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.medical_services_outlined,
                                        size: 15, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        b.serviceName,
                                        style: const TextStyle(fontSize: 13),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined,
                                        size: 15, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${b.scheduledAt.day.toString().padLeft(2, "0")}/${b.scheduledAt.month.toString().padLeft(2, "0")} "
                                      "${b.scheduledAt.hour.toString().padLeft(2, "0")}:${b.scheduledAt.minute.toString().padLeft(2, "0")}",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    const Spacer(),
                                    Text(
                                      "${b.totalPrice.toInt()} EGP",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.chevron_right,
                                        size: 18, color: AppColors.primary),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b.bookingNumber,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.ink400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
