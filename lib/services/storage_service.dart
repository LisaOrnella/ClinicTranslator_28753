import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';

/// Uploads profile pictures to Cloudinary (free plan, no Firebase Blaze plan
/// needed). The image URL is then saved in the user's Firestore profile.
///
/// Uses an **unsigned upload preset**: the app only knows the cloud name and
/// the preset name, which are not secrets. The Cloudinary API secret is never
/// put in the app. The preset itself limits what can be uploaded (images only,
/// size, folder) — see docs/SETUP_GUIDE.md.
class StorageService {
  StorageService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const int maxBytes = 5 * 1024 * 1024;

  bool get isConfigured =>
      AppConfig.cloudinaryCloudName.isNotEmpty && AppConfig.cloudinaryUploadPreset.isNotEmpty;

  /// Uploads [bytes] and returns the secure (https) image URL.
  /// [onProgress] receives 0..1 (Cloudinary's simple upload reports start and end).
  Future<String> uploadProfileImage(
    String uid,
    Uint8List bytes, {
    String contentType = 'image/jpeg',
    void Function(double progress)? onProgress,
  }) async {
    if (bytes.lengthInBytes > maxBytes) throw const FileTooLargeException();
    if (!isConfigured) {
      throw const ImageUploadException(
        'Picture upload is not set up yet: add your Cloudinary cloud name and upload preset in '
        'lib/core/config/app_config.dart.',
      );
    }

    onProgress?.call(0.15);
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = 'clinic_translator/profile_images'
      ..fields['tags'] = 'profile,$uid'
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'avatar.${_extension(contentType)}'));

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 60)),
      );
    } catch (_) {
      throw const ImageUploadException('The picture could not be uploaded. Check your internet connection.');
    }

    final body = _decode(response.body);
    if (response.statusCode != 200) {
      final message = (body['error'] as Map?)?['message'] as String?;
      throw ImageUploadException(
        message == null ? 'Upload failed (${response.statusCode}).' : 'Upload failed: $message',
      );
    }
    final url = body['secure_url'] as String?;
    if (url == null) throw const ImageUploadException('Upload failed: no image URL returned.');
    onProgress?.call(1);
    return url;
  }

  /// Removing a picture clears the URL in Firestore (see ProfileProvider).
  /// Deleting the file on Cloudinary needs the API secret, which must never be
  /// in the app; old pictures can be removed in the Cloudinary console.
  Future<void> deleteProfileImage(String uid) async {}

  static Map<String, dynamic> _decode(String raw) {
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return const {};
    }
  }

  static String _extension(String contentType) => switch (contentType) {
        'image/png' => 'png',
        'image/webp' => 'webp',
        'image/gif' => 'gif',
        _ => 'jpg',
      };
}

class FileTooLargeException implements Exception {
  const FileTooLargeException();

  @override
  String toString() => 'The image is larger than 5 MB. Choose a smaller picture.';
}

class ImageUploadException implements Exception {
  const ImageUploadException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// A picked image held in memory, with its MIME type.
class PickedImage {
  const PickedImage(this.bytes, this.contentType);
  final Uint8List bytes;
  final String contentType;

  /// Guesses the MIME type from the file name returned by the picker.
  static String contentTypeFor(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    if (n.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
