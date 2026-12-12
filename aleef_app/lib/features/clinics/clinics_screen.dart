import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:geolocator/geolocator.dart";
import "package:url_launcher/url_launcher.dart";
import "../../core/network/providers.dart";
import "../../core/theme/app_theme.dart";
import "../../models/models.dart";
import "../bookings/booking_screen.dart";

class ClinicsScreen extends ConsumerStatefulWidget {
  const ClinicsScreen({super.key});
  @override
  ConsumerState<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends ConsumerState<ClinicsScreen> {
  Position? _pos;
  String? _error;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        setState(() {
          _error = "Please enable location services on your device";
          _loading = false;
        });
        return;
      }
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.deniedForever) {
        setState(() {
          _error = "Location permission is required to show nearby clinics";
          _loading = false;
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _pos = pos;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Unable to determine your location";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Nearby Clinics")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_off,
                  size: 64,
                  color: AppColors.ink400,
                ),
                const SizedBox(height: 16),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _locate,
                  child: const Text("Try Again"),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final clinics = ref.watch(
      nearbyClinicsProvider((_pos!.latitude, _pos!.longitude)),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Clinics"),
        actions: [
          IconButton(onPressed: _locate, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: clinics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("$e")),
        data: (list) => list.isEmpty
            ? const Center(child: Text("No clinics found in this area"))
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screen),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _ClinicCard(clinic: list[i]),
              ),
      ),
    );
  }
}

class _ClinicCard extends StatelessWidget {
  final Clinic clinic;
  const _ClinicCard({required this.clinic});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLite,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_hospital,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clinic.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          clinic.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.ink600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (clinic.distanceKm != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        "${clinic.distanceKm} km",
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.star, size: 16, color: AppColors.warning),
                  const SizedBox(width: 4),
                  Text(
                    "${clinic.averageRating}",
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    " (${clinic.totalReviews})",
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.ink400),
                  ),
                  const SizedBox(width: 12),
                  if (clinic.isEmergency24h)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        "24h Emergency",
                        style: TextStyle(fontSize: 10, color: AppColors.error),
                      ),
                    ),
                  if (clinic.hasHomeVisit) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        "Home Visit",
                        style: TextStyle(fontSize: 10, color: AppColors.info),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(
                        Uri.parse(
                          "https://www.google.com/maps/dir/?api=1&destination="
                          "${clinic.latitude},${clinic.longitude}",
                        ),
                      ),
                      icon: const Icon(Icons.directions, size: 18),
                      label: const Text("Directions"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(clinic: clinic),
                        ),
                      ),
                      child: const Text("Book"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
