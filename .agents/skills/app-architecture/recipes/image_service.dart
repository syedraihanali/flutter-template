import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../common_widgets/custom_toast.dart';

/// One photo from the gallery or the camera. Setup and store rules:
/// recipes/README.md.
///
/// The gallery uses the photo picker of the system: the app sees only the
/// photo the user picks, so no permission is asked.
///
/// ```dart
/// final XFile? photo = await ImageService.pick(ImageSource.gallery);
/// if (photo == null) return; // cancelled, or the reason was already shown
/// final FormData data = FormData.fromMap(
///     {"photo": await MultipartFile.fromFile(photo.path, filename: photo.name)});
/// ```
final class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  /// Made smaller for the upload: at most [maxSize] pixels per side.
  static Future<XFile?> pick(ImageSource source, {double maxSize = 1600}) async {
    try {
      return await _picker.pickImage(
        source: source,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: 85,
        requestFullMetadata: false, // true would ask for the whole library
      );
    } on PlatformException catch (error) {
      log("ImageService: $error");
      customToastMessage(
        "Photo",
        error.code.startsWith('camera_access')
            ? "The camera is not available. You can choose a photo instead."
            : "This photo could not be opened.",
      );
      return null;
    }
  }

  /// Android may close the app while the camera is open. Call this in
  /// initState of the screen that picks photos to get the photo back.
  static Future<XFile?> lost() async {
    try {
      final LostDataResponse response = await _picker.retrieveLostData();
      return response.files?.firstOrNull;
    } on UnimplementedError {
      return null; // only Android has this
    }
  }
}
