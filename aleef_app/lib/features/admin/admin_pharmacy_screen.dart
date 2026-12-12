import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";

class AdminPharmacyScreen extends ConsumerStatefulWidget {
  const AdminPharmacyScreen({super.key});

  @override
  ConsumerState<AdminPharmacyScreen> createState() =>
      _AdminPharmacyScreenState();
}

class _AdminPharmacyScreenState extends ConsumerState<AdminPharmacyScreen> {
  int _tab = 0; // 0: Medicines, 1: Orders

  Future<void> _openMedicineForm([Map<String, dynamic>? med]) async {
    final name = TextEditingController(text: med?["name"] ?? "");
    final subtitle = TextEditingController(text: med?["subtitle"] ?? "");
    final price = TextEditingController(text: "${med?["price"] ?? ""}");
    final stock =
        TextEditingController(text: "${med?["stockQuantity"] ?? 20}");
    final desc = TextEditingController(text: med?["description"] ?? "");
    String category = med?["category"] ?? "Antibiotics";
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
          title: Text(
            med == null ? "Add Medicine" : "Edit Medicine",
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AleefLabeledField(label: "Medicine Name", controller: name),
                const SizedBox(height: 10),
                AleefLabeledField(
                    label: "Form & Volume",
                    controller: subtitle,
                    hint: "e.g. Oral Suspension · 100 ml"),
                const SizedBox(height: 10),
                AleefLabeledDropdown<String>(
                  label: "Category",
                  value: category,
                  hint: "Category",
                  items: const ["Antibiotics", "Vitamins", "Parasite Care"]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setModalState(() => category = v!),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: AleefLabeledField(
                        label: "Price (EGP)",
                        controller: price,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AleefLabeledField(
                        label: "Stock",
                        controller: stock,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AleefLabeledField(
                  label: "Description",
                  controller: desc,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
              onPressed: saving
                  ? null
                  : () async {
                      final p = double.tryParse(price.text);
                      final s = int.tryParse(stock.text);
                      if (name.text.trim().isEmpty || p == null || s == null) {
                        return;
                      }
                      setModalState(() => saving = true);
                      try {
                        final body = {
                          "name": name.text.trim(),
                          "subtitle": subtitle.text.trim(),
                          "category": category,
                          "description": desc.text.trim(),
                          "price": p,
                          "stockQuantity": s,
                          "isActive": med?["isActive"] ?? true,
                        };
                        final dio = ref.read(dioProvider);
                        if (med == null) {
                          await dio.post("/admin/pharmacy/medicines",
                              data: body);
                        } else {
                          await dio.put(
                              "/admin/pharmacy/medicines/${med["id"]}",
                              data: body);
                        }
                        ref.invalidate(adminPharmacyMedicinesProvider);
                        ref.invalidate(medicinesProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setModalState(() => saving = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text(parseError(e))),
                          );
                        }
                      }
                    },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final medsAsync = ref.watch(adminPharmacyMedicinesProvider);
    final ordersAsync = ref.watch(adminPharmacyOrdersProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => _openMedicineForm(),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: Column(
        children: [
          AleefTopBar(
            title: "Pharmacy Management",
            showBack: false,
            actions: [
              IconButton(
                onPressed: () {
                  ref.invalidate(adminPharmacyMedicinesProvider);
                  ref.invalidate(adminPharmacyOrdersProvider);
                },
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.searchFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: "Medicines",
                    active: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TabPill(
                    label: "Orders",
                    active: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? medsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text("$e")),
                    data: (list) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 88),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final m = Map<String, dynamic>.from(list[i]);
                        final active = m["isActive"] == true;
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.primary, width: 1.15),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.medication_liquid,
                                    color: AppColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m["name"] ?? "",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      "${m["category"]} · ${m["price"]} EGP · Stock: ${m["stockQuantity"]}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.ink600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: active,
                                activeThumbColor: Colors.white,
                                activeTrackColor: AppColors.primary,
                                onChanged: (_) async {
                                  await ref.read(dioProvider).patch(
                                      "/admin/pharmacy/medicines/${m["id"]}/toggle");
                                  ref.invalidate(
                                      adminPharmacyMedicinesProvider);
                                  ref.invalidate(medicinesProvider);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.primary),
                                onPressed: () => _openMedicineForm(m),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                : ordersAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text("$e")),
                    data: (list) => list.isEmpty
                        ? const Center(
                            child: Text(
                              "No pharmacy orders yet",
                              style: TextStyle(color: AppColors.ink400),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(18),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) {
                              final o = Map<String, dynamic>.from(list[i]);
                              final status = (o["status"] ?? "Pending").toString();
                              final items = (o["items"] as List?) ?? [];
                              return Container(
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
                                        Text(
                                          o["orderNumber"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const Spacer(),
                                        status == "Delivered" ||
                                                status == "Confirmed"
                                            ? AleefStatusBadge.teal(status)
                                            : status == "Cancelled"
                                                ? AleefStatusBadge.danger(
                                                    status)
                                                : AleefStatusBadge.amber(
                                                    status),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "${o["user"]?["fullName"] ?? ""} · ${o["totalAmount"]} EGP",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    if (items.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        items
                                            .map((x) =>
                                                "${x["name"]} x${x["quantity"]}")
                                            .join(", "),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.ink600,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        for (final s in [
                                          "Confirmed",
                                          "Delivered",
                                          "Cancelled"
                                        ])
                                          if (s != status)
                                            OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                minimumSize:
                                                    const Size(80, 30),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10),
                                                textStyle: const TextStyle(
                                                    fontSize: 11.5),
                                              ),
                                              onPressed: () async {
                                                await ref.read(dioProvider).patch(
                                                    "/admin/pharmacy/orders/${o["id"]}/status",
                                                    data: {"status": s});
                                                ref.invalidate(
                                                    adminPharmacyOrdersProvider);
                                              },
                                              child: Text(s),
                                            ),
                                      ],
                                    ),
                                  ],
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

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: active ? AppColors.primary : AppColors.ink600,
            ),
          ),
        ),
      ),
    );
  }
}
