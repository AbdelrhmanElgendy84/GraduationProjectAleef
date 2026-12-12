import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:url_launcher/url_launcher.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../reviews/add_review_screen.dart";

class BookingDetailsScreen extends ConsumerWidget {
  final String bookingId;
  const BookingDetailsScreen({super.key, required this.bookingId});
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
    final detail = ref.watch(bookingDetailsProvider(bookingId));
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 60,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.maybePop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white70, width: 1.4),
                          ),
                          child: const Icon(Icons.chevron_left,
                              color: Colors.white, size: 22),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          "Booking Details",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 34),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (b) {
          final status = (b["status"] ?? "Pending").toString();
          final clinic = b["clinic"] as Map<String, dynamic>?;
          final pet = b["pet"] as Map<String, dynamic>?;
          final service = b["service"] as Map<String, dynamic>?;
          final doctor = b["doctor"] as Map<String, dynamic>?;
          final when = DateTime.parse(b["scheduledAt"]);
          final canCancel = status == "Pending" || status == "Confirmed";
          final canReview = status == "Completed";
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: _c(status).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.card)),
                child: Row(children: [
                  Icon(Icons.event_available, color: _c(status), size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_label(status),
                            style: TextStyle(
                                color: _c(status),
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(b["bookingNumber"] ?? "",
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.ink600)),
                      ],
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              _Section(title: "Appointment", rows: [
                (
                  "Date",
                  "${when.year}/${when.month.toString().padLeft(2, "0")}"
                      "/${when.day.toString().padLeft(2, "0")}"
                ),
                (
                  "Time",
                  "${when.hour.toString().padLeft(2, "0")}"
                      ":${when.minute.toString().padLeft(2, "0")}"
                ),
                ("Duration", "${b["durationMinutes"] ?? 30} min"),
              ]),
              const SizedBox(height: 14),
              if (pet != null)
                _Section(title: "Pet", rows: [
                  ("Name", pet["name"] ?? ""),
                  ("Species", pet["species"] ?? ""),
                  if (pet["breed"] != null &&
                      pet["breed"].toString().isNotEmpty)
                    ("Breed", pet["breed"]),
                ]),
              const SizedBox(height: 14),
              if (service != null)
                _Section(title: "Service", rows: [
                  ("Service", service["nameEn"] ?? service["nameAr"] ?? ""),
                  ("Price", "${b["totalPrice"]} EGP"),
                  (
                    "Payment",
                    b["paymentStatus"] == "Paid" ? "Paid" : "Unpaid"
                  ),
                ]),
              const SizedBox(height: 14),
              if (doctor != null)
                _Section(title: "Doctor", rows: [
                  ("Name", doctor["fullName"] ?? ""),
                  ("Specialty", doctor["specialization"] ?? ""),
                ]),
              const SizedBox(height: 14),
              if (clinic != null) ...[
                _Section(title: "Clinic", rows: [
                  ("Name", clinic["name"] ?? ""),
                  ("Address", clinic["address"] ?? ""),
                  ("Phone", clinic["phoneNumber"] ?? ""),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          launchUrl(Uri.parse("tel:${clinic["phoneNumber"]}")),
                      icon: const Icon(Icons.call, size: 18),
                      label: const Text("Call"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse(
                          "https://www.google.com/maps/dir/?api=1&destination="
                          "${clinic["latitude"]},${clinic["longitude"]}")),
                      icon: const Icon(Icons.directions, size: 18),
                      label: const Text("Directions"),
                    ),
                  ),
                ]),
              ],
              const SizedBox(height: 24),
              if (canReview)
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              AddReviewScreen(bookingId: bookingId))),
                  icon: const Icon(Icons.star_outline),
                  label: const Text("Rate Visit"),
                ),
              if (canCancel) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size.fromHeight(50)),
                  onPressed: () => _confirmCancel(context, ref),
                  icon: const Icon(Icons.close),
                  label: const Text("Cancel Booking"),
                ),
              ],
              const SizedBox(height: 30),
            ],
          );
        },
      ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Cancel Booking"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Are you sure you want to cancel this booking?"),
            const SizedBox(height: 14),
            TextField(
              controller: reason,
              decoration:
                  const InputDecoration(hintText: "Cancellation reason"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Back")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Confirm Cancel",
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(dioProvider).patch("/bookings/$bookingId/cancel",
          data: {"reason": reason.text.trim()});
      ref.invalidate(bookingDetailsProvider);
      ref.invalidate(bookingsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Booking cancelled")));
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;
  const _Section({required this.title, required this.rows});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    SizedBox(
                        width: 90,
                        child: Text(r.$1,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.ink400))),
                    Expanded(
                        child:
                            Text(r.$2, style: const TextStyle(fontSize: 13))),
                  ]),
                )),
          ],
        ),
      );
}
