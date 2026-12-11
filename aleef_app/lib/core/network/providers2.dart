import "package:flutter_riverpod/flutter_riverpod.dart";
import "api_client.dart";
import "../services/upload_service.dart";

final uploadServiceProvider =
    Provider<UploadService>((ref) => UploadService(ref.read(dioProvider)));
// -------- Notifications --------
final notificationsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/notifications");
  return Map<String, dynamic>.from(r.data);
});
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final r = await ref.read(dioProvider).get("/notifications/unread-count");
  return r.data["count"] as int;
});
// -------- Medical --------
final medicalRecordsProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String>((ref, petId) async {
  final r = await ref.read(dioProvider).get("/medical/pets/$petId/records");
  return r.data as List;
});
final petDocumentsProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String>((ref, petId) async {
  final r = await ref.read(dioProvider).get("/medical/pets/$petId/documents");
  return r.data as List;
});
// -------- Vaccinations --------
final vaccinationCardProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, petId) async {
  final r = await ref.read(dioProvider).get("/vaccinations/pets/$petId");
  return Map<String, dynamic>.from(r.data);
});
final upcomingVaccinesProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/vaccinations/upcoming");
  return r.data as List;
});
// -------- Booking details --------
final bookingDetailsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) async {
  final r = await ref.read(dioProvider).get("/bookings/$id");
  return Map<String, dynamic>.from(r.data);
});
// -------- Admin reports --------
final reportDailyProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref
      .read(dioProvider)
      .get("/admin/reports/daily", queryParameters: {"days": 14});
  return r.data as List;
});
final reportServicesProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/reports/services");
  return r.data as List;
});
final reportAiUrgencyProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/reports/ai-urgency");
  return Map<String, dynamic>.from(r.data);
});
final reportSpeciesProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/reports/species");
  return r.data as List;
});
