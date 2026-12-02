import '../../../core/data/cloudinary_image_uploader.dart';
import '../../balances/domain/movement_failure.dart';
import '../domain/group_outing.dart';

/// Uploads the photos of the outings and of the events.
abstract interface class OutingPhotoUploader {
  /// Uploads the image at [filePath] of an outing or event of [groupId]. Throws
  /// [MovementAttachmentFailure] when it cannot.
  Future<OutingPhoto> upload(String filePath, {required String groupId});
}

/// [OutingPhotoUploader] to Cloudinary, into the folder [folderOf] says for
/// each group (`fbu/outings/{groupId}` for outings, `fbu/events/{groupId}`
/// for events).
class CloudinaryOutingPhotoUploader implements OutingPhotoUploader {
  CloudinaryOutingPhotoUploader(this._uploader, {required this.folderOf});

  final CloudinaryImageUploader _uploader;

  /// The Cloudinary folder of the photos of [groupId].
  final String Function(String groupId) folderOf;

  @override
  Future<OutingPhoto> upload(String filePath, {required String groupId}) async {
    try {
      final image = await _uploader.upload(filePath, folder: folderOf(groupId));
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
