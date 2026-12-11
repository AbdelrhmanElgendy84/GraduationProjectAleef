import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../network/api_client.dart";

/// Placeholder until firebase_messaging is configured.
/// Replace devToken with FirebaseMessaging.instance.getToken().
class PushService {
  final Dio _dio;
  PushService(this._dio);
  static const devToken = "dev-placeholder-token";
  Future<void> registerDevice() async {
    try {
      await _dio.post("/devices/register",
          data: {"token": devToken, "platform": "android"});
    } catch (e) {
      debugPrint("[Push] register failed: $e");
    }
  }

  Future<void> unregisterDevice() async {
    try {
      await _dio
          .delete("/devices/unregister", queryParameters: {"token": devToken});
    } catch (_) {}
  }
}

final pushServiceProvider =
    Provider<PushService>((ref) => PushService(ref.read(dioProvider)));
