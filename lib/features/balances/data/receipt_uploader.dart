import '../../../core/data/cloudinary_image_uploader.dart';
import '../domain/ledger_movement.dart';
import '../domain/movement_failure.dart';

/// Uploads the image attached to a movement.
abstract interface class ReceiptUploader {
  /// Uploads the image at [filePath] of a movement of [groupId]. Throws
  /// [MovementAttachmentFailure].
  Future<MovementAttachment> upload(String filePath, {required String groupId});

  /// Uploads the image at [filePath] of a movement of [uid] with one of their
  /// contacts (private, outside any group). Throws
  /// [MovementAttachmentFailure].
  Future<MovementAttachment> uploadForContacts(
    String filePath, {
    required String uid,
  });
}

/// Receipts uploaded to Cloudinary, one folder per group (and one per user
/// for their contacts).
class CloudinaryReceiptUploader implements ReceiptUploader {
  CloudinaryReceiptUploader(this._uploader);

  final CloudinaryImageUploader _uploader;

  /// Cloudinary folder of the receipts of [groupId].
  static String folderFor(String groupId) => 'fbu/receipts/$groupId';

  /// Cloudinary folder of the receipts of [uid] with their contacts.
  static String contactsFolderFor(String uid) => 'fbu/contacts/$uid';

  @override
  Future<MovementAttachment> upload(
    String filePath, {
    required String groupId,
  }) => _upload(filePath, folderFor(groupId));

  @override
  Future<MovementAttachment> uploadForContacts(
    String filePath, {
    required String uid,
  }) => _upload(filePath, contactsFolderFor(uid));

  Future<MovementAttachment> _upload(String filePath, String folder) async {
    try {
      final image = await _uploader.upload(filePath, folder: folder);
      return MovementAttachment(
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
