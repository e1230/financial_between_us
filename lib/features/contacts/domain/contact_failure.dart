/// Why a contact request failed. The presentation layer maps each case to
/// its message.
sealed class ContactFailure implements Exception {
  const ContactFailure();
}

/// No connection (or the server took too long).
final class ContactNetworkFailure extends ContactFailure {
  const ContactNetworkFailure();
}

/// The contact no longer exists or was deleted.
final class ContactNotFound extends ContactFailure {
  const ContactNotFound();
}

/// Anything else, with the Firebase error [code] when there is one.
final class UnknownContactFailure extends ContactFailure {
  const UnknownContactFailure([this.code]);

  final String? code;
}
