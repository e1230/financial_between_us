import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/dashed_rounded_border.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../balances/data/receipt_picker.dart';
import '../../../balances/presentation/sheets/balances_sheet.dart';
import '../../domain/photo_draft.dart';
import '../dialogs/confirm_dialog.dart';
import '../outings_metrics.dart';
import '../outings_strings.dart';
import '../outings_text_styles.dart';
import '../../domain/bill_draft.dart';
import 'photo_image.dart';

/// "Fotos de la salida": the photos in a 2-column grid (the first is the
/// cover, labeled "Factura"), × to remove one, long press to make it the
/// cover, and "Tomar otra" / "Galería" while there are fewer than 4.
/// Tapping a photo opens the price editor. Every change goes to
/// [onChanged] right away.
Future<void> showPhotosSheet(
  BuildContext context, {
  required List<PhotoDraft> photos,
  required ValueChanged<List<PhotoDraft>> onChanged,
  required Future<PhotoDraft?> Function(ReceiptSource source) onAdd,
  required Future<PhotoDraft?> Function(PhotoDraft photo) onEdit,
  String title = OutingsStrings.photosTitle,
  String footnote = OutingsStrings.photosFootnote,
}) => showBalancesSheet<void>(
  context: context,
  builder: (_) => _PhotosSheet(
    photos: photos,
    onChanged: onChanged,
    onAdd: onAdd,
    onEdit: onEdit,
    title: title,
    footnote: footnote,
  ),
);

class _PhotosSheet extends StatefulWidget {
  const _PhotosSheet({
    required this.photos,
    required this.onChanged,
    required this.onAdd,
    required this.onEdit,
    required this.title,
    required this.footnote,
  });

  final String title;
  final String footnote;
  final List<PhotoDraft> photos;
  final ValueChanged<List<PhotoDraft>> onChanged;
  final Future<PhotoDraft?> Function(ReceiptSource source) onAdd;
  final Future<PhotoDraft?> Function(PhotoDraft photo) onEdit;

  @override
  State<_PhotosSheet> createState() => _PhotosSheetState();
}

class _PhotosSheetState extends State<_PhotosSheet> {
  late List<PhotoDraft> _photos = widget.photos;

  void _set(List<PhotoDraft> photos) {
    setState(() => _photos = photos);
    widget.onChanged(photos);
  }

  Future<void> _add(ReceiptSource source) async {
    final photo = await widget.onAdd(source);
    if (photo != null && mounted) _set([..._photos, photo]);
  }

  Future<void> _edit(int index) async {
    final edited = await widget.onEdit(_photos[index]);
    if (edited == null || !mounted) return;
    _set([..._photos]..[index] = edited);
  }

  Future<void> _remove(int index) async {
    if (!await showRemovePhotoDialog(context) || !mounted) return;
    _set([..._photos]..removeAt(index));
  }

  void _makeCover(int index) {
    if (index == 0) return;
    HapticFeedback.mediumImpact();
    final photo = _photos[index];
    _set([photo, ..._photos.where((p) => !identical(p, photo))]);
    FbuToast.show(context, OutingsStrings.madeCover);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final canAdd = _photos.length < BillDraft.maxPhotos;
    final tiles = <Widget>[
      for (var i = 0; i < _photos.length; i++)
        _PhotoTile(
          key: ValueKey(_photos[i]),
          photo: _photos[i],
          index: i,
          onTap: () => _edit(i),
          onLongPress: () => _makeCover(i),
          onRemove: () => _remove(i),
        ),
      if (canAdd) ...[
        _AddTile(
          icon: Icons.photo_camera_outlined,
          label: OutingsStrings.takeAnother,
          onTap: () => _add(ReceiptSource.camera),
        ),
        _AddTile(
          icon: Icons.image_outlined,
          label: OutingsStrings.gallery,
          onTap: () => _add(ReceiptSource.gallery),
        ),
      ],
    ];
    return BalancesSheetFrame(
      title: widget.title,
      subtitle: OutingsStrings.photosSubtitle(_photos.length),
      footer: FbuPrimaryButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(OutingsStrings.done),
      ),
      children: [
        LayoutBuilder(
          builder: (context, constraints) => GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: OutingsMetrics.cardGap,
            crossAxisSpacing: OutingsMetrics.cardGap,
            childAspectRatio:
                (constraints.maxWidth - OutingsMetrics.cardGap) /
                2 /
                OutingsMetrics.photoTileHeight,
            children: tiles,
          ),
        ),
        SizedBox(height: tokens.space2),
        Text(widget.footnote, style: styles.summary),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photo,
    required this.index,
    required this.onTap,
    required this.onLongPress,
    required this.onRemove,
  });

  final PhotoDraft photo;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    final prices = photo.marks.length;
    final labels = [
      if (index == 0) OutingsStrings.billLabel,
      if (prices > 0) OutingsStrings.pricesCount(prices),
    ];
    return Semantics(
      button: true,
      label: OutingsStrings.photoLabel(index, prices),
      onLongPress: onLongPress,
      child: Material(
        color: tokens.surfaceVariant,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: Image(
                  image: photoImageOf(photo),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(),
                ),
              ),
              Positioned(
                top: tokens.space1 / 2,
                right: tokens.space1 / 2,
                child: Tooltip(
                  message: OutingsStrings.removePhoto,
                  child: Material(
                    color: tokens.background.withValues(
                      alpha: OutingsMetrics.photoRemoveOpacity,
                    ),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onRemove,
                      child: SizedBox.square(
                        dimension: OutingsMetrics.photoRemoveButton,
                        child: Icon(
                          Icons.close,
                          size: OutingsMetrics.toggleIcon,
                          color: tokens.textPrimary,
                          semanticLabel: OutingsStrings.removePhoto,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (labels.isNotEmpty)
                Positioned(
                  left: tokens.space1,
                  bottom: tokens.space1,
                  right: tokens.space1,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: tokens.background.withValues(
                          alpha: OutingsMetrics.photoRemoveOpacity,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: OutingsMetrics.photoLabelPaddingH,
                          vertical: OutingsMetrics.photoLabelPaddingV,
                        ),
                        child: Text(
                          labels.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.chip,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = OutingsTextStyles.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: CustomPaint(
          painter: DashedRoundedBorderPainter(
            color: tokens.outlineMuted,
            radius: tokens.radiusCard,
            strokeWidth: OutingsMetrics.dashedBorder,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: tokens.textPrimary),
                SizedBox(height: tokens.space1),
                Text(label, style: styles.rowTitle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
