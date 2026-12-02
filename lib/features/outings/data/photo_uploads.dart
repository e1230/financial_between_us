import 'dart:developer' as developer;

import '../domain/group_outing.dart';
import '../domain/photo_draft.dart';
import 'outing_photo_uploader.dart';

/// Times an upload is tried before giving up on that photo.
const int photoUploadAttempts = 2;

/// Uploads the local [photos] (twice at most each) with [uploader] and
/// returns them as saved, keeping their marks, and how many failed.
// DECISIÓN: a photo that cannot be uploaded does not stop the save: the
// shares were already computed with its marks; the toast says so.
Future<(List<OutingPhoto>, int)> uploadPhotoDrafts(
  OutingPhotoUploader uploader,
  String groupId,
  List<PhotoDraft> photos, {
  String logName = 'fbu.outings',
}) async {
  final saved = <OutingPhoto>[];
  var failed = 0;
  for (final photo in photos) {
    final path = photo.localPath;
    if (photo.isUploaded || path == null) {
      saved.add(photo.toPhoto());
      continue;
    }
    OutingPhoto? uploaded;
    for (var i = 0; i < photoUploadAttempts && uploaded == null; i++) {
      try {
        uploaded = await uploader.upload(path, groupId: groupId);
      } catch (error) {
        developer.log('Photo upload failed', name: logName, error: error);
      }
    }
    if (uploaded == null) {
      failed++;
    } else {
      saved.add(
        photo.toPhoto(
          url: uploaded.url,
          width: uploaded.width == 0 ? null : uploaded.width,
          height: uploaded.height == 0 ? null : uploaded.height,
          bytes: uploaded.bytes,
        ),
      );
    }
  }
  return (saved, failed);
}
