import 'package:flutter/services.dart';

/// The user did not allow the camera (now or before, with "Don't ask
/// again"), so the photo could not be taken.
final class CameraPermissionDenied implements Exception {
  const CameraPermissionDenied();

  @override
  String toString() => 'CameraPermissionDenied';
}

/// Code of the error image_picker throws when the camera permission, declared
/// in the manifest, is denied.
const String cameraAccessDeniedCode = 'camera_access_denied';

/// Whether [error] is image_picker's "camera permission denied".
bool isCameraAccessDenied(Object error) =>
    error is PlatformException && error.code == cameraAccessDeniedCode;

/// Runs [pick] and turns image_picker's denied permission into
/// [CameraPermissionDenied]. Other errors are rethrown as they are.
Future<T> guardCameraPermission<T>(Future<T> Function() pick) async {
  try {
    return await pick();
  } on PlatformException catch (error) {
    if (isCameraAccessDenied(error)) throw const CameraPermissionDenied();
    rethrow;
  }
}
