import 'package:flutter_test/flutter_test.dart';
import 'package:feelfree/main.dart';

void main() {
  testWidgets('splash plays through to the settled state', (tester) async {
    await tester.pumpWidget(const FeelFreeApp());
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('It all starts with a calm mind.'), findsOneWidget);
  });
}
