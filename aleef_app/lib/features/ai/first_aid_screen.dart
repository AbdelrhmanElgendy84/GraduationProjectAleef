import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";

class FirstAidScreen extends ConsumerWidget {
  const FirstAidScreen({super.key});
  Color _color(String urgency) => switch (urgency) {
        "Emergency" => AppColors.error,
        "High" => AppColors.warning,
        "Medium" => AppColors.primary,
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
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "First Aid Guides", showBack: true),
          Expanded(
            child: guides.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (list) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screen),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final g = list[i];
                  final urgency = (g["urgency"] ?? "Low").toString();
                  final c = _color(urgency);
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary, width: 1.15),
                    ),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(14, 0, 14, 14),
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
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink900,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: urgency == "Emergency"
                                ? AleefStatusBadge.danger(_label(urgency))
                                : urgency == "High"
                                    ? AleefStatusBadge.amber(_label(urgency))
                                    : AleefStatusBadge.teal(_label(urgency)),
                          ),
                        ),
                        children: [
                          ...List.generate((g["steps"] as List).length, (k) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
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
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      g["steps"][k],
                                      style: const TextStyle(
                                          height: 1.45,
                                          color: AppColors.ink900),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (g["warningAr"] != null)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.errorSoft,
                                border: Border.all(color: AppColors.error),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.warning_rounded,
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
                                        fontWeight: FontWeight.w500,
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
          ),
        ],
      ),
    );
  }
}
