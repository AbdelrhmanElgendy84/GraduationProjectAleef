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
      appBar: AppBar(title: const Text("حيواناتي")),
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
                      "لسه مضفتش حيوانك",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "ضيف حيوانك عشان تقدر تحجز وتتابع سجله",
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
                      child: const Text("ضيف حيوان"),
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
                        "${p.species}${p.breed != null ? " · ${p.breed}" : ""} · ${p.ageText}",
                      ),
                      trailing: const Icon(Icons.arrow_back_ios, size: 14),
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
  const AddPetScreen({super.key});
  @override
  ConsumerState<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends ConsumerState<AddPetScreen> {
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _weight = TextEditingController();
  final _allergies = TextEditingController();
  String _species = "قطة";
  String _gender = "Male";
  DateTime? _birth;
  bool _neutered = false;
  bool _saving = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إضافة حيوان")),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(hintText: "اسم الحيوان"),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _species,
            decoration: const InputDecoration(labelText: "النوع"),
            items: const [
              "أخرى",
              "أرنب",
              "طائر",
              "كلب",
              "قطة",
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _species = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _breed,
            decoration: const InputDecoration(hintText: "الساللة"),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: "الجنس"),
            items: const [
              DropdownMenuItem(value: "Male", child: Text("ذكر")),
              DropdownMenuItem(value: "Female", child: Text("أنثى")),
            ],
            onChanged: (v) => setState(() => _gender = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weight,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "الوزن بالكيلو"),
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
              decoration: const InputDecoration(labelText: "تاريخ الميالد"),
              child: Text(
                _birth == null
                    ? "اختر التاريخ"
                    : "${_birth!.day}/${_birth!.month}/${_birth!.year}",
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _allergies,
            decoration: const InputDecoration(hintText: "الحساسية إن وجدت"),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: _neutered,
            onChanged: (v) => setState(() => _neutered = v),
            title: const Text("معقم"),
            activeThumbColor: AppColors.primary,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    try {
                      await ref.read(dioProvider).post(
                        "/pets",
                        data: {
                          "name": _name.text.trim(),
                          "species": _species,
                          "breed": _breed.text.trim(),
                          "gender": _gender,
                          "birthDate": _birth?.toIso8601String(),
                          "weightKg": double.tryParse(_weight.text),
                          "isNeutered": _neutered,
                          "allergies": _allergies.text.trim(),
                        },
                      );
                      ref.invalidate(petsProvider);
                      if (context.mounted) Navigator.pop(context);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(parseError(e))));
                      }
                    } finally {
                      if (mounted) setState(() => _saving = false);
                    }
                  },
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("حفظ"),
          ),
        ],
      ),
    );
  }
}
