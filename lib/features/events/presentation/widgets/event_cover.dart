import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../domain/group_event.dart';
import '../events_strings.dart';
import 'section_icon_box.dart';

/// Hero tag of the cover of [eventId], from its card to its detail.
String eventCoverTag(String eventId) => 'evento-portada-$eventId';

/// Cover of an event: its first photo or, without photos, the icon of its
/// first section (a calendar while it has none), in a [size] square of
/// radius 12. With [heroTag] it flies between the list and the detail (not
/// with `MediaQuery.disableAnimations`).
class EventCover extends StatelessWidget {
  const EventCover({
    super.key,
    required this.event,
    required this.firstSection,
    required this.size,
    required this.iconSize,
    this.heroTag,
  });

  final GroupEvent event;

  /// Name of its first section, for the icon.
  final String? firstSection;
  final double size;
  final double iconSize;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final photo = event.cover;
    final name = firstSection;
    final Widget cover;
    if (photo == null && name != null) {
      cover = SectionIconBox(name: name, size: size, iconSize: iconSize);
    } else {
      final icon = Icon(
        Icons.event_outlined,
        size: iconSize,
        color: palette.userSoft,
      );
      cover = ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(color: palette.userTint),
            child: photo == null
                ? Center(child: icon)
                : Semantics(
                    image: true,
                    label: EventsStrings.cover,
                    child: Image.network(
                      photo.url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Center(child: icon),
                    ),
                  ),
          ),
        ),
      );
    }
    final tag = heroTag;
    if (tag == null) return cover;
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(tag: tag, child: cover),
    );
  }
}
