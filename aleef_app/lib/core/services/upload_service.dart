import "dart:io";
import "package:dio/dio.dart";
import "package:image_picker/image_picker.dart";
import "package:path/path.dart" as p;

class UploadService {
  final Dio _dio;
  UploadService(this._dio);

  /// Picks an image, uploads it and returns the public URL.
  Future<String?> pickAndUpload({
    required String folder,
    ImageSource source = ImageSource.gallery,
  }) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1400,
    );
    if (file == null) return null;
    return uploadFile(File(file.path), folder: folder);
  }

  Future<String> uploadFile(File file, {required String folder}) async {
    final form = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        file.path,
        filename: p.basename(file.path),
      ),
    });
    final res = await _dio.post(
      "/uploads",
      data: form,
      queryParameters: {"folder": folder},
      options: Options(contentType: "multipart/form-data"),
    );
    return res.data["url"] as String;
  }
}
