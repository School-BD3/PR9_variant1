import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_preferences_manager/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Preferences app displays the settings sections', (tester) async {
    await tester.pumpWidget(const PreferencesApp());
    await tester.pumpAndSettle();

    expect(find.text('Менеджер налаштувань'), findsOneWidget);
    expect(find.text('Профіль користувача'), findsOneWidget);
    expect(find.text('Вигляд'), findsOneWidget);

    // The notifications section is below the initial viewport.
    await tester.scrollUntilVisible(
      find.text('Сповіщення'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Сповіщення'), findsOneWidget);
  });

  testWidgets('User can add a favorite category', (tester) async {
    await tester.pumpWidget(const PreferencesApp());
    await tester.pumpAndSettle();

    // Scroll to the categories section before looking for its input field.
    await tester.scrollUntilVisible(
      find.text('Улюблені категорії'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final categoryField = find.byWidgetPredicate(
      (widget) => widget is TextField &&
          widget.decoration?.labelText == 'Нова категорія',
    );
    expect(categoryField, findsOneWidget);

    await tester.enterText(categoryField, 'Навчання');
    await tester.tap(find.byTooltip('Додати'));
    await tester.pumpAndSettle();

    expect(find.text('Навчання'), findsOneWidget);
  });
}
