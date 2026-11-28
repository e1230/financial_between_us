import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/startup/app_startup.dart';
import '../domain/invite_link.dart';

part 'invite_links.g.dart';

/// Base of the invitation links: the notifications Worker
/// (`NOTIFICATIONS_WORKER_URL` in `.env`), which also serves them. `null`
/// without it (tests, a clone without `.env`): only the code is shared.
@Riverpod(keepAlive: true)
Uri? inviteBaseUrl(Ref ref) {
  final env = dotenv.isInitialized ? dotenv.env : const <String, String>{};
  final base = Uri.tryParse(env['NOTIFICATIONS_WORKER_URL'] ?? '');
  if (base == null || !base.isScheme('https') || base.host.isEmpty) {
    return null;
  }
  return base;
}

/// Links that open the app (Android App Links).
abstract interface class InviteLinkSource {
  /// The link that launched the app, once; `null` if there was none.
  Future<String?> initialLink();

  /// Links that arrive while the app is running.
  Stream<String> get links;
}

/// [InviteLinkSource] over the `fbu/links` channel of `MainActivity`.
// DECISIÓN: a small platform channel instead of `app_links`, like
// `fbu/share`, so the app does not need another package.
class MethodChannelInviteLinkSource implements InviteLinkSource {
  MethodChannelInviteLinkSource([this._channel = channel]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == onLinkMethod && call.arguments is String) {
        _links.add(call.arguments as String);
      }
    });
  }

  final MethodChannel _channel;
  final StreamController<String> _links = StreamController.broadcast();

  static const MethodChannel channel = MethodChannel('fbu/links');
  static const String initialLinkMethod = 'getInitialLink';
  static const String onLinkMethod = 'onLink';

  @override
  Future<String?> initialLink() =>
      _channel.invokeMethod<String>(initialLinkMethod);

  @override
  Stream<String> get links => _links.stream;
}

@Riverpod(keepAlive: true)
InviteLinkSource inviteLinkSource(Ref ref) => MethodChannelInviteLinkSource();

/// Join code of an invitation the user opened, waiting for the Home (with a
/// session) to start joining. See `HomeShell`.
@Riverpod(keepAlive: true)
class PendingInvite extends _$PendingInvite {
  @override
  String? build() => null;

  void open(String code) => state = code;

  /// The code, once: it is cleared.
  String? take() {
    final code = state;
    state = null;
    return code;
  }
}

/// Reads the link that launched the app and listens for the next ones,
/// once app startup is done. Links that are not invitations are ignored.
@Riverpod(keepAlive: true)
Future<void> inviteLinksSetup(Ref ref) async {
  await ref.watch(appStartupProvider.future);
  final source = ref.watch(inviteLinkSourceProvider);
  final pending = ref.read(pendingInviteProvider.notifier);
  void handle(String link) {
    final uri = Uri.tryParse(link);
    final code = uri == null ? null : InviteLink.codeOf(uri);
    if (code != null) pending.open(code);
  }

  final subscription = source.links.listen(handle);
  ref.onDispose(subscription.cancel);
  try {
    final initial = await source.initialLink();
    if (initial != null) handle(initial);
  } catch (error, stackTrace) {
    developer.log(
      'Could not read the launch link',
      name: 'fbu.links',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
