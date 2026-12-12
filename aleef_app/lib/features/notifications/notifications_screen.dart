import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  IconData _icon(String type) => switch (type) {
        "Booking" => Icons.event_note_outlined,
        "Vaccine" => Icons.vaccines_outlined,
        "Medical" => Icons.medical_services_outlined,
        "Payment" => Icons.payment_outlined,
        _ => Icons.notifications_outlined,
      };
  Color _color(String type) => switch (type) {
        "Booking" => AppColors.info,
        "Vaccine" => AppColors.warning,
        "Medical" => AppColors.primary,
        "Payment" => AppColors.success,
        _ => AppColors.ink400,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(notificationsProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white70, width: 1.4),
                ),
                child: const Icon(Icons.chevron_left, color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
        title: const Text("Notifications"),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(dioProvider).patch("/notifications/read-all");
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadCountProvider);
            },
            child: const Text(
              "Mark all read",
              style: TextStyle(fontSize: 12.5, color: Colors.white),
            ),
          ),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (d) {
          final items = (d["items"] as List?) ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.notifications_off_outlined,
                    size: 70, color: AppColors.ink400),
                SizedBox(height: 14),
                Text("No notifications", style: TextStyle(fontSize: 16)),
              ]),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 70),
            itemBuilder: (_, i) {
              final n = items[i];
              final isRead = n["isRead"] == true;
              final type = (n["type"] ?? "System").toString();
              final created = DateTime.parse(n["createdAt"]);
              return Dismissible(
                key: Key(n["id"].toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                    color: AppColors.error,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child:
                        const Icon(Icons.delete_outline, color: Colors.white)),
                onDismissed: (_) async {
                  await ref
                      .read(dioProvider)
                      .delete("/notifications/${n["id"]}");
                  ref.invalidate(notificationsProvider);
                  ref.invalidate(unreadCountProvider);
                },
                child: InkWell(
                  onTap: () async {
                    if (!isRead) {
                      await ref
                          .read(dioProvider)
                          .patch("/notifications/${n["id"]}/read");
                      ref.invalidate(notificationsProvider);
                      ref.invalidate(unreadCountProvider);
                    }
                  },
                  child: Container(
                    color: isRead ? Colors.transparent : AppColors.primarySoft,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: _color(type).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12)),
                          child:
                              Icon(_icon(type), color: _color(type), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n["title"] ?? "",
                                  style: TextStyle(
                                      fontWeight: isRead
                                          ? FontWeight.normal
                                          : FontWeight.bold,
                                      fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(n["body"] ?? "",
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.ink600,
                                      height: 1.4)),
                              const SizedBox(height: 6),
                              Text(_timeAgo(created),
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.ink400)),
                            ],
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    if (diff.inDays < 7) return "${diff.inDays}d ago";
    return "${d.day}/${d.month}/${d.year}";
  }
}
