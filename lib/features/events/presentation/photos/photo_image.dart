import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/photo_draft.dart';

/// The image of [photo]: the file on the device until it is uploaded,
/// then Cloudinary.
ImageProvider photoImageOf(PhotoDraft photo) {
  final path = photo.localPath;
  if (path != null && !photo.isUploaded) return FileImage(File(path));
  return NetworkImage(photo.url!);
}
