import 'contact.dart';

/// What is wrong with the name of a contact.
enum ContactNameIssue {
  required,
  tooShort,
  tooLong,

  /// Another contact of the catalog already has it (ignoring case and
  /// extra spaces).
  duplicate,
}

/// Rules of the catalog of contacts. Pure: no Flutter, no Firebase.
abstract final class ContactValidators {
  static const int nameMin = 2;
  static const int nameMax = 40;

  /// Soft limit of contacts per user.
  static const int maxContacts = 50;

  /// Error of [name] among [others] (the other contacts of the catalog,
  /// without the one being edited), or `null` when it is fine.
  static ContactNameIssue? name(
    String name, {
    Iterable<ExternalContact> others = const [],
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return ContactNameIssue.required;
    if (trimmed.length < nameMin) return ContactNameIssue.tooShort;
    if (trimmed.length > nameMax) return ContactNameIssue.tooLong;
    final key = normalize(trimmed);
    if (others.any((c) => normalize(c.name) == key)) {
      return ContactNameIssue.duplicate;
    }
    return null;
  }

  /// Whether one more contact fits in a catalog of [count].
  static bool canAdd(int count) => count < maxContacts;

  /// A contact is deleted only when nothing is pending with them, so a
  /// debt never disappears from the balances.
  static bool canDelete(int balance) => balance == 0;

  /// [name] lowercase with single spaces, to compare names.
  static String normalize(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
