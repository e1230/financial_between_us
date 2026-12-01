import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../contacts/domain/contact_party.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/user_profile.dart';
import '../../balances/presentation/balances_format.dart';
import '../domain/group_event.dart';
import 'events_strings.dart';

/// The guests of the event below it (people without an account, see
/// [EventParticipant.isGuest]), drawn like users.
///
/// The other members cannot read the author's contacts, so every screen of
/// an event puts its guests here (from the event, or from the draft while
/// editing it) and the widgets read people through [eventPersonOf].
class EventGuestsScope extends InheritedWidget {
  const EventGuestsScope({
    super.key,
    required this.guests,
    required super.child,
  });

  /// Profiles of the guests, by their `contact:{id}`.
  final Map<String, UserProfile> guests;

  /// Profiles of the guests of [participants].
  static Map<String, UserProfile> profilesOf(
    Iterable<EventParticipant> participants,
  ) => {
    for (final p in participants)
      if (p.isGuest)
        p.uid: ContactParty.profileOf(
          partyId: p.uid,
          name: p.name ?? '',
          colorValue: p.colorValue ?? UserProfile.defaultColorValue,
        ),
  };

  /// [child] under the same guests as [context], for the routes and sheets
  /// an event screen pushes (they are not below its scope).
  static Widget carry(BuildContext context, Widget child) {
    final scope = context.getInheritedWidgetOfExactType<EventGuestsScope>();
    return scope == null
        ? child
        : EventGuestsScope(guests: scope.guests, child: child);
  }

  /// The guest [uid] of the closest scope, or `null` when it is not one.
  static UserProfile? guestOf(BuildContext context, String uid) => context
      .dependOnInheritedWidgetOfExactType<EventGuestsScope>()
      ?.guests[uid];

  @override
  bool updateShouldNotify(EventGuestsScope oldWidget) =>
      !_sameKeys(oldWidget.guests, guests) ||
      guests.entries.any((e) => oldWidget.guests[e.key] != e.value);

  static bool _sameKeys(Map<String, Object> a, Map<String, Object> b) =>
      a.length == b.length && a.keys.every(b.containsKey);
}

/// The profile that draws [uid] in an event: a guest of the closest
/// [EventGuestsScope], or the user's profile (watched). `null` while it
/// loads.
UserProfile? eventPersonOf(BuildContext context, WidgetRef ref, String uid) =>
    EventGuestsScope.guestOf(context, uid) ??
    (ContactParty.isContact(uid)
        ? null
        : ref.watch(userProfileProvider(uid)).value);

/// Like [eventPersonOf], but reads the profile once (for callbacks).
UserProfile? readEventPerson(BuildContext context, WidgetRef ref, String uid) {
  final guest = context
      .getInheritedWidgetOfExactType<EventGuestsScope>()
      ?.guests[uid];
  if (guest != null || ContactParty.isContact(uid)) return guest;
  return ref.read(userProfileProvider(uid)).value;
}

/// First name of [uid] in an event ("Tú" for [me]), guests included;
/// empty while the profile loads.
String eventFirstNameOf(
  BuildContext context,
  WidgetRef ref,
  String uid, {
  required String me,
}) => uid == me
    ? EventsStrings.you
    : PersonNames.first(eventPersonOf(context, ref, uid));
