import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";

class VaccinationsScreen extends ConsumerWidget {
  final String petId;
  final String petName;
  const VaccinationsScreen({
    super.key,
    required this.petId,
    required this.petName,
  });
  Color _c(String s) => switch (s) {
        "Overdue" => AppColors.error,
        "DueSoon" => AppColors.warning,
        "Pending" => AppColors.info,
        _ => AppColors.success,
      };
  String _label(String s) => switch (s) {
        "Overdue" => "Overdue",
        "DueSoon" => "Due Soon",
        "Pending" => "Not Started",
        _ => "Done",
      };
  IconData _icon(String s) => switch (s) {
        "Overdue" => Icons.error_outline,
        "DueSoon" => Icons.schedule,
        "Pending" => Icons.radio_button_unchecked,
        _ => Icons.check_circle_outline,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref.watch(vaccinationCardProvider(petId));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _addDialog(context, ref),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Log Vaccine", style: TextStyle(color: Colors.white)),
      ),
      body: card.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (d) {
          final schedule = (d["schedule"] as List?) ?? [];
          final history = (d["history"] as List?) ?? [];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              const Text("Vaccination Schedule",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ...schedule.map((s) {
                final status = s["status"] ?? "Done";
                final color = _c(status);
                final due = s["nextDueAt"] != null
                    ? DateTime.parse(s["nextDueAt"])
                    : null;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10)),
                      child: Icon(_icon(status), color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(s["vaccineName"] ?? "",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999)),
                              child: Text(_label(status),
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: color,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          if (due != null)
                            Text(
                                status == "Done"
                                    ? "Next dose: ${due.day}/${due.month}/${due.year}"
                                    : "Due date: ${due.day}/${due.month}/${due.year}",
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.ink400)),
                          if (s["daysLeft"] != null) ...[
                            const SizedBox(height: 2),
                            Text(
                                (s["daysLeft"] as int) < 0
                                    ? "Overdue by ${(s["daysLeft"] as int).abs()} days"
                                    : "In ${s["daysLeft"]} days",
                                style: TextStyle(fontSize: 11, color: color)),
                          ],
                          if (s["notes"] != null) ...[
                            const SizedBox(height: 2),
                            Text(s["notes"],
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.ink400)),
                          ],
                        ],
                      ),
                    ),
                  ]),
                );
              }),
              const SizedBox(height: 24),
              const Text("Recorded Vaccinations",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              if (history.isEmpty)
                const Text("No vaccinations recorded yet",
                    style: TextStyle(color: AppColors.ink400)),
              ...history.map((h) {
                final d = DateTime.parse(h["administeredAt"]);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: Row(children: [
                    const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primaryLite,
                        child: Icon(Icons.vaccines,
                            size: 18, color: AppColors.primary)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h["vaccineName"] ?? "",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 3),
                          Text(
                              "${d.day}/${d.month}/${d.year}"
                              "${h["clinicName"] != null ? " · ${h["clinicName"]}" : ""}",
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.ink400)),
                        ],
                      ),
                    ),
                    if (h["nextDueAt"] != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text("Next",
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.ink400)),
                          Text(() {
                            final nd = DateTime.parse(h["nextDueAt"]);
                            return "${nd.day}/${nd.month}/${nd.year}";
                          }(),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.primary)),
                        ],
                      ),
                  ]),
                );
              }),
              const SizedBox(height: 90),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final batchCtrl = TextEditingController();
    final clinicCtrl = TextEditingController();
    DateTime given = DateTime.now();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999))),
            const SizedBox(height: 16),
            const Text("Log Vaccination",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: "Vaccine Name")),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                    context: ctx,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDate: given);
                if (d != null) setState(() => given = d);
              },
              child: InputDecorator(
                decoration:
                    const InputDecoration(labelText: "Administration Date"),
                child: Text("${given.day}/${given.month}/${given.year}"),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
                controller: batchCtrl,
                decoration:
                    const InputDecoration(hintText: "Batch Number (optional)")),
            const SizedBox(height: 10),
            TextField(
                controller: clinicCtrl,
                decoration:
                    const InputDecoration(hintText: "Clinic Name (optional)")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ref.read(dioProvider).post("/vaccinations", data: {
                    "petId": petId,
                    "vaccineName": nameCtrl.text.trim(),
                    "administeredAt": given.toIso8601String(),
                    "batchNumber": batchCtrl.text.trim().isEmpty
                        ? null
                        : batchCtrl.text.trim(),
                    "clinicName": clinicCtrl.text.trim().isEmpty
                        ? null
                        : clinicCtrl.text.trim(),
                  });
                  ref.invalidate(vaccinationCardProvider);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Vaccination recorded")));
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx)
                        .showSnackBar(SnackBar(content: Text(parseError(e))));
                  }
                }
              },
              child: const Text("Save"),
            ),
          ]),
        ),
      ),
    );
  }
}
