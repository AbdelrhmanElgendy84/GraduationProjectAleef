import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";

class FirstAidScreen extends ConsumerWidget {
  const FirstAidScreen({super.key});
  Color _color(String urgency) => switch (urgency) {
        "Emergency" => AppColors.error,
        "High" => AppColors.warning,
        "Medium" => AppColors.info,
        _ => AppColors.success,
      };
  String _label(String urgency) => switch (urgency) {
        "Emergency" => "Emergency",
        "High" => "Urgent",
        "Medium" => "Moderate",
        _ => "Low",
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(firstAidProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("First Aid Guides")),
      body: guides.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final g = list[i];
            final c = _color(g["urgency"]);
            return Card(
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.healing, color: c, size: 22),
                  ),
                  title: Text(
                    g["titleEn"] ?? g["titleAr"] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    _label(g["urgency"]),
                    style: TextStyle(color: c, fontSize: 12),
                  ),
                  children: [
                    ...List.generate((g["steps"] as List).length, (k) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 11,
                              backgroundColor: AppColors.primaryLite,
                              child: Text(
                                "${k + 1}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                g["steps"][k],
                                style: const TextStyle(height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (g["warningAr"] != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                g["warningAr"],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
