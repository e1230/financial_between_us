import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/user_palette.dart';
import '../../domain/group_event.dart';
import '../events_strings.dart';

/// Hero tag of the cover of [eventId], from its card to its detail.
String eventCoverTag(String eventId) => 'evento-portada-$eventId';

/// Cover of an event: its first photo (`cover`) in a [size] square of
/// radius 12 or, without photos, a calendar in `userSoft` over `userTint`.
/// With [heroTag] it flies between the list and the detail (not with
/// `MediaQuery.disableAnimations`).
class EventCover extends StatelessWidget {
  const EventCover({
    super.key,
    required this.event,
    required this.size,
    required this.iconSize,
    this.heroTag,
  });

  final GroupEvent event;
  final double size;
  final double iconSize;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.userPalette;
    final icon = Icon(
      Icons.calendar_today_outlined,
      size: iconSize,
      color: palette.userSoft,
    );
    final photo = event.cover;
    final Widget cover = ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(color: palette.userTint),
          child: photo == null
              ? Center(child: icon)
              : Semantics(
                  image: true,
                  label: EventsStrings.coverLabel,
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
    final tag = heroTag;
    if (tag == null) return cover;
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(tag: tag, child: cover),
    );
  }
}
