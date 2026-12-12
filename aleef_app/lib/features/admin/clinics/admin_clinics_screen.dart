import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../core/network/api_client.dart";
import "../../../core/theme/app_theme.dart";
import "../../../core/widgets/aleef_ui.dart";

class AdminClinicsScreen extends ConsumerStatefulWidget {
  const AdminClinicsScreen({super.key});
  @override
  ConsumerState<AdminClinicsScreen> createState() => _AdminClinicsScreenState();
}

class _AdminClinicsScreenState extends ConsumerState<AdminClinicsScreen> {
  List<dynamic> _clinics = [];
  bool _loading = true;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await ref.read(dioProvider).get("/admin/clinics");
      setState(() {
        _clinics = r.data as List;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _open([Map<String, dynamic>? clinic]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ClinicFormScreen(clinic: clinic)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = _clinics.where((c) {
      if (q.isEmpty) return true;
      return (c["name"] ?? "").toString().toLowerCase().contains(q) ||
          (c["city"] ?? "").toString().toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _open(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          AleefTopBar(
            title: "Manage Clinics",
            showBack: false,
            actions: [
              IconButton(
                onPressed: _load,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: AleefSearchBar(
              controller: _search,
              hint: "Search clinics...",
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 88),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final c = filtered[i] as Map<String, dynamic>;
                        final active = c["isActive"] == true;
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLite,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.local_hospital,
                                    color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            c["name"] ?? "",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        active
                                            ? AleefStatusBadge.teal("Active")
                                            : AleefStatusBadge.amber("Paused"),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "${c["city"]} · ${c["bookingsCount"]} bookings · ${c["doctorsCount"]} doctors",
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
                                      "/admin/clinics/${c["id"]}/toggle");
                                  _load();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.primary),
                                onPressed: () => _open(c),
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

class ClinicFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? clinic;
  const ClinicFormScreen({super.key, this.clinic});
  @override
  ConsumerState<ClinicFormScreen> createState() => _ClinicFormScreenState();
}

class _ClinicFormScreenState extends ConsumerState<ClinicFormScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _open = TextEditingController(text: "09:00");
  final _close = TextEditingController(text: "21:00");
  int _slot = 30;
  bool _emergency = false, _home = false, _saving = false;
  bool get _isEdit => widget.clinic != null;

  @override
  void initState() {
    super.initState();
    final c = widget.clinic;
    if (c != null) {
      _name.text = c["name"] ?? "";
      _address.text = c["address"] ?? "";
      _city.text = c["city"] ?? "";
      _phone.text = c["phoneNumber"] ?? "";
      _lat.text = "${c["latitude"] ?? ""}";
      _lng.text = "${c["longitude"] ?? ""}";
      _emergency = c["isEmergency24h"] == true;
      _home = c["hasHomeVisit"] == true;
    }
  }

  Future<void> _submit() async {
    final lat = double.tryParse(_lat.text);
    final lng = double.tryParse(_lng.text);
    if (_name.text.trim().isEmpty || lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter a valid name and coordinates")));
      return;
    }
    setState(() => _saving = true);
    final data = {
      "name": _name.text.trim(),
      "address": _address.text.trim(),
      "city": _city.text.trim(),
      "phoneNumber": _phone.text.trim(),
      "latitude": lat,
      "longitude": lng,
      "openTime": "${_open.text.trim()}:00",
      "closeTime": "${_close.text.trim()}:00",
      "slotDurationMinutes": _slot,
      "isEmergency24h": _emergency,
      "hasHomeVisit": _home,
      "isActive": true,
    };
    try {
      final dio = ref.read(dioProvider);
      if (_isEdit) {
        await dio.put("/admin/clinics/${widget.clinic!["id"]}", data: data);
      } else {
        await dio.post("/admin/clinics", data: data);
      }
      if (mounted) Navigator.pop(context);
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
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            AleefTopBar(
              title: _isEdit ? "Edit Clinic" : "Add Clinic",
              showBack: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  AleefLabeledField(label: "Clinic Name", controller: _name),
                  const SizedBox(height: 12),
                  AleefLabeledField(label: "Address", controller: _address),
                  const SizedBox(height: 12),
                  AleefLabeledField(label: "City", controller: _city),
                  const SizedBox(height: 12),
                  AleefLabeledField(
                    label: "Phone Number",
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: AleefLabeledField(
                        label: "Latitude",
                        controller: _lat,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AleefLabeledField(
                        label: "Longitude",
                        controller: _lng,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: AleefLabeledField(
                          label: "Opens (HH:mm)", controller: _open),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AleefLabeledField(
                          label: "Closes (HH:mm)", controller: _close),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  AleefLabeledDropdown<int>(
                    label: "Appointment Duration",
                    value: _slot,
                    hint: "Select duration",
                    items: [15, 20, 30, 45, 60]
                        .map((d) =>
                            DropdownMenuItem(value: d, child: Text("$d min")))
                        .toList(),
                    onChanged: (v) => setState(() => _slot = v!),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: _emergency,
                    onChanged: (v) => setState(() => _emergency = v),
                    title: const Text("24h Emergency"),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _home,
                    onChanged: (v) => setState(() => _home = v),
                    title: const Text("Home Visit"),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(_isEdit ? "Save Changes" : "Add Clinic"),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
