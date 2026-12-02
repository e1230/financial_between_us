import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/photo_draft.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../widgets/round_icon_button.dart';
import 'photo_image.dart';

/// The camera at the top left of the outing form. Without photos it is a
/// 44 dp circle that opens the camera, with the gallery next to it; with
/// photos it becomes a square thumbnail of the cover (radius 12, green
/// border) with a green counter, and opens "Fotos de la salida" (where more
/// can be taken or chosen).
class CameraButton extends StatelessWidget {
  const CameraButton({
    super.key,
    required this.photos,
    required this.onCamera,
    required this.onGallery,
    required this.onPhotos,
    this.photosLabel = OutingsStrings.photosTitle,
    this.takeLabel = OutingsStrings.takePhoto,
    this.chooseLabel = OutingsStrings.choosePhoto,
    this.countLabel = OutingsStrings.photosButton,
  });

  /// What the thumbnail says (tooltip and, with [countLabel], to a screen
  /// reader) and the tooltips of the camera and the gallery; an event's
  /// form uses its own.
  final String photosLabel;
  final String takeLabel;
  final String chooseLabel;
  final String Function(int count) countLabel;

  final List<PhotoDraft> photos;
  final VoidCallback? onCamera;
  final VoidCallback? onGallery;
  final VoidCallback? onPhotos;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final cover = photos.isEmpty ? null : photos.first;
    return AnimatedSwitcher(
      duration: reduceMotion
          ? OutingsMetrics.reducedFade
          : OutingsMetrics.thumbMorph,
      transitionBuilder: (child, animation) => reduceMotion
          ? FadeTransition(opacity: animation, child: child)
          : ScaleTransition(
              scale: Tween(begin: OutingsMetrics.thumbStartScale, end: 1.0)
                  .animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                  ),
              child: FadeTransition(opacity: animation, child: child),
            ),
      child: cover == null
          ? Row(
              key: const ValueKey('camera'),
              mainAxisSize: MainAxisSize.min,
              children: [
                RoundIconButton(
                  icon: Icons.photo_camera_outlined,
                  tooltip: takeLabel,
                  onPressed: onCamera,
                ),
                RoundIconButton(
                  icon: Icons.image_outlined,
                  tooltip: chooseLabel,
                  onPressed: onGallery,
                ),
              ],
            )
          : _Thumbnail(
              key: const ValueKey('thumbnail'),
              cover: cover,
              count: photos.length,
              onTap: onPhotos,
              label: photosLabel,
              countLabel: countLabel,
            ),
    );
  }
}

/// 0 → 1.15 → 1: the counter pops when it changes.
final TweenSequence<double> _pop = TweenSequence([
  TweenSequenceItem(
    tween: Tween(begin: 0.0, end: OutingsMetrics.counterPop),
    weight: 2,
  ),
  TweenSequenceItem(
    tween: Tween(begin: OutingsMetrics.counterPop, end: 1.0),
    weight: 1,
  ),
]);

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    super.key,
    required this.cover,
    required this.count,
    required this.onTap,
    required this.label,
    required this.countLabel,
  });

  final String label;
  final String Function(int count) countLabel;
  final PhotoDraft cover;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: countLabel(count),
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: SizedBox.square(
            dimension: OutingsMetrics.touchTarget,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: OutingsMetrics.roundButton,
                  height: OutingsMetrics.roundButton,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(tokens.radiusCard),
                    border: Border.all(
                      color: tokens.accent,
                      width: OutingsMetrics.thumbBorder,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image(
                    image: photoImageOf(cover),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        ColoredBox(color: tokens.surfaceVariant),
                  ),
                ),
                Positioned(
                  top: -OutingsMetrics.counterRing,
                  right: -OutingsMetrics.counterRing,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(count),
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: reduceMotion
                        ? Duration.zero
                        : OutingsMetrics.counterPopDuration,
                    builder: (context, t, child) =>
                        Transform.scale(scale: _pop.transform(t), child: child),
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: OutingsMetrics.counterMin,
                        minHeight: OutingsMetrics.counterMin,
                      ),
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: tokens.accent,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: tokens.background,
                            width: OutingsMetrics.counterRing,
                          ),
                        ),
                      ),
                      child: Text(
                        '$count',
                        textScaler: TextScaler.noScaling,
                        style: styles.chip.copyWith(color: tokens.onAccent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
