import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "../../models/models.dart";

/// Tab-level Vaccinations Hub matching Figma (`014307.png` & `014311.png`).
class VaccinationsHubScreen extends ConsumerStatefulWidget {
  final bool showBack;
  const VaccinationsHubScreen({super.key, this.showBack = false});

  @override
  ConsumerState<VaccinationsHubScreen> createState() =>
      _VaccinationsHubScreenState();
}

class _VaccinationsHubScreenState extends ConsumerState<VaccinationsHubScreen> {
  String? _selectedPetId;
  String? _vaccineName;
  String? _ageGroup;
  bool _takenBefore = true;
  DateTime? _lastDate;
  bool _saving = false;

  static const _ages = [
    "1-3 months",
    "3-6 months",
    "6-12 months",
    "1-3 years",
    "3+ years",
  ];

  static const _fallbackVaccines = [
    "FVRCP (4-in-1)",
    "Rabies",
    "DHPPi-L (8-in-1)",
    "Distemper",
    "Bordetella (Kennel Cough)",
    "Deworming",
    "Newcastle Disease",
    "RHD (Rabbit Hemorrhagic Disease)",
  ];

  String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, "0")}/${d.month.toString().padLeft(2, "0")}/${d.year}";

  Future<void> _save(List<Pet> pets) async {
    final petId = _selectedPetId ?? (pets.isNotEmpty ? pets.first.id : null);
    if (petId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add a pet first.")),
      );
      return;
    }
    if (_vaccineName == null || _vaccineName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a vaccine name.")),
      );
      return;
    }
    final given = _lastDate ?? DateTime.now();
    setState(() => _saving = true);
    try {
      await ref.read(dioProvider).post(
        "/vaccinations",
        data: {
          "petId": petId,
          "vaccineName": _vaccineName,
          "administeredAt": given.toIso8601String(),
          "notes": _ageGroup != null ? "Age: $_ageGroup" : null,
        },
      );
      ref.invalidate(vaccinationCardProvider(petId));
      ref.invalidate(upcomingVaccinesProvider);
      if (!mounted) return;
      final pet = pets.firstWhere((p) => p.id == petId, orElse: () => pets.first);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AleefSuccessDialog(
          title: "Vaccination Saved",
          subtitle:
              "$_vaccineName recorded for ${pet.name}. View upcoming reminders in the schedule.",
          secondaryLabel: "Stay Here",
          onSecondary: () => Navigator.pop(ctx),
          primaryLabel: "View Schedule",
          onPrimary: () {
            Navigator.pop(ctx);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VaccinationSchedulePage(
                  petId: pet.id,
                  petName: pet.name,
                ),
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final petsAsync = ref.watch(petsProvider);
    final pets = petsAsync.valueOrNull ?? const <Pet>[];
    if (_selectedPetId == null && pets.isNotEmpty) {
      _selectedPetId = pets.first.id;
    }
    final activePet = pets
        .where((p) => p.id == _selectedPetId)
        .cast<Pet?>()
        .firstOrNull;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Vaccinations",
            showBack: widget.showBack,
            centerTitle: true,
            actions: [
              if (activePet != null)
                IconButton(
                  tooltip: "Vaccination Schedule",
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VaccinationSchedulePage(
                        petId: activePet.id,
                        petName: activePet.name,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.event_note_outlined,
                      color: Colors.white),
                ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.15),
                  ),
                  child: pets.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              "Register a pet to manage vaccinations",
                              style: TextStyle(color: AppColors.ink400),
                            ),
                          ),
                        )
                      : SizedBox(
                          height: 62,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: pets.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (_, i) {
                              final p = pets[i];
                              final isSel = p.id == _selectedPetId;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedPetId = p.id),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSel
                                              ? AppColors.primary
                                              : Colors.transparent,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 21,
                                        backgroundColor: AppColors.primaryLite,
                                        backgroundImage: p.imageUrl != null
                                            ? NetworkImage(p.imageUrl!)
                                            : null,
                                        child: p.imageUrl == null
                                            ? Text(
                                                p.name.characters.first
                                                    .toUpperCase(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primaryDark,
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      p.name,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: isSel
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSel
                                            ? AppColors.primary
                                            : AppColors.ink600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                AleefLabeledDropdown<String>(
                  label: "Vaccine Name",
                  value: _vaccineName,
                  hint: "Select vaccine",
                  items: _fallbackVaccines
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => _vaccineName = v),
                ),
                const SizedBox(height: 16),
                AleefLabeledDropdown<String>(
                  label: "Age",
                  value: _ageGroup,
                  hint: "Select age",
                  items: _ages
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) => setState(() => _ageGroup = v),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Taken vaccines before",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink900,
                        ),
                      ),
                    ),
                    Switch(
                      value: _takenBefore,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      onChanged: (v) => setState(() => _takenBefore = v),
                    ),
                  ],
                ),
                if (_takenBefore) ...[
                  const SizedBox(height: 12),
                  AleefLabeledPickerField(
                    label: "Last vaccination date",
                    text: _lastDate == null
                        ? "DD/MM/YYYY"
                        : _fmtDate(_lastDate!),
                    isPlaceholder: _lastDate == null,
                    icon: Icons.calendar_today_outlined,
                    onTap: () async {
                      final picked = await showAleefCalendarDialog(
                        context,
                        initialDate: _lastDate ?? DateTime.now(),
                        firstDate: DateTime(2015),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _lastDate = picked);
                    },
                  ),
                ],
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _saving ? null : () => _save(pets),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Save"),
                ),
                if (activePet != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VaccinationSchedulePage(
                          petId: activePet.id,
                          petName: activePet.name,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.vaccines_outlined, size: 18),
                    label: Text("View ${activePet.name}'s Schedule"),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Standalone Vaccination Schedule page matching Figma `014316.png`.
class VaccinationSchedulePage extends StatelessWidget {
  final String petId;
  final String petName;
  const VaccinationSchedulePage({
    super.key,
    required this.petId,
    required this.petName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "Vaccination Schedule", showBack: true),
          Expanded(
            child: VaccinationsScreen(
              petId: petId,
              petName: petName,
              embedded: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vaccination Schedule body (also embedded inside PetProfileScreen).
class VaccinationsScreen extends ConsumerStatefulWidget {
  final String petId;
  final String petName;
  final bool embedded;
  const VaccinationsScreen({
    super.key,
    required this.petId,
    required this.petName,
    this.embedded = false,
  });

  @override
  ConsumerState<VaccinationsScreen> createState() => _VaccinationsScreenState();
}

class _VaccinationsScreenState extends ConsumerState<VaccinationsScreen> {
  int _tabIndex = 0; // 0: All, 1: Taken, 2: Up coming

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(vaccinationCardProvider(widget.petId));
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const VaccinationsHubScreen(showBack: true),
          ),
        ),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Log Vaccine", style: TextStyle(color: Colors.white)),
      ),
      body: card.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (d) {
          final schedule = (d["schedule"] as List?) ?? [];
          final history = (d["history"] as List?) ?? [];

          // Build unified schedule list matching Figma cards
          final allItems = schedule.map((s) {
            final status = (s["status"] ?? "Pending").toString();
            final isTaken = status == "Done";
            return {
              "name": s["vaccineName"] ?? "",
              "notes": s["notes"] ?? "Recommended vaccination",
              "nextDueAt": s["nextDueAt"],
              "status": status,
              "isTaken": isTaken,
            };
          }).toList();

          // Also include logged history items not already represented in schedule
          for (final h in history) {
            final name = (h["vaccineName"] ?? "").toString();
            if (!allItems.any((x) => x["name"] == name)) {
              allItems.add({
                "name": name,
                "notes": h["notes"] ??
                    (h["clinicName"] != null
                        ? "Clinic: ${h["clinicName"]}"
                        : "Recorded dose"),
                "nextDueAt": h["nextDueAt"] ?? h["administeredAt"],
                "status": "Done",
                "isTaken": true,
              });
            }
          }

          final takenItems =
              allItems.where((x) => x["isTaken"] == true).toList();
          final upcomingItems =
              allItems.where((x) => x["isTaken"] != true).toList();
          final visible = switch (_tabIndex) {
            1 => takenItems,
            2 => upcomingItems,
            _ => allItems,
          };

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 96),
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.searchFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    _SegmentTab(
                      label: "All (${allItems.length})",
                      active: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    _SegmentTab(
                      label: "Taken (${takenItems.length})",
                      active: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                    _SegmentTab(
                      label: "Up coming (${upcomingItems.length})",
                      active: _tabIndex == 2,
                      onTap: () => setState(() => _tabIndex = 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(36),
                  child: Center(
                    child: Text(
                      "No vaccines in this category",
                      style: TextStyle(color: AppColors.ink400),
                    ),
                  ),
                )
              else
                ...visible.map((item) {
                  final isTaken = item["isTaken"] == true;
                  final status = item["status"].toString();
                  final dueStr = item["nextDueAt"]?.toString();
                  final due =
                      dueStr != null ? DateTime.tryParse(dueStr) : null;
                  final dateLabel = due != null
                      ? "${due.day.toString().padLeft(2, "0")}/${due.month.toString().padLeft(2, "0")}/${due.year}"
                      : "Pending";

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary, width: 1.15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: isTaken
                                  ? AppColors.primaryLite
                                  : AppColors.warningSoft,
                              child: Icon(
                                isTaken ? Icons.medication : Icons.vaccines,
                                size: 17,
                                color: isTaken
                                    ? AppColors.primaryDark
                                    : AppColors.warningText,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item["name"].toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink900,
                                ),
                              ),
                            ),
                            if (isTaken)
                              AleefStatusBadge.teal(
                                "Taken",
                                icon: Icons.check_circle,
                              )
                            else if (status == "Overdue")
                              AleefStatusBadge.danger(
                                "Overdue",
                                icon: Icons.error_outline,
                              )
                            else
                              AleefStatusBadge.amber(
                                "Up Coming",
                                icon: Icons.schedule,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item["notes"].toString(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.ink600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Next Vaccine Date  ",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SegmentTab({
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.primary : AppColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}
