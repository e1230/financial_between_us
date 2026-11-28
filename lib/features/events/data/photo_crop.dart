import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// What the price editor needs from a photo: its size and the crop of a
/// box to read.
abstract interface class PhotoProcessor {
  /// Pixels of [image] as the user sees it.
  Future<Size> sizeOf(ImageProvider image);

  /// Writes the region [box] (fractions) of [image] to a file and returns
  /// its path.
  Future<String> crop(ImageProvider image, Rect box);

  /// Frees the decoded image.
  void dispose();
}

/// [PhotoProcessor] that decodes the photo once and crops it on the
/// device.
class DevicePhotoProcessor implements PhotoProcessor {
  ImageProvider? _source;
  Future<ui.Image>? _image;

  Future<ui.Image> _decoded(ImageProvider image) {
    if (_source != image || _image == null) {
      _image?.then((old) => old.dispose()).ignore();
      _source = image;
      _image = decodeImage(image);
    }
    return _image!;
  }

  @override
  Future<Size> sizeOf(ImageProvider image) async {
    final decoded = await _decoded(image);
    return Size(decoded.width.toDouble(), decoded.height.toDouble());
  }

  @override
  Future<String> crop(ImageProvider image, Rect box) async =>
      cropToFile(await _decoded(image), box);

  @override
  void dispose() {
    _image?.then((image) => image.dispose()).ignore();
    _image = null;
    _source = null;
  }
}

/// Decodes [provider] as the user sees it (EXIF orientation applied).
Future<ui.Image> decodeImage(ImageProvider provider) {
  final completer = Completer<ui.Image>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete(info.image);
    },
    onError: (error, stackTrace) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.completeError(error, stackTrace);
    },
  );
  stream.addListener(listener);
  return completer.future;
}

/// Margin added around a box before reading it (of its larger side).
const double cropMargin = 0.06;

/// Crops are scaled up to at least this width, so small digits read better.
const double cropMinWidth = 400;

/// Larger scale-up of a crop.
const double cropMaxScale = 4;

/// Writes the region [box] (fractions of [image]) as a PNG in the
/// temporary folder, with a small margin and scaled up when it is small,
/// and returns its path: what the text recognizer reads.
Future<String> cropToFile(ui.Image image, Rect box) async {
  final full = Rect.fromLTWH(
    0,
    0,
    image.width.toDouble(),
    image.height.toDouble(),
  );
  var source = Rect.fromLTWH(
    box.left * image.width,
    box.top * image.height,
    box.width * image.width,
    box.height * image.height,
  );
  source = source
      .inflate(math.max(source.width, source.height) * cropMargin)
      .intersect(full);
  final scale = (cropMinWidth / source.width).clamp(1.0, cropMaxScale);
  final width = (source.width * scale).ceil();
  final height = (source.height * scale).ceil();

  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawImageRect(
    image,
    source,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  final picture = recorder.endRecording();
  final cropped = await picture.toImage(width, height);
  picture.dispose();
  final bytes = await cropped.toByteData(format: ui.ImageByteFormat.png);
  cropped.dispose();
  if (bytes == null) throw StateError('could not encode the crop');
  final dir = await Directory.systemTemp.createTemp('fbu_price_');
  final file = File('${dir.path}/box.png');
  await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
  return file.path;
}
