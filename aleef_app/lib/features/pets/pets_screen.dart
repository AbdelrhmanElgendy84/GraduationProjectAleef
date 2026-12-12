import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "pet_profile_screen.dart";

class PetsScreen extends ConsumerWidget {
  const PetsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(petsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("My Pets")),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPetScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: pets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.pets, size: 72, color: AppColors.ink400),
                    const SizedBox(height: 16),
                    const Text(
                      "No pets added yet",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Add your pet to book clinics and track their health",
                      style: TextStyle(color: AppColors.ink400),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(180, 48),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddPetScreen()),
                      ),
                      child: const Text("Add Pet"),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screen),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final p = list[i];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryLite,
                        child: Text(
                          p.name.characters.first,
                          style: const TextStyle(
                            fontSize: 22,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      title: Text(
                        p.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "${p.species}${p.breed != null && p.breed!.isNotEmpty ? " · ${p.breed}" : ""} · ${p.ageText}",
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PetProfileScreen(petId: p.id))),
                    ),
                  );
                },
              ),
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFirstPetFlow ? "Register Your Pet" : "Add Pet"),
        actions: widget.isFirstPetFlow
            ? [
                IconButton(
                  tooltip: "Sign Out",
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    ref.read(authProvider.notifier).logout();
                    ref.invalidate(petsProvider);
                  },
                ),
              ]
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (widget.isFirstPetFlow) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: const Row(
                children: [
                  Icon(Icons.pets, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Add your pet to save their profile so our AI assistant and vets can help you accurately.",
                      style: TextStyle(fontSize: 13, color: AppColors.ink900),
                    ),
                  ),
                ],
              ),
            ),
          ],
          TextField(
            controller: _name,
            decoration: const InputDecoration(hintText: "Pet Name"),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _species,
            decoration: const InputDecoration(labelText: "Species"),
            items: const [
              "Cat",
              "Dog",
              "Bird",
              "Rabbit",
              "Other",
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _species = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _breed,
            decoration: const InputDecoration(hintText: "Breed (optional)"),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: "Gender"),
            items: const [
              DropdownMenuItem(value: "Male", child: Text("Male")),
              DropdownMenuItem(value: "Female", child: Text("Female")),
            ],
            onChanged: (v) => setState(() => _gender = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weight,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "Weight in kg"),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(2005),
                lastDate: DateTime.now(),
                initialDate: DateTime.now(),
              );
              if (d != null) setState(() => _birth = d);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: "Birth Date"),
              child: Text(
                _birth == null
                    ? "Select Date"
                    : "${_birth!.day}/${_birth!.month}/${_birth!.year}",
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _allergies,
            decoration:
                const InputDecoration(hintText: "Allergies (if any)"),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: _neutered,
            onChanged: (v) => setState(() => _neutered = v),
            title: const Text("Neutered / Spayed"),
            activeThumbColor: AppColors.primary,
          ),
          const SizedBox(height: 24),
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
    );
  }
}
