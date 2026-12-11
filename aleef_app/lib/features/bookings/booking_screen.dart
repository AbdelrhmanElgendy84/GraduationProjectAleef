import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";

class BookingScreen extends ConsumerStatefulWidget {
  final Clinic clinic;
  const BookingScreen({super.key, required this.clinic});
  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  Map<String, dynamic>? _details;
  List<dynamic> _slots = [];
  String? _petId, _serviceId, _doctorId;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  DateTime? _slot;
  bool _loading = true, _saving = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dio = ref.read(dioProvider);
    final d = await dio.get("/clinics/${widget.clinic.id}");
    setState(() {
      _details = d.data;
      _loading = false;
    });
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    final dio = ref.read(dioProvider);
    final r = await dio.get(
      "/clinics/${widget.clinic.id}/slots",
      queryParameters: {"date": _date.toIso8601String()},
    );
    setState(() {
      _slots = r.data;
      _slot = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pets = ref.watch(petsProvider);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final services = (_details!["services"] as List?) ?? [];
    final doctors = (_details!["doctors"] as List?) ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(widget.clinic.name)),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: (_petId != null &&
                    _serviceId != null &&
                    _slot != null &&
                    !_saving)
                ? _submit
                : null,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("تأكيد الحجز"),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          const Text(
            "اختر الحيوان",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          pets.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text("$e"),
            data: (list) => Wrap(
              spacing: 8,
              children: list
                  .map(
                    (p) => ChoiceChip(
                      label: Text(p.name),
                      selected: _petId == p.id,
                      onSelected: (_) => setState(() => _petId = p.id),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "اختر الخدمة",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          RadioGroup<String>(
            groupValue: _serviceId,
            onChanged: (value) => setState(() => _serviceId = value),
            child: Column(
              children: services
                  .map(
                    (s) => RadioListTile<String>(
                      value: s["id"].toString(),
                      title: Text(s["nameAr"]),
                      subtitle: Text(
                        "${s["price"]} جنيه · ${s["durationMinutes"]} دقيقة",
                      ),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          if (doctors.isNotEmpty) ...[
            const Text(
              "اختر الطبيب (اختياري)",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: doctors
                  .map<Widget>(
                    (d) => ChoiceChip(
                      label: Text(d["fullName"]),
                      selected: _doctorId == d["id"].toString(),
                      onSelected: (_) =>
                          setState(() => _doctorId = d["id"].toString()),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
          const Text(
            "اختر اليوم",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 14,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = DateTime.now().add(Duration(days: i + 1));
                final sel = d.day == _date.day && d.month == _date.month;
                return GestureDetector(
                  onTap: () {
                    setState(() => _date = d);
                    _loadSlots();
                  },
                  child: Container(
                    width: 60,
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.surface,
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${d.day}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.white : AppColors.ink900,
                          ),
                        ),
                        Text(
                          [
                            "أح",
                            "سب",
                            "جم",
                            "خم",
                            "أر",
                            "ثل",
                            "إث"
                          ][d.weekday - 1],
                          style: TextStyle(
                            fontSize: 11,
                            color: sel ? Colors.white70 : AppColors.ink400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "اختر الوقت",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map<Widget>((s) {
              final avail = s["isAvailable"] == true;
              final dt = DateTime.parse(s["dateTime"]);
              final sel = _slot == dt;
              return GestureDetector(
                onTap: avail ? () => setState(() => _slot = dt) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.primary
                        : avail
                            ? AppColors.surface
                            : AppColors.background,
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s["time"],
                    style: TextStyle(
                      color: sel
                          ? Colors.white
                          : avail
                              ? AppColors.ink900
                              : AppColors.ink400,
                      decoration: avail ? null : TextDecoration.lineThrough,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref.read(dioProvider).post(
        "/bookings",
        data: {
          "petId": _petId,
          "clinicId": widget.clinic.id,
          "serviceId": _serviceId,
          "doctorId": _doctorId,
          "scheduledAt": _slot!.toIso8601String(),
        },
      );
      ref.invalidate(bookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم إنشاء الحجز بنجاح")));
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
}
