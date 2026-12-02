import 'package:freezed_annotation/freezed_annotation.dart';

import '../../profile/domain/user_profile.dart';
import 'contact_party.dart';

part 'contact.freezed.dart';

/// A person without an account in the app (`users/{uid}/contacts/{id}`):
/// part of the private catalog of the user, who keeps debts and payments
/// with them that nobody else sees or is notified about.
@freezed
abstract class ExternalContact with _$ExternalContact {
  const factory ExternalContact({
    required String id,

    /// "Tío Carlos" (2–40 characters).
    required String name,

    /// Color of their avatar, opaque ARGB (`0xFFRRGGBB`).
    @Default(UserProfile.defaultColorValue) int colorValue,

    /// Set by the server; `null` while a local write is pending.
    DateTime? createdAt,
    DateTime? updatedAt,

    /// Soft delete: their movements stay.
    DateTime? deletedAt,
  }) = _ExternalContact;

  const ExternalContact._();

  /// Their id in a ledger or an outing (see [ContactParty]).
  String get partyId => ContactParty.idOf(id);

  bool get isDeleted => deletedAt != null;

  /// Draws them like a user (see [ContactParty.profileOf]).
  UserProfile get asProfile => ContactParty.profileOf(
    partyId: partyId,
    name: name,
    colorValue: colorValue,
  );
}
