import 'package:financial_between_us/core/theme/app_theme.dart';
import 'package:financial_between_us/features/events/presentation/events_screen.dart';
import 'package:financial_between_us/features/events/presentation/new_event_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view
    ..physicalSize = const Size(360, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: screen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the Eventos tab shows "Muy pronto"', (tester) async {
    await _pump(tester, const EventsScreen());

    expect(find.text('Eventos'), findsOneWidget);
    expect(find.text('Muy pronto'), findsOneWidget);
    expect(
      find.text('Pronto podrás organizar los eventos de tu grupo.'),
      findsOneWidget,
    );
  });

  testWidgets('"Nuevo evento" shows "Muy pronto" and closes with ×', (
    tester,
  ) async {
    await _pump(tester, const NewEventScreen());

    expect(find.text('Nuevo evento'), findsOneWidget);
    expect(find.text('Muy pronto'), findsOneWidget);
    expect(find.byTooltip('Cerrar'), findsOneWidget);
  });
}
