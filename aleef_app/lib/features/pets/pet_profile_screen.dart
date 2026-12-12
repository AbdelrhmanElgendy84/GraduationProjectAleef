import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/network/providers2.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";
import "../medical/medical_records_screen.dart";
import "../vaccinations/vaccinations_screen.dart";

class PetProfileScreen extends ConsumerStatefulWidget {
  final String petId;
  const PetProfileScreen({super.key, required this.petId});
  @override
  ConsumerState<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends ConsumerState<PetProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 4, vsync: this);
  Pet? _pet;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await ref.read(dioProvider).get("/pets/${widget.petId}");
      setState(() {
        _pet = Pet.fromJson(Map<String, dynamic>.from(r.data));
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _changePhoto() async {
    final url =
        await ref.read(uploadServiceProvider).pickAndUpload(folder: "pets");
    if (url == null || _pet == null) return;
    final data = _pet!.toJson()..["imageUrl"] = url;
    try {
      await ref.read(dioProvider).put("/pets/${widget.petId}", data: data);
      ref.invalidate(petsProvider);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final p = _pet;
    if (p == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text("Could not load pet profile")));
    }
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                  onPressed: _changePhoto,
                  icon: const Icon(Icons.camera_alt_outlined)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
                p.imageUrl != null
                    ? Image.network(p.imageUrl!, fit: BoxFit.cover)
                    : Container(
                        color: AppColors.primaryDark,
                        child: const Icon(Icons.pets,
                            size: 100, color: Colors.white24)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 56,
                  right: 20,
                  left: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        _Chip(p.species),
                        if (p.breed != null && p.breed!.isNotEmpty)
                          _Chip(p.breed!),
                        _Chip(p.ageText),
                        if (p.weightKg != null) _Chip("${p.weightKg} kg"),
                      ]),
                    ],
                  ),
                ),
              ]),
            ),
            bottom: TabBar(
              controller: _tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              isScrollable: true,
              tabs: const [
                Tab(text: "Overview"),
                Tab(text: "Medical"),
                Tab(text: "Vaccines"),
                Tab(text: "Documents"),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tab,
          children: [
            _OverviewTab(pet: p),
            MedicalRecordsScreen(petId: p.id, petName: p.name),
            VaccinationsScreen(petId: p.id, petName: p.name),
            _DocumentsTab(petId: p.id),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white24, borderRadius: BorderRadius.circular(999)),
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 11)),
      );
}

class _OverviewTab extends StatelessWidget {
  final Pet pet;
  const _OverviewTab({required this.pet});
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ("Name", pet.name),
      ("Species", pet.species),
      if (pet.breed != null && pet.breed!.isNotEmpty) ("Breed", pet.breed!),
      ("Gender", pet.gender == "Male" ? "Male" : "Female"),
      if (pet.birthDate != null)
        (
          "Birth Date",
          "${pet.birthDate!.day}/${pet.birthDate!.month}/${pet.birthDate!.year}"
        ),
      ("Age", pet.ageText),
      if (pet.weightKg != null) ("Weight", "${pet.weightKg} kg"),
      if (pet.color != null && pet.color!.isNotEmpty) ("Color", pet.color!),
      ("Neutered", pet.isNeutered ? "Yes" : "No"),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Basic Information",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              ...rows.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      SizedBox(
                          width: 100,
                          child: Text(r.$1,
                              style: const TextStyle(
                                  color: AppColors.ink400, fontSize: 13))),
                      Expanded(
                          child:
                              Text(r.$2, style: const TextStyle(fontSize: 13))),
                    ]),
                  )),
            ],
          ),
        ),
        if (pet.allergies != null && pet.allergies!.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Note(Icons.warning_amber_rounded, AppColors.warning, "Allergies",
              pet.allergies!),
        ],
        if (pet.notes != null && pet.notes!.isNotEmpty) ...[
          const SizedBox(height: 14),
          _Note(Icons.notes, AppColors.info, "Notes", pet.notes!),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, body;
  const _Note(this.icon, this.color, this.title, this.body);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            border: Border.all(color: color.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ]),
      );
}

class _DocumentsTab extends ConsumerWidget {
  final String petId;
  const _DocumentsTab({required this.petId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(petDocumentsProvider(petId));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          final url = await ref
              .read(uploadServiceProvider)
              .pickAndUpload(folder: "pet_docs");
          if (url == null) return;
          try {
            await ref.read(dioProvider).post(
              "/medical/pets/$petId/documents",
              data: {
                "title": "Document",
                "fileUrl": url,
                "fileType": url.endsWith(".pdf") ? "pdf" : "image",
                "fileSizeBytes": 0,
              },
            );
            ref.invalidate(petDocumentsProvider(petId));
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(parseError(e))));
            }
          }
        },
        icon: const Icon(Icons.upload_file, color: Colors.white),
        label: const Text("Upload Document",
            style: TextStyle(color: Colors.white)),
      ),
      body: docs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => list.isEmpty
            ? const Center(
                child: Text("No documents yet",
                    style: TextStyle(color: AppColors.ink400)))
            : GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.screen),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final d = list[i];
                  final isImage = (d["fileType"] ?? "image") == "image";
                  return Container(
                    decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.card)),
                    clipBehavior: Clip.antiAlias,
                    child: Column(children: [
                      Expanded(
                        child: isImage
                            ? Image.network(d["fileUrl"],
                                fit: BoxFit.cover, width: double.infinity)
                            : const Center(
                                child: Icon(Icons.picture_as_pdf,
                                    size: 48, color: AppColors.error)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(d["title"] ?? "",
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
