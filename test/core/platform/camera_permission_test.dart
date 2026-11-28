import 'package:financial_between_us/core/platform/camera_permission.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a denied camera becomes CameraPermissionDenied', () {
    expect(
      guardCameraPermission<void>(
        () => throw PlatformException(code: cameraAccessDeniedCode),
      ),
      throwsA(isA<CameraPermissionDenied>()),
    );
  });

  test('other errors and results pass through', () async {
    expect(await guardCameraPermission(() async => 'photo'), 'photo');
    expect(
      guardCameraPermission<void>(
        () => throw PlatformException(code: 'no_available_camera'),
      ),
      throwsA(isA<PlatformException>()),
    );
  });
}
