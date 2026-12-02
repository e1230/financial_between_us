import 'package:financial_between_us/core/theme/app_theme.dart';
import 'package:financial_between_us/features/app_update/data/dismissed_update_repository.dart';
import 'package:financial_between_us/features/app_update/domain/app_config.dart';
import 'package:financial_between_us/features/app_update/presentation/update_available_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fakes.dart';

void main() {
  Future<bool?> open(WidgetTester tester, AppConfig config, String tap) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showUpdateAvailableDialog(context, config),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tap));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('with updateUrl "Actualizar" returns true', (tester) async {
    const config = AppConfig(
      minBuild: 3,
      latestBuild: 4,
      latestVersion: '1.2.0',
      updateUrl: 'https://example.com/fbu.apk',
    );
    expect(await open(tester, config, 'Actualizar'), isTrue);
  });

  testWidgets('without updateUrl only "Ahora no" is offered', (tester) async {
    const config = AppConfig(
      minBuild: 3,
      latestBuild: 4,
      latestVersion: '1.2.0',
    );
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showUpdateAvailableDialog(context, config),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Hay una versión nueva (1.2.0)'), findsOneWidget);
    expect(find.text('Actualizar'), findsNothing);
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  test('DismissedUpdateRepository remembers the dismissed build', () async {
    final repository = DismissedUpdateRepository(FakeSharedPreferencesAsync());
    expect(await repository.read(), isNull);
    await repository.write(4);
    expect(await repository.read(), 4);
  });
}
