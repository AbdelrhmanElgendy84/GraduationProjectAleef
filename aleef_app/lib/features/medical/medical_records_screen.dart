import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";

class MedicalRecordsScreen extends ConsumerWidget {
  final String petId;
  final String petName;
  const MedicalRecordsScreen({
    super.key,
    required this.petId,
    required this.petName,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(medicalRecordsProvider(petId));
    return Scaffold(
      body: records.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_open, size: 70, color: AppColors.ink400),
                  SizedBox(height: 14),
                  Text("No medical records yet",
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text("Each vet visit for your pet will appear here",
                      style: TextStyle(color: AppColors.ink400)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.screen),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final r = list[i];
              final d = DateTime.parse(r["createdAt"]);
              final meds = (r["medicines"] as List?) ?? [];
              final isLast = i == list.length - 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                      ),
                      if (!isLast)
                        Expanded(
                            child:
                                Container(width: 2, color: AppColors.border)),
                    ]),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: AppColors.surface,
                              border: Border.all(color: AppColors.border),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.card)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Text(r["diagnosis"] ?? "",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15)),
                                ),
                                Text("${d.day}/${d.month}/${d.year}",
                                    style: const TextStyle(
                                        fontSize: 11, color: AppColors.ink400)),
                              ]),
                              const SizedBox(height: 8),
                              Text(
                                  "${r["clinic"]}"
                                  "${r["doctor"] != null ? " · ${r["doctor"]}" : ""}",
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.ink600)),
                              if (r["symptoms"] != null) ...[
                                const SizedBox(height: 10),
                                _Line("Symptoms", r["symptoms"]),
                              ],
                              if (r["treatment"] != null)
                                _Line("Treatment", r["treatment"]),
                              if (r["weightKg"] != null ||
                                  r["temperatureC"] != null) ...[
                                const SizedBox(height: 10),
                                Row(children: [
                                  if (r["weightKg"] != null)
                                    _Vital(Icons.monitor_weight_outlined,
                                        "${r["weightKg"]} kg"),
                                  if (r["temperatureC"] != null) ...[
                                    const SizedBox(width: 10),
                                    _Vital(Icons.thermostat,
                                        "${r["temperatureC"]} °C"),
                                  ],
                                ]),
                              ],
                              if (meds.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 10),
                                const Text("Prescription",
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ...meds.map((m) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.medication_outlined,
                                              size: 16,
                                              color: AppColors.primary),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(m["medicineName"] ?? "",
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600)),
                                                Text(
                                                    "${m["dosage"]} · "
                                                    "${m["frequency"]} · "
                                                    "${m["durationDays"]} days",
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        color:
                                                            AppColors.ink400)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                              ],
                              if (r["followUpDate"] != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: AppColors.accent
                                          .withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Row(children: [
                                    const Icon(Icons.event_repeat,
                                        size: 16, color: AppColors.accent),
                                    const SizedBox(width: 8),
                                    Text(
                                        "Follow-up: "
                                        "${DateTime.parse(r["followUpDate"]).day}/"
                                        "${DateTime.parse(r["followUpDate"]).month}",
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.accent)),
                                  ]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label, value;
  const _Line(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
                fontSize: 13, color: AppColors.ink600, height: 1.5),
            children: [
              TextSpan(
                  text: "$label: ",
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              TextSpan(text: value),
            ],
          ),
        ),
      );
}

class _Vital extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Vital(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(text,
              style: const TextStyle(fontSize: 11, color: AppColors.primary)),
        ]),
      );
}
