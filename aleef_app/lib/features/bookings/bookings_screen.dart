import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "booking_details_screen.dart";

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});
  Color _c(String s) => switch (s) {
        "Confirmed" => AppColors.success,
        "Pending" => AppColors.info,
        "Cancelled" => AppColors.error,
        "Completed" => AppColors.ink400,
        _ => AppColors.ink600,
      };
  String _label(String s) => switch (s) {
        "Pending" => "Pending",
        "Confirmed" => "Confirmed",
        "Completed" => "Completed",
        "Cancelled" => "Cancelled",
        _ => "No Show",
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider(null));
    return Scaffold(
      appBar: AppBar(title: const Text("My Bookings")),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => list.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.event_note_outlined,
                        size: 72, color: AppColors.ink400),
                    SizedBox(height: 16),
                    Text("No bookings yet", style: TextStyle(fontSize: 17)),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screen),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final b = list[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                BookingDetailsScreen(bookingId: b.id))),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Text(b.clinicName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: _c(b.status).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999)),
                                child: Text(_label(b.status),
                                    style: TextStyle(
                                        fontSize: 11, color: _c(b.status))),
                              ),
                            ]),
                            const SizedBox(height: 10),
                            Row(children: [
                              const Icon(Icons.pets,
                                  size: 15, color: AppColors.ink400),
                              const SizedBox(width: 6),
                              Text(b.petName,
                                  style: const TextStyle(fontSize: 13)),
                              const SizedBox(width: 16),
                              const Icon(Icons.medical_services_outlined,
                                  size: 15, color: AppColors.ink400),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(b.serviceName,
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ]),
                            const SizedBox(height: 8),
                            Row(children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 15, color: AppColors.ink400),
                              const SizedBox(width: 6),
                              Text(
                                  "${b.scheduledAt.day}/${b.scheduledAt.month}"
                                  " ${b.scheduledAt.hour.toString().padLeft(2, "0")}"
                                  ":${b.scheduledAt.minute.toString().padLeft(2, "0")}",
                                  style: const TextStyle(fontSize: 13)),
                              const Spacer(),
                              Text("${b.totalPrice.toInt()} EGP",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary)),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 12, color: AppColors.ink400),
                            ]),
                            const SizedBox(height: 4),
                            Text(b.bookingNumber,
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.ink400)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
