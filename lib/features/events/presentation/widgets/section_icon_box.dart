import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../domain/section_icon.dart';

/// The outline icon of a [SectionIconKind].
IconData sectionIconData(SectionIconKind kind) => switch (kind) {
  SectionIconKind.lodging => Icons.home_outlined,
  SectionIconKind.transport => Icons.directions_car_outlined,
  SectionIconKind.market => Icons.shopping_cart_outlined,
  SectionIconKind.food => Icons.restaurant_outlined,
  SectionIconKind.generic => Icons.receipt_long_outlined,
};

/// A [size] square of radius 12 with the icon of a section (chosen from its
/// [name]) in `userSoft` over `userTint`; with a [photoUrl] the photo takes
/// its place.
class SectionIconBox extends StatelessWidget {
  const SectionIconBox({
    super.key,
    required this.name,
    required this.size,
    required this.iconSize,
    this.photoUrl,
  });

  final String name;
  final double size;
  final double iconSize;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final icon = Icon(
      sectionIconData(sectionIconFor(name)),
      size: iconSize,
      color: palette.userSoft,
    );
    final url = photoUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(color: palette.userTint),
          child: url == null
              ? Center(child: icon)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Center(child: icon),
                ),
        ),
      ),
    );
  }
}
