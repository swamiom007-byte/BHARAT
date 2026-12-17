import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/main.dart';

void main() {
  testWidgets('offline creative tools explain local outputs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BharatAiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Offline creative tools').first);
    await tester.pumpAndSettle();

    expect(find.text('Create illustrated PNG'), findsOneWidget);
    expect(find.text('Create 5-second silent MP4'), findsOneWidget);
    expect(find.text('Record your voice on this phone'), findsOneWidget);
    expect(
      find.textContaining('Nothing is uploaded.'),
      findsOneWidget,
    );
  });
}
