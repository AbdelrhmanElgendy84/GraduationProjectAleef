import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../core/network/api_client.dart";
import "../../../core/theme/app_theme.dart";

class AdminClinicsScreen extends ConsumerStatefulWidget {
  const AdminClinicsScreen({super.key});
  @override
  ConsumerState<AdminClinicsScreen> createState() => _AdminClinicsScreenState();
}

class _AdminClinicsScreenState extends ConsumerState<AdminClinicsScreen> {
  List<dynamic> _clinics = [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text("Manage Clinics")),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primary,
          onPressed: () => _open(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  itemCount: _clinics.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final c = _clinics[i] as Map<String, dynamic>;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: AppColors.primaryLite,
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.local_hospital,
                              color: AppColors.primary, size: 22),
                        ),
                        title: Text(c["name"],
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${c["city"]} · "
                            "${c["bookingsCount"]} bookings · "
                            "${c["doctorsCount"]} doctors"),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          Switch(
                            value: c["isActive"] == true,
                            activeThumbColor: AppColors.primary,
                            onChanged: (_) async {
                              await ref
                                  .read(dioProvider)
                                  .patch("/admin/clinics/${c["id"]}/toggle");
                              _load();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                color: AppColors.ink400),
                            onPressed: () => _open(c),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
              ),
      );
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

  Widget _f(TextEditingController c, String hint,
          [TextInputType t = TextInputType.text]) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
            controller: c,
            keyboardType: t,
            decoration: InputDecoration(hintText: hint)),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_isEdit ? "Edit Clinic" : "Add Clinic")),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            _f(_name, "Clinic Name"),
            _f(_address, "Address"),
            _f(_city, "City"),
            _f(_phone, "Phone Number", TextInputType.phone),
            Row(children: [
              Expanded(child: _f(_lat, "Latitude", TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: _f(_lng, "Longitude", TextInputType.number)),
            ]),
            Row(children: [
              Expanded(child: _f(_open, "Opens (HH:mm)")),
              const SizedBox(width: 10),
              Expanded(child: _f(_close, "Closes (HH:mm)")),
            ]),
            DropdownButtonFormField<int>(
              initialValue: _slot,
              decoration:
                  const InputDecoration(labelText: "Appointment Duration"),
              items: [15, 20, 30, 45, 60]
                  .map((d) => DropdownMenuItem(value: d, child: Text("$d min")))
                  .toList(),
              onChanged: (v) => setState(() => _slot = v!),
            ),
            SwitchListTile(
              value: _emergency,
              onChanged: (v) => setState(() => _emergency = v),
              title: const Text("24h Emergency"),
              activeThumbColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
            SwitchListTile(
              value: _home,
              onChanged: (v) => setState(() => _home = v),
              title: const Text("Home Visit"),
              activeThumbColor: AppColors.primary,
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
      );
}
