import 'package:financial_between_us/core/platform/app_settings.dart';
import 'package:financial_between_us/core/theme/app_theme.dart';
import 'package:financial_between_us/features/app_update/domain/app_config.dart';
import 'package:financial_between_us/features/app_update/presentation/update_required_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAppSettings implements AppSettings {
  final List<String> opened = [];

  @override
  Future<void> open() async {}

  @override
  Future<void> openUrl(String url) async => opened.add(url);
}

void main() {
  Future<_FakeAppSettings> pump(WidgetTester tester, AppConfig config) async {
    final settings = _FakeAppSettings();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSettingsProvider.overrideWithValue(settings)],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: UpdateRequiredScreen(config: config),
        ),
      ),
    );
    return settings;
  }

  testWidgets('with updateUrl it offers the download', (tester) async {
    final settings = await pump(
      tester,
      const AppConfig(
        minBuild: 3,
        latestBuild: 3,
        latestVersion: '1.1.0',
        updateUrl: 'https://example.com/fbu.apk',
        message: 'Cambios en las cuentas',
      ),
    );

    expect(find.text('Actualización necesaria'), findsOneWidget);
    expect(
      find.text(
        'Esta versión ya no funciona. Instala la 1.1.0 para seguir usando '
        'la app.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cambios en las cuentas'), findsOneWidget);
    expect(
      find.text('Pídele el APK nuevo a quien administra la app'),
      findsNothing,
    );

    await tester.tap(find.text('Descargar actualización'));
    await tester.pump();
    expect(settings.opened, ['https://example.com/fbu.apk']);
  });

  testWidgets('without updateUrl it asks for the new APK', (tester) async {
    await pump(
      tester,
      const AppConfig(minBuild: 3, latestBuild: 3, latestVersion: '1.1.0'),
    );

    expect(find.text('Descargar actualización'), findsNothing);
    expect(
      find.text('Pídele el APK nuevo a quien administra la app'),
      findsOneWidget,
    );
  });
}
