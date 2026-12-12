import "package:dio/dio.dart";
import "package:flutter/foundation.dart"
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";

/// Override for deployment with:
/// flutter build web --dart-define=API_BASE_URL=https://api.example.com/api
const _configuredApiBaseUrl = String.fromEnvironment("API_BASE_URL");

/// Change this to your machine IP when testing on a real phone.
/// Android emulator uses 10.0.2.2 to reach the host machine.
String get kBaseUrl {
  if (_configuredApiBaseUrl.isNotEmpty) return _configuredApiBaseUrl;
  if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
    return "http://192.168.1.14:5000/api";
  }
  return "http://10.0.2.2:5000/api";
}

const storage = FlutterSecureStorage();
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: kBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {"Content-Type": "application/json"},
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: "token");
        if (token != null) options.headers["Authorization"] = "Bearer $token";
        handler.next(options);
      },
      onError: (e, handler) async {
        if (e.response?.statusCode == 401) {
          await storage.deleteAll();
        }
        handler.next(e);
      },
    ),
  );
  return dio;
});

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

String parseError(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data["message"] != null) {
      return data["message"].toString();
    }
    if (e.type == DioExceptionType.connectionError) {
      return "Could not connect to the server. Please check your connection.";
    }
    return "Something went wrong. Please try again.";
  }
  return "An unexpected error occurred.";
}
