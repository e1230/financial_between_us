import '../../../core/data/cloudinary_image_uploader.dart';
import '../../balances/domain/movement_failure.dart';
import '../domain/group_event.dart';

/// Uploads the photos of the events.
abstract interface class EventPhotoUploader {
  /// Uploads the image at [filePath] of an event of [groupId]. Throws
  /// [MovementAttachmentFailure] when it cannot.
  Future<EventPhoto> upload(String filePath, {required String groupId});
}

/// [EventPhotoUploader] to Cloudinary, folder `fbu/events/{groupId}`.
class CloudinaryEventPhotoUploader implements EventPhotoUploader {
  CloudinaryEventPhotoUploader(this._uploader);

  final CloudinaryImageUploader _uploader;

  @override
  Future<EventPhoto> upload(String filePath, {required String groupId}) async {
    try {
      final image = await _uploader.upload(
        filePath,
        folder: 'fbu/events/$groupId',
      );
      return EventPhoto(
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
