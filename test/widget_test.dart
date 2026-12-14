import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swagportal/app/service_locator.dart';
import 'package:swagportal/main.dart';

void main() {
  testWidgets('SwagHubApp smoke test', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    await tester.pumpWidget(const SwagHubApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('SwagHub'), findsWidgets);
  });
}
