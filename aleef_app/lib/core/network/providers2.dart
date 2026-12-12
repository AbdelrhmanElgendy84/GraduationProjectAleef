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
// -------- Reviews --------
final recentReviewsProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/reviews/recent");
  return r.data as List;
});
// -------- Pharmacy & Cart --------
class MedicineItem {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String? description;
  final double price;
  final int stockQuantity;
  final bool inStock;
  final String? imageUrl;

  const MedicineItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    this.description,
    required this.price,
    required this.stockQuantity,
    required this.inStock,
    this.imageUrl,
  });

  factory MedicineItem.fromJson(Map<String, dynamic> j) => MedicineItem(
        id: j["id"].toString(),
        name: j["name"] ?? "",
        subtitle: j["subtitle"] ?? "",
        category: j["category"] ?? "Antibiotics",
        description: j["description"],
        price: (j["price"] as num?)?.toDouble() ?? 0,
        stockQuantity: j["stockQuantity"] ?? 0,
        inStock: j["inStock"] ?? ((j["stockQuantity"] ?? 0) > 0),
        imageUrl: j["imageUrl"],
      );
}

class CartEntry {
  final MedicineItem medicine;
  final int quantity;
  const CartEntry({required this.medicine, required this.quantity});
  double get lineTotal => medicine.price * quantity;
}

class CartNotifier extends StateNotifier<List<CartEntry>> {
  CartNotifier() : super(const []);

  void add(MedicineItem med) {
    final idx = state.indexWhere((e) => e.medicine.id == med.id);
    if (idx == -1) {
      state = [...state, CartEntry(medicine: med, quantity: 1)];
    } else {
      final updated = [...state];
      updated[idx] =
          CartEntry(medicine: med, quantity: updated[idx].quantity + 1);
      state = updated;
    }
  }

  void increment(String medicineId) {
    state = [
      for (final e in state)
        if (e.medicine.id == medicineId)
          CartEntry(medicine: e.medicine, quantity: e.quantity + 1)
        else
          e,
    ];
  }

  void decrement(String medicineId) {
    state = [
      for (final e in state)
        if (e.medicine.id == medicineId && e.quantity > 1)
          CartEntry(medicine: e.medicine, quantity: e.quantity - 1)
        else if (e.medicine.id != medicineId)
          e,
    ];
  }

  void clear() => state = const [];
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartEntry>>((ref) => CartNotifier());

final medicinesProvider =
    FutureProvider.autoDispose<List<MedicineItem>>((ref) async {
  final r = await ref.read(dioProvider).get("/pharmacy/medicines");
  return (r.data as List)
      .map((e) => MedicineItem.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

final adminPharmacyMedicinesProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/pharmacy/medicines");
  return r.data as List;
});

final adminPharmacyOrdersProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/pharmacy/orders");
  return r.data as List;
});

