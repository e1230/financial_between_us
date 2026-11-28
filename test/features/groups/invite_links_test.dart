import 'dart:async';

import 'package:financial_between_us/core/startup/app_startup.dart';
import 'package:financial_between_us/features/groups/data/invite_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeLinkSource implements InviteLinkSource {
  _FakeLinkSource(this.initial);

  final String? initial;
  final StreamController<String> controller = StreamController.broadcast();

  @override
  Future<String?> initialLink() async => initial;

  @override
  Stream<String> get links => controller.stream;
}

void main() {
  ProviderContainer containerWith(_FakeLinkSource source) {
    final container = ProviderContainer(
      overrides: [
        appStartupProvider.overrideWith((ref) async {}),
        inviteLinkSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('the launch link becomes a pending invitation, taken once', () async {
    final container = containerWith(
      _FakeLinkSource('https://fbu.example.dev/g/gab-3333'),
    );
    await container.read(inviteLinksSetupProvider.future);

    final pending = container.read(pendingInviteProvider.notifier);
    expect(pending.take(), 'GAB-3333');
    expect(pending.take(), isNull);
  });

  test('links that arrive later are handled; others are ignored', () async {
    final source = _FakeLinkSource(null);
    final container = containerWith(source);
    await container.read(inviteLinksSetupProvider.future);
    expect(container.read(pendingInviteProvider), isNull);

    source.controller.add('https://fbu.example.dev/balances');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(pendingInviteProvider), isNull);

    source.controller.add('https://fbu.example.dev/g/GCC-4444');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(pendingInviteProvider), 'GCC-4444');
  });
}
