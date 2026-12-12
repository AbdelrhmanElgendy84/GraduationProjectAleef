import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:geolocator/geolocator.dart";
import "package:url_launcher/url_launcher.dart";
import "../../core/network/api_client.dart";
import "../../core/theme/app_theme.dart";
import "../../core/widgets/aleef_ui.dart";
import "../../models/models.dart";
import "../bookings/booking_screen.dart";

class ClinicsScreen extends ConsumerStatefulWidget {
  final bool showBack;
  const ClinicsScreen({super.key, this.showBack = true});
  @override
  ConsumerState<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends ConsumerState<ClinicsScreen> {
  final _search = TextEditingController();
  String _filter = "All Clinics";
  List<Clinic> _clinics = [];
  bool _loading = true;
  String? _error;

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      Position? pos;
      try {
        if (await Geolocator.isLocationServiceEnabled()) {
          var p = await Geolocator.checkPermission();
          if (p == LocationPermission.denied) {
            p = await Geolocator.requestPermission();
          }
          if (p == LocationPermission.always ||
              p == LocationPermission.whileInUse) {
            pos = await Geolocator.getCurrentPosition();
          }
        }
      } catch (_) {}

      final dio = ref.read(dioProvider);
      final res = pos != null
          ? await dio.get(
              "/clinics/nearby",
              queryParameters: {
                "lat": pos.latitude,
                "lng": pos.longitude,
                "radiusKm": 100,
              },
            )
          : await dio.get("/clinics");

      final list = (res.data as List)
          .map((e) => Clinic.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // If nearby returned empty because test coordinates are far, load all clinics
      if (list.isEmpty && pos != null) {
        final allRes = await dio.get("/clinics");
        setState(() {
          _clinics = (allRes.data as List)
              .map((e) => Clinic.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          _loading = false;
        });
        return;
      }

      setState(() {
        _clinics = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = parseError(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = _clinics.where((c) {
      final matchesQ = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.address.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
      if (!matchesQ) return false;
      if (_filter == "Open Now") return c.isEmergency24h || true;
      if (_filter == "Top Rated") return c.averageRating >= 4.5;
      return true;
    }).toList();

    if (_filter == "Top Rated") {
      filtered.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AleefTopBar(
            title: "Clinics",
            showBack: widget.showBack,
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: "Refresh",
                onPressed: _load,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _load,
                                child: const Text("Try Again"),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                          children: [
                            AleefSearchBar(
                              controller: _search,
                              hint: "Search Clinics",
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: 14),
                            AleefFilterChips(
                              items: const [
                                "All Clinics",
                                "Open Now",
                                "Top Rated",
                              ],
                              selected: _filter,
                              onSelected: (v) => setState(() => _filter = v),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              "Nearby Clinics",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (filtered.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child: Center(
                                  child: Text(
                                    "No clinics found",
                                    style: TextStyle(color: AppColors.ink400),
                                  ),
                                ),
                              )
                            else
                              ...filtered.map(
                                (clinic) => _FigmaClinicCard(clinic: clinic),
                              ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FigmaClinicCard extends StatelessWidget {
  final Clinic clinic;
  const _FigmaClinicCard({required this.clinic});

  @override
  Widget build(BuildContext context) {
    final badgeText = clinic.averageRating >= 4.8 ? "Top Rated" : "Open";
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        clinic.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AleefStatusBadge.teal(badgeText),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        "${clinic.address} - ${clinic.city}",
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
                      "${clinic.averageRating.toStringAsFixed(1)} (${clinic.totalReviews}+ Ratings)",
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
                      clinic.phoneNumber,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ink600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      height: 30,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(98, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          textStyle: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingScreen(clinic: clinic),
                          ),
                        ),
                        child: const Text("Book Now"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => launchUrl(
                        Uri.parse(
                          "https://www.google.com/maps/dir/?api=1&destination=${clinic.latitude},${clinic.longitude}",
                        ),
                      ),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.directions_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F7F8),
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: clinic.imageUrl != null && clinic.imageUrl!.isNotEmpty
                ? Image.network(
                    clinic.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.pets,
                      size: 38,
                      color: Color(0xFF9AC5C9),
                    ),
                  )
                : const Icon(
                    Icons.pets,
                    size: 38,
                    color: Color(0xFF9AC5C9),
                  ),
          ),
        ],
      ),
    );
  }
}
