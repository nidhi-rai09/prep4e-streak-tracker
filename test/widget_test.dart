import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prep4e_streak/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Prep4E app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const Prep4EApp());

    // Wait for saved preferences to load.
    await tester.pumpAndSettle();

    expect(find.text('Prep4E'), findsOneWidget);
    expect(find.text('I Practised Today'), findsOneWidget);
  });
}