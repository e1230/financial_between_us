import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/accent_color.dart';
import '../../groups/data/group_mapper.dart' show AuditLogFields;
import '../../profile/domain/user_profile.dart';
import '../domain/contact.dart';

/// Field names of `users/{uid}/contacts/{contactId}`.
abstract final class ContactFields {
  static const String name = 'name';

  /// `#RRGGBB`.
  static const String color = 'color';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  static const String deletedAt = 'deletedAt';

  /// `entity` of their `auditLog` entries.
  static const String auditEntity = 'contact';
}

/// Converts contact documents to domain objects and back.
abstract final class ContactMapper {
  /// Reads a contact. Missing values fall back to safe defaults so an old or
  /// partial document never crashes the app.
  static ExternalContact fromFirestore(String id, Map<String, dynamic> data) =>
      ExternalContact(
        id: id,
        name: data[ContactFields.name] as String? ?? '',
        colorValue:
            AccentColor.fromHex(data[ContactFields.color] as String?) ??
            UserProfile.defaultColorValue,
        createdAt: _date(data[ContactFields.createdAt]),
        updatedAt: _date(data[ContactFields.updatedAt]),
        deletedAt: _date(data[ContactFields.deletedAt]),
      );

  /// The editable fields of [contact], as stored.
  static Map<String, Object?> content(ExternalContact contact) => {
    ContactFields.name: contact.name.trim(),
    ContactFields.color: AccentColor.toHex(contact.colorValue),
  };

  /// Document of a new contact.
  static Map<String, Object?> create(ExternalContact contact) => {
    ...content(contact),
    ContactFields.createdAt: FieldValue.serverTimestamp(),
    ContactFields.updatedAt: FieldValue.serverTimestamp(),
    ContactFields.deletedAt: null,
  };

  /// Changes of an edited contact.
  static Map<String, Object?> update(ExternalContact contact) => {
    ...content(contact),
    ContactFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// Changes of a deleted contact (soft delete).
  static Map<String, Object?> softDelete() => {
    ContactFields.deletedAt: FieldValue.serverTimestamp(),
    ContactFields.updatedAt: FieldValue.serverTimestamp(),
  };

  /// An entry of `users/{uid}/auditLog`, with the same keys as the group
  /// log.
  static Map<String, Object?> auditEntry({
    required String action,
    required String contactId,
    required String uid,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  }) => {
    AuditLogFields.action: action,
    AuditLogFields.entity: ContactFields.auditEntity,
    AuditLogFields.entityId: contactId,
    AuditLogFields.before: before,
    AuditLogFields.after: after,
    AuditLogFields.uid: uid,
    AuditLogFields.timestamp: FieldValue.serverTimestamp(),
  };

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}

/// [contacts] by name (case aside), then by id.
List<ExternalContact> sortContacts(Iterable<ExternalContact> contacts) {
  final sorted = [...contacts];
  sorted.sort((a, b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
  return sorted;
}
