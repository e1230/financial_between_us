import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../outings/presentation/outing_guests.dart';
import '../../../outings/presentation/photos/outing_photos_viewer.dart';
import '../../data/events_providers.dart';
import '../widgets/event_cover.dart';

/// The photos of an event, full screen: the ones of the event first and then
/// the ones of each section, with the prices marked on them (read only).
/// The author can go to "Editar evento", where the event's photos change.
class EventPhotosViewer extends ConsumerWidget {
  const EventPhotosViewer({
    super.key,
    required this.groupId,
    required this.eventId,
    this.initialIndex = 0,
  });

  final String groupId;
  final String eventId;
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateChangesProvider).value?.uid ?? '';
    final progress = ref.watch(eventDetailProvider(groupId, eventId)).value;
    final event = progress?.event;
    return PhotosViewer(
      photos: [
        ...?event?.photos,
        for (final s in progress?.sections ?? const []) ...s.photos,
      ],
      guests: OutingGuestsScope.profilesOf([
        for (final s in progress?.sections ?? const []) ...s.participants,
      ]),
      me: me,
      initialIndex: initialIndex,
      coverHeroTag: event == null || event.photos.isEmpty
          ? null
          : eventCoverTag(event.id),
      onEdit: progress != null && progress.canEdit
          ? () => context.push(AppRoutes.editEventFor(groupId, eventId))
          : null,
    );
  }
}
