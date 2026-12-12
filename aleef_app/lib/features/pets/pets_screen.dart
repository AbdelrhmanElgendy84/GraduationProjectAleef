import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "pet_profile_screen.dart";

class PetsScreen extends ConsumerWidget {
  const PetsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(petsProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPetScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          const AleefTopBar(title: "My Pets", showBack: true),
          Expanded(
            child: pets.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text("$e")),
              data: (list) => list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.pets,
                                size: 72, color: AppColors.primaryLite),
                            const SizedBox(height: 16),
                            const Text(
                              "No pets added yet",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Add your pet to book clinics and track their health",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.ink400),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(180, 48),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AddPetScreen()),
                              ),
                              child: const Text("Add Pet"),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PetProfileScreen(petId: p.id),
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
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: AppColors.primaryLite,
                                  backgroundImage: p.imageUrl != null
                                      ? NetworkImage(p.imageUrl!)
                                      : null,
                                  child: p.imageUrl == null
                                      ? Text(
                                          p.name.characters.first.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryDark,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                          color: AppColors.ink900,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${p.species}${p.breed != null && p.breed!.isNotEmpty ? " · ${p.breed}" : ""} · ${p.ageText}",
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.ink600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.primary,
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

class AddPetScreen extends ConsumerStatefulWidget {
  final bool isFirstPetFlow;
  const AddPetScreen({super.key, this.isFirstPetFlow = false});
  @override
  ConsumerState<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends ConsumerState<AddPetScreen> {
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _weight = TextEditingController();
  final _allergies = TextEditingController();
  String _species = "Cat";
  String _gender = "Male";
  DateTime? _birth;
  bool _neutered = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _weight.dispose();
    _allergies.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your pet's name")),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(dioProvider).post(
        "/pets",
        data: {
          "name": _name.text.trim(),
          "species": _species,
          "breed": _breed.text.trim().isEmpty ? null : _breed.text.trim(),
          "gender": _gender,
          "birthDate": _birth?.toIso8601String(),
          "weightKg": double.tryParse(_weight.text),
          "isNeutered": _neutered,
          "allergies":
              _allergies.text.trim().isEmpty ? null : _allergies.text.trim(),
        },
      );
      ref.invalidate(petsProvider);
      if (!widget.isFirstPetFlow && mounted) {
        Navigator.pop(context);
      }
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: widget.isFirstPetFlow ? "Register Your Pet" : "Add Pet",
            showBack: !widget.isFirstPetFlow,
            actions: widget.isFirstPetFlow
                ? [
                    IconButton(
                      tooltip: "Sign Out",
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: () {
                        ref.read(authProvider.notifier).logout();
                        ref.invalidate(petsProvider);
                      },
                    ),
                  ]
                : null,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                if (widget.isFirstPetFlow) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      border: Border.all(color: AppColors.primary, width: 1.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.pets, color: AppColors.primary),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Add your pet to save their profile so our AI assistant and vets can help you accurately.",
                            style: TextStyle(
                                fontSize: 13, color: AppColors.ink900),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                AleefLabeledField(
                  label: "Pet Name",
                  controller: _name,
                  hint: "e.g. Mimi",
                  suffixIcon: Icons.pets,
                ),
                const SizedBox(height: 14),
                AleefLabeledDropdown<String>(
                  label: "Species",
                  value: _species,
                  hint: "Select species",
                  items: const ["Cat", "Dog", "Bird", "Rabbit", "Other"]
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _species = v!),
                ),
                const SizedBox(height: 14),
                AleefLabeledField(
                  label: "Breed (Optional)",
                  controller: _breed,
                  hint: "e.g. Siamese, Golden Retriever",
                ),
                const SizedBox(height: 14),
                AleefLabeledDropdown<String>(
                  label: "Gender",
                  value: _gender,
                  hint: "Select gender",
                  items: const ["Male", "Female"]
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v!),
                ),
                const SizedBox(height: 14),
                AleefLabeledField(
                  label: "Weight (kg)",
                  controller: _weight,
                  hint: "e.g. 4.2",
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                AleefLabeledPickerField(
                  label: "Birth Date",
                  text: _birth == null
                      ? "DD/MM/YYYY"
                      : "${_birth!.day.toString().padLeft(2, "0")}/${_birth!.month.toString().padLeft(2, "0")}/${_birth!.year}",
                  isPlaceholder: _birth == null,
                  icon: Icons.calendar_today_outlined,
                  onTap: () async {
                    final d = await showAleefCalendarDialog(
                      context,
                      initialDate: _birth ?? DateTime.now(),
                      firstDate: DateTime(2005),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _birth = d);
                  },
                ),
                const SizedBox(height: 14),
                AleefLabeledField(
                  label: "Allergies (Optional)",
                  controller: _allergies,
                  hint: "Any known allergies",
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  value: _neutered,
                  onChanged: (v) => setState(() => _neutered = v),
                  title: const Text(
                    "Neutered / Spayed",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.isFirstPetFlow ? "Save & Continue" : "Save"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
