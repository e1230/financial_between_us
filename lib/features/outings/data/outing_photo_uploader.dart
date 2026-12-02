import '../../../core/data/cloudinary_image_uploader.dart';
import '../../balances/domain/movement_failure.dart';
import '../domain/group_outing.dart';

/// Uploads the photos of the outings.
abstract interface class OutingPhotoUploader {
  /// Uploads the image at [filePath] of an outing of [groupId]. Throws
  /// [MovementAttachmentFailure] when it cannot.
  Future<OutingPhoto> upload(String filePath, {required String groupId});
}

/// [OutingPhotoUploader] to Cloudinary, folder `fbu/outings/{groupId}`.
class CloudinaryOutingPhotoUploader implements OutingPhotoUploader {
  CloudinaryOutingPhotoUploader(this._uploader);

  final CloudinaryImageUploader _uploader;

  @override
  Future<OutingPhoto> upload(String filePath, {required String groupId}) async {
    try {
      final image = await _uploader.upload(
        filePath,
        folder: 'fbu/outings/$groupId',
      );
      return OutingPhoto(
        url: image.url,
        width: image.width,
        height: image.height,
        bytes: image.bytes,
      );
    } on ImageUploadException {
      throw const MovementAttachmentFailure();
    }
  }
}
