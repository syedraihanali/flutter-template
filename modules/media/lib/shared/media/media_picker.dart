import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/core.dart';

/// Photos and files from the phone. Every method returns null or an empty list
/// when the user closed the picker, and throws a [Failure] when it did not
/// work.
///
/// The result is a path, ready for `ApiClient.upload` and `AppImage`:
///
/// ```dart
/// final path = await ref.read(mediaPickerProvider).photo();
/// if (path != null) {
///   await api.upload('/me/photo', files: [UploadFile('photo', path)]);
/// }
/// ```
///
/// The file is a copy that the phone deletes some day. Move it into the folder
/// of the app when it has to stay.
abstract interface class MediaPicker {
  /// Made smaller, at most [maxSize] pixels on each side.
  Future<String?> photo({bool fromCamera = false, double maxSize = 1600});
  Future<List<String>> photos({int max = 10, double maxSize = 1600});
  Future<String?> video({bool fromCamera = false, Duration? maxLength});

  /// Without [extensions] every kind of file, otherwise such as `['pdf']`.
  Future<String?> file({List<String> extensions = const []});

  /// Android may close the app while the camera is open. Ask for the photo in
  /// `initState` of the page that takes photos.
  Future<String?> lostPhoto();
}

final mediaPickerProvider = Provider<MediaPicker>(
  (ref) => const DeviceMediaPicker(),
);

final class DeviceMediaPicker implements MediaPicker {
  const DeviceMediaPicker();

  static final ImagePicker _picker = ImagePicker();
  static const int _quality = 85;

  static ImageSource _source({required bool fromCamera}) =>
      fromCamera ? ImageSource.camera : ImageSource.gallery;

  @override
  Future<String?> photo({
    bool fromCamera = false,
    double maxSize = 1600,
  }) async {
    final photo = await _run(
      () => _picker.pickImage(
        source: _source(fromCamera: fromCamera),
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: _quality,
        // True would ask for access to the whole library.
        requestFullMetadata: false,
      ),
    );
    return photo?.path;
  }

  @override
  Future<List<String>> photos({int max = 10, double maxSize = 1600}) async {
    final photos = await _run(
      () => _picker.pickMultiImage(
        limit: max,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: _quality,
        requestFullMetadata: false,
      ),
    );
    // Old phones do not know the limit.
    return [for (final photo in photos.take(max)) photo.path];
  }

  @override
  Future<String?> video({bool fromCamera = false, Duration? maxLength}) async {
    final video = await _run(
      () => _picker.pickVideo(
        source: _source(fromCamera: fromCamera),
        maxDuration: maxLength,
      ),
    );
    return video?.path;
  }

  @override
  Future<String?> file({List<String> extensions = const []}) async {
    final file = await _run(
      () => FilePicker.pickFile(
        type: extensions.isEmpty ? FileType.any : FileType.custom,
        allowedExtensions: extensions.isEmpty ? null : extensions,
      ),
    );
    return file?.path;
  }

  @override
  Future<String?> lostPhoto() async {
    try {
      final lost = await _picker.retrieveLostData();
      return lost.files?.firstOrNull?.path;
    } on UnimplementedError {
      return null; // only Android has this
    }
  }

  static Future<T> _run<T>(Future<T> Function() pick) async {
    try {
      return await pick();
    } on PlatformException catch (error) {
      final isDenied = error.code.contains('access_denied');
      throw Failure(
        isDenied ? FailureType.permission : FailureType.storage,
        cause: error,
      );
    }
  }
}
