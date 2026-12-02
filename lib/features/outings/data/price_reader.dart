import 'dart:developer' as developer;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../domain/price_text.dart';

/// What [PriceReader.read] found in a box of a photo.
final class PriceReading {
  const PriceReading({this.amount, this.doubtful = false});

  /// Nothing that looks like a price could be read.
  static const PriceReading unreadable = PriceReading();

  /// Whole pesos, or `null` when the number could not be read.
  final int? amount;

  /// It was read, but it may be wrong (several numbers, or a low
  /// confidence): the user should check it.
  final bool doubtful;

  bool get isLegible => amount != null;
}

/// Reads the price inside the image at a path (the crop of a box).
abstract interface class PriceReader {
  Future<PriceReading> read(String imagePath);

  /// Frees the recognizer.
  Future<void> close();
}

/// [PriceReader] with ML Kit text recognition on the device (Latin script,
/// no network).
class MlKitPriceReader implements PriceReader {
  MlKitPriceReader();

  final TextRecognizer _recognizer = TextRecognizer();

  /// Below this confidence (0 to 1) a read number is doubtful.
  static const double minConfidence = 0.5;

  @override
  Future<PriceReading> read(String imagePath) async {
    try {
      final result = await _recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      final parsed = parsePrice(result.text.replaceAll('\n', ' '));
      if (parsed == null) return PriceReading.unreadable;
      final confidences = [
        for (final block in result.blocks)
          for (final line in block.lines)
            for (final element in line.elements) ?element.confidence,
      ];
      final unsure = confidences.any((c) => c < minConfidence);
      return PriceReading(
        amount: parsed.amount,
        doubtful: parsed.doubtful || unsure,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Text recognition failed',
        name: 'fbu.outings',
        error: error,
        stackTrace: stackTrace,
      );
      return PriceReading.unreadable;
    }
  }

  @override
  Future<void> close() => _recognizer.close();
}
