import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../balances/presentation/balances_format.dart';
import '../../../profile/domain/user_profile.dart';
import '../../data/outings_providers.dart';
import '../../data/photo_crop.dart';
import '../../domain/group_outing.dart';
import '../../domain/photo_marks.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../outing_guests.dart';
import '../widgets/outing_cover.dart';
import 'editor_mark.dart';
import 'marks_painter.dart';

/// The photos of an outing, full screen: zoom and swipe between them, with
/// the prices marked on each (read only) and, below, what each person has
/// marked. Its author can go to "Editar fotos y precios".
class OutingPhotosViewer extends ConsumerWidget {
  const OutingPhotosViewer({
    super.key,
    required this.groupId,
    required this.outingId,
    this.initialIndex = 0,
  });

  final String groupId;
  final String outingId;
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final outing = ref.watch(outingByIdProvider(groupId, outingId)).value;
    final canEdit = outing != null && outing.createdBy == me && !outing.deleted;
    return PhotosViewer(
      photos: outing?.photos ?? const <OutingPhoto>[],
      guests: OutingGuestsScope.profilesOf(outing?.participants ?? const []),
      me: me,
      initialIndex: initialIndex,
      coverHeroTag: outing == null ? null : outingCoverTag(outing.id),
      onEdit: canEdit
          ? () => context.push(AppRoutes.editOutingFor(groupId, outingId))
          : null,
    );
  }
}

/// A list of photos, full screen: zoom and swipe between them, with the
/// prices marked on each (read only) and, below, what each person has
/// marked. [onEdit], when given, adds the "Editar fotos y precios" button.
/// Shared by outings and events.
class PhotosViewer extends ConsumerStatefulWidget {
  const PhotosViewer({
    super.key,
    required this.photos,
    required this.me,
    this.guests = const {},
    this.initialIndex = 0,
    this.coverHeroTag,
    this.onEdit,
  });

  final List<OutingPhoto> photos;
  final String me;

  /// Profiles of the people without an account in the photos, by their
  /// `contact:{id}`.
  final Map<String, UserProfile> guests;
  final int initialIndex;

  /// Tag of the Hero that flies from the cover to the first photo.
  final String? coverHeroTag;
  final VoidCallback? onEdit;

  @override
  ConsumerState<PhotosViewer> createState() => _PhotosViewerState();
}

class _PhotosViewerState extends ConsumerState<PhotosViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final me = widget.me;
    final photos = widget.photos;
    final index = photos.isEmpty ? 0 : _index.clamp(0, photos.length - 1);
    final onEdit = widget.onEdit;

    return Scaffold(
      backgroundColor: tokens.brandBackground,
      body: OutingGuestsScope(
        guests: widget.guests,
        child: Column(
          children: [
            SizedBox(height: padding.top),
            SizedBox(
              height: OutingsMetrics.formBarHeight,
              child: Row(
                children: [
                  SizedBox(width: tokens.space1),
                  IconButton(
                    tooltip: OutingsStrings.close,
                    color: tokens.textPrimary,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                  Expanded(
                    child: Text(
                      photos.length > 1
                          ? OutingsStrings.photoPage(index, photos.length)
                          : OutingsStrings.photosTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.barTitle,
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      tooltip: OutingsStrings.editPhotos,
                      color: tokens.textPrimary,
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  SizedBox(width: tokens.space1),
                ],
              ),
            ),
            Expanded(
              child: photos.isEmpty
                  ? const SizedBox()
                  : PageView.builder(
                      controller: _pages,
                      itemCount: photos.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) => _ViewerPage(
                        photo: photos[i],
                        me: me,
                        heroTag: i == 0 ? widget.coverHeroTag : null,
                      ),
                    ),
            ),
            if (photos.isNotEmpty)
              _Legend(photos: photos, me: me, bottom: padding.bottom),
          ],
        ),
      ),
    );
  }
}

/// One photo with zoom and its boxes, which keep their size while zooming.
class _ViewerPage extends ConsumerStatefulWidget {
  const _ViewerPage({required this.photo, required this.me, this.heroTag});

  final OutingPhoto photo;
  final String me;
  final String? heroTag;

  @override
  ConsumerState<_ViewerPage> createState() => _ViewerPageState();
}

class _ViewerPageState extends ConsumerState<_ViewerPage> {
  final TransformationController _transform = TransformationController();
  late final ImageProvider _image = NetworkImage(widget.photo.url);
  late final Future<Size> _size =
      widget.photo.width > 0 && widget.photo.height > 0
      ? Future.value(
          Size(widget.photo.width.toDouble(), widget.photo.height.toDouble()),
        )
      : decodeImage(_image).then((image) {
          final size = Size(image.width.toDouble(), image.height.toDouble());
          image.dispose();
          return size;
        });

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final marks = [
      for (var i = 0; i < widget.photo.marks.length; i++)
        EditorMark.of(widget.photo.marks[i], i),
    ];
    String firstOf(String uid) => uid == widget.me
        ? OutingsStrings.you
        : PersonNames.first(outingPersonOf(context, ref, uid));
    Color colorOf(String uid) {
      final value = outingPersonOf(context, ref, uid)?.colorValue;
      return value == null ? tokens.accent : Color(value);
    }

    final image = Image(
      image: _image,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          Center(child: Text(OutingsStrings.photoError, style: styles.sub)),
    );
    final tag = widget.heroTag;
    return FutureBuilder<Size>(
      future: _size,
      builder: (context, snapshot) {
        final size = snapshot.data;
        return LayoutBuilder(
          builder: (context, constraints) {
            final viewport = constraints.biggest;
            final photo = SizedBox.fromSize(
              size: viewport,
              child: tag == null
                  ? image
                  : HeroMode(
                      enabled: !MediaQuery.disableAnimationsOf(context),
                      child: Hero(tag: tag, child: image),
                    ),
            );
            if (size == null) return photo;
            final fitted = applyBoxFit(BoxFit.contain, size, viewport);
            final imageRect = Alignment.center.inscribe(
              fitted.destination,
              Offset.zero & viewport,
            );
            return Stack(
              children: [
                InteractiveViewer(
                  transformationController: _transform,
                  maxScale: OutingsMetrics.editorMaxScale,
                  child: photo,
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _transform,
                      builder: (context, _) => CustomPaint(
                        painter: MarksPainter(
                          geometry: MarksGeometry(
                            imageRect: imageRect,
                            transform: _transform.value,
                          ),
                          marks: marks,
                          styles: {
                            for (final m in marks)
                              m.id: MarkStyle(
                                color: colorOf(m.uid),
                                label: OutingsStrings.markLabel(
                                  firstOf(m.uid),
                                  m.amount,
                                ),
                              ),
                          },
                          labelStyle: styles.chip.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          labelTextColor: tokens.onAccent,
                          stroke: OutingsMetrics.markStroke,
                          fill: OutingsMetrics.markFill,
                          labelHeight: OutingsMetrics.markLabelHeight,
                          labelPadding: OutingsMetrics.markLabelPaddingH,
                          labelRadius: OutingsMetrics.markLabelRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// What each person has marked across the photos: "Juliana · 2 precios ·
/// $ 52.000", with a dot of their color.
class _Legend extends ConsumerWidget {
  const _Legend({required this.photos, required this.me, required this.bottom});

  final List<OutingPhoto> photos;
  final String me;
  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final consumed = consumedByPerson(photos);
    final counts = marksCountByPerson(photos);
    if (consumed.isEmpty) return SizedBox(height: bottom + tokens.space2);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space3,
        tokens.space2,
        tokens.space3,
        bottom + tokens.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: uid, value: amount) in consumed.entries)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space1),
              child: Row(
                children: [
                  Container(
                    width: OutingsMetrics.viewerLegendDot,
                    height: OutingsMetrics.viewerLegendDot,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(
                        outingPersonOf(context, ref, uid)?.colorValue ??
                            tokens.accent.toARGB32(),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.space1),
                  Expanded(
                    child: Text(
                      OutingsStrings.legendRow(
                        uid == me
                            ? OutingsStrings.you
                            : PersonNames.full(
                                outingPersonOf(context, ref, uid),
                              ),
                        counts[uid] ?? 0,
                        amount,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.rowDetail.copyWith(
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Text(
            OutingsStrings.markedOf(markedTotal(photos), 0),
            style: styles.caption,
          ),
        ],
      ),
    );
  }
}
