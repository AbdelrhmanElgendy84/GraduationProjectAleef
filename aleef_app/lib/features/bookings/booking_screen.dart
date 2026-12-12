import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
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
  DateTime? _date;
  DateTime? _slot;
  String? _slotLabel;
  bool _loading = true, _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(dioProvider);
      final d = await dio.get("/clinics/${widget.clinic.id}");
      setState(() {
        _details = Map<String, dynamic>.from(d.data);
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadSlots(DateTime date) async {
    try {
      final dio = ref.read(dioProvider);
      final r = await dio.get(
        "/clinics/${widget.clinic.id}/slots",
        queryParameters: {"date": date.toIso8601String()},
      );
      setState(() {
        _slots = r.data as List;
        _slot = null;
        _slotLabel = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(parseError(e))));
      }
    }
  }

  String _fmtDate(DateTime d) =>
      "${d.day.toString().padLeft(2, "0")}/${d.month.toString().padLeft(2, "0")}/${d.year}";

  Future<void> _pickDate() async {
    final picked = await showAleefCalendarDialog(
      context,
      initialDate: _date ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _date = picked);
      await _loadSlots(picked);
    }
  }

  Future<void> _pickTime() async {
    if (_date == null) {
      await _pickDate();
      if (_date == null) return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "Select Available Time",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            if (_slots.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    "No slots returned for this date.",
                    style: TextStyle(color: AppColors.ink400),
                  ),
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _slots.map<Widget>((s) {
                      final avail = s["isAvailable"] == true;
                      final dt = DateTime.parse(s["dateTime"]);
                      final sel = _slot == dt;
                      return InkWell(
                        onTap: avail
                            ? () {
                                setState(() {
                                  _slot = dt;
                                  _slotLabel = s["time"]?.toString();
                                });
                                Navigator.pop(ctx);
                              }
                            : null,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary
                                : avail
                                    ? Colors.white
                                    : AppColors.searchFill,
                            border: Border.all(
                              color:
                                  avail ? AppColors.primary : AppColors.border,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            s["time"] ?? "",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: sel
                                  ? Colors.white
                                  : avail
                                      ? AppColors.ink900
                                      : AppColors.ink400,
                              decoration:
                                  avail ? null : TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_petId == null || _serviceId == null || _slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select service, pet, date, and time."),
        ),
      );
      return;
    }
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
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AleefSuccessDialog(
          title: "Appointment Booked!",
          subtitle:
              "Your visit at ${widget.clinic.name} on ${_fmtDate(_date!)} at $_slotLabel is confirmed.",
          primaryLabel: "Done",
          onPrimary: () {
            Navigator.pop(ctx);
            Navigator.pop(context);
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
    final petList = petsAsync.valueOrNull ?? const <Pet>[];
    if (_petId == null && petList.isNotEmpty) {
      _petId = petList.first.id;
    }
    final services = (_details?["services"] as List?) ?? [];
    final doctors = (_details?["doctors"] as List?) ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AleefTopBar(title: "Appointment Booking", showBack: true),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: AppColors.primary, width: 1.15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.clinic.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink900,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_outlined,
                                          size: 16, color: AppColors.primary),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          "${widget.clinic.address} - ${widget.clinic.city}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.ink600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          size: 16, color: AppColors.star),
                                      const SizedBox(width: 5),
                                      Text(
                                        "${widget.clinic.averageRating.toStringAsFixed(1)} (${widget.clinic.totalReviews}+ Ratings)",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.ink600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const Icon(Icons.call_outlined,
                                          size: 15, color: AppColors.primary),
                                      const SizedBox(width: 5),
                                      Text(
                                        widget.clinic.phoneNumber,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.ink600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F7F8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.pets,
                                size: 36,
                                color: Color(0xFF9AC5C9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      AleefLabeledDropdown<String>(
                        label: "Select Service",
                        value: _serviceId,
                        hint: "Select service",
                        items: services
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s["id"].toString(),
                                child: Text(
                                  "${s["nameEn"] ?? s["nameAr"]} (${s["price"]} EGP)",
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _serviceId = v),
                      ),
                      const SizedBox(height: 16),
                      AleefLabeledDropdown<String>(
                        label: "Pet Type",
                        value: _petId,
                        hint: "Select pet type",
                        items: petList
                            .map(
                              (p) => DropdownMenuItem<String>(
                                value: p.id,
                                child: Text("${p.name} (${p.species})"),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _petId = v),
                      ),
                      if (doctors.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        AleefLabeledDropdown<String>(
                          label: "Doctor (Optional)",
                          value: _doctorId,
                          hint: "Any available veterinarian",
                          items: doctors
                              .map(
                                (d) => DropdownMenuItem<String>(
                                  value: d["id"].toString(),
                                  child: Text(
                                    "${d["fullName"]} · ${d["specialization"]}",
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _doctorId = v),
                        ),
                      ],
                      const SizedBox(height: 16),
                      AleefLabeledPickerField(
                        label: "Select Date",
                        text: _date == null ? "DD/MM/YYYY" : _fmtDate(_date!),
                        isPlaceholder: _date == null,
                        icon: Icons.calendar_today_outlined,
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 16),
                      AleefLabeledPickerField(
                        label: "Select Time",
                        text: _slotLabel ?? "--:--",
                        isPlaceholder: _slotLabel == null,
                        icon: Icons.access_time,
                        onTap: _pickTime,
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text("Book Now"),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
