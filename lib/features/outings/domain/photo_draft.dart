import 'group_outing.dart';

/// A photo of the outing form: just taken or chosen ([localPath]) or
/// already uploaded ([url]), with the prices marked on it.
final class PhotoDraft {
  const PhotoDraft({
    this.localPath,
    this.url,
    required this.width,
    required this.height,
    this.bytes = 0,
    this.marks = const [],
  }) : assert(localPath != null || url != null, 'a photo needs a source');

  /// A photo of an outing that is already saved.
  factory PhotoDraft.of(OutingPhoto photo) => PhotoDraft(
    url: photo.url,
    width: photo.width,
    height: photo.height,
    bytes: photo.bytes,
    marks: photo.marks,
  );

  /// The file on the device, until it is uploaded.
  final String? localPath;

  /// Cloudinary `secure_url`, once uploaded.
  final String? url;

  /// Pixels of the upright image.
  final int width;
  final int height;
  final int bytes;
  final List<PriceMark> marks;

  bool get isUploaded => url != null;

  PhotoDraft withMarks(List<PriceMark> marks) => PhotoDraft(
    localPath: localPath,
    url: url,
    width: width,
    height: height,
    bytes: bytes,
    marks: marks,
  );

  /// As saved in the outing, once uploaded to [url].
  OutingPhoto toPhoto({String? url, int? width, int? height, int? bytes}) =>
      OutingPhoto(
        url: url ?? this.url!,
        width: width ?? this.width,
        height: height ?? this.height,
        bytes: bytes ?? this.bytes,
        marks: marks,
      );

  /// As [OutingPhoto] (marks only), for the totals of the form.
  OutingPhoto get asPhoto => OutingPhoto(url: url ?? localPath!, marks: marks);
}
