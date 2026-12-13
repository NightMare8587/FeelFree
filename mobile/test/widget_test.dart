import 'package:flutter_test/flutter_test.dart';
import 'package:feelfree/main.dart';

void main() {
  testWidgets('splash settles, then the login screen appears', (tester) async {
    await tester.pumpWidget(const FeelFreeApp());
    await tester.pump(const Duration(seconds: 13));
    expect(find.text('It all starts with a calm mind.'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
  });
}
