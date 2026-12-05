import 'package:bright_steps/core/prefs_manager/prefs_manager.dart';
import 'package:bright_steps/core/resources/strings_manager.dart';
import 'package:bright_steps/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('BrightStepsApp renders splash screen and navigates', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.init();

    await tester.pumpWidget(const BrightStepsApp());
    expect(find.text(StringsManager.skip), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
  });
}
