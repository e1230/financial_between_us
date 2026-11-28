import 'group_code.dart';

/// Invitation links to a group: `https://<host>/g/LIQ-7K4P`.
///
/// The link only carries the join code; the password (if any) and the
/// approval are handled by the usual join flow.
abstract final class InviteLink {
  /// First path segment of an invitation.
  static const String segment = 'g';

  /// The join code of [link], normalized (`liq-7k4p` → `LIQ-7K4P`), or
  /// `null` when it is not an invitation or the code is malformed.
  static String? codeOf(Uri link) {
    if (!link.isScheme('https')) return null;
    final segments = link.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 2 || segments.first != segment) return null;
    final code = GroupCode.normalize(segments.last);
    return GroupCode.isValid(code) ? code : null;
  }

  /// The invitation to [code] on the host of [base] (its path, query and
  /// fragment are dropped).
  static Uri build(Uri base, String code) => Uri(
    scheme: base.scheme,
    host: base.host,
    port: base.hasPort ? base.port : null,
    pathSegments: [segment, code],
  );
}
