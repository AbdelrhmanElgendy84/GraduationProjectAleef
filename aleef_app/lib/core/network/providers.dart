import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../core/network/api_client.dart";
import "../../models/models.dart";

class AuthState {
  final AppUser? user;
  final bool loading;
  final String? error;
  const AuthState({this.user, this.loading = false, this.error});
  bool get isLoggedIn => user != null;
  AuthState copyWith({AppUser? user, bool? loading, String? error}) =>
      AuthState(
        user: user ?? this.user,
        loading: loading ?? this.loading,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Dio _dio;
  AuthNotifier(this._dio) : super(const AuthState());
  Future<void> restore() async {
    final token = await storage.read(key: "token");
    if (token == null) return;
    try {
      final r = await _dio.get("/auth/me");
      state = state.copyWith(user: AppUser.fromJson(r.data));
    } catch (_) {
      await storage.deleteAll();
    }
  }

  Future<bool> login(String emailOrPhone, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final r = await _dio.post(
        "/auth/login",
        data: {"emailOrPhone": emailOrPhone, "password": password},
      );
      await storage.write(key: "token", value: r.data["token"]);
      state = AuthState(user: AppUser.fromJson(r.data["user"]));
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: parseError(e));
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? city,
    double? lat,
    double? lng,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final r = await _dio.post(
        "/auth/register",
        data: {
          "fullName": fullName,
          "email": email,
          "phoneNumber": phone,
          "password": password,
          "city": city,
          "latitude": lat,
          "longitude": lng,
        },
      );
      await storage.write(key: "token", value: r.data["token"]);
      state = AuthState(user: AppUser.fromJson(r.data["user"]));
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: parseError(e));
      return false;
    }
  }

  Future<void> logout() async {
    await storage.deleteAll();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(dioProvider)),
);
final petsProvider = FutureProvider.autoDispose<List<Pet>>((ref) async {
  final r = await ref.read(dioProvider).get("/pets");
  return (r.data as List).map((e) => Pet.fromJson(e)).toList();
});
final bookingsProvider = FutureProvider.autoDispose
    .family<List<Booking>, String?>((ref, status) async {
  final r = await ref.read(dioProvider).get(
    "/bookings",
    queryParameters: {if (status != null) "status": status},
  );
  return (r.data as List).map((e) => Booking.fromJson(e)).toList();
});
final nearbyClinicsProvider = FutureProvider.autoDispose
    .family<List<Clinic>, (double, double)>((ref, coords) async {
  final r = await ref.read(dioProvider).get(
    "/clinics/nearby",
    queryParameters: {
      "lat": coords.$1,
      "lng": coords.$2,
      "radiusKm": 50,
    },
  );
  return (r.data as List).map((e) => Clinic.fromJson(e)).toList();
});
final firstAidProvider = FutureProvider<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/ai/first-aid");
  return r.data as List;
});
final adminDashboardProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final r = await ref.read(dioProvider).get("/admin/dashboard");
  return Map<String, dynamic>.from(r.data);
});
final adminUsersProvider = FutureProvider<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/users");
  return r.data["users"] as List;
});
final adminBookingsProvider = FutureProvider<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/bookings");
  return r.data["items"] as List;
});
final adminAiProvider = FutureProvider<List<dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get("/admin/ai-conversations");
  return r.data["items"] as List;
});
