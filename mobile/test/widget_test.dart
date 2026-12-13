import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feelfree/auth/auth_outcome.dart';
import 'package:feelfree/login/login_panel.dart';
import 'package:feelfree/login/otp_field.dart';
import 'package:feelfree/login/primary_button.dart';
import 'package:feelfree/main.dart';

Finder _button(String label) => find.widgetWithText(PrimaryButton, label);

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<PrimaryButton>(_button(label)).onPressed != null;

void main() {
  testWidgets('splash settles, then the login screen appears', (tester) async {
    await tester.pumpWidget(const FeelFreeApp());
    await tester.pump(); // the animation clock starts on the first frame
    await tester.pump(const Duration(seconds: 13));
    expect(find.text('It all starts with a calm mind.'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
  });

  testWidgets('phone, then OTP, then verify', (tester) async {
    await tester.pumpWidget(const FeelFreeApp());
    await tester.pump(); // the animation clock starts on the first frame
    await tester.pump(const Duration(seconds: 13));

    // Send OTP is disabled until anything is typed. No other validation.
    expect(_enabled(tester, 'Send OTP'), isFalse);
    await tester.enterText(find.byType(TextField), '1');
    await tester.pump();
    expect(_enabled(tester, 'Send OTP'), isTrue);

    // The server decides: the field becomes six OTP boxes.
    await tester.tap(_button('Send OTP'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Verify OTP'), findsOneWidget);
    expect(find.text('Change Number'), findsOneWidget);
    expect(find.text('Resend OTP'), findsOneWidget);
    expect(_enabled(tester, 'Verify OTP'), isFalse);

    // Verify OTP only enables once all six digits are in.
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(_enabled(tester, 'Verify OTP'), isFalse);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(_enabled(tester, 'Verify OTP'), isTrue);
    expect(otpLength, 6);

    // Change Number goes back to the phone field, number kept.
    await tester.tap(find.text('Change Number'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('verified with onboarding incomplete: the login fades away', (
    tester,
  ) async {
    await tester.pumpWidget(const FeelFreeApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 13));
    await tester.enterText(find.byType(TextField), '1');
    await tester.pump();
    await tester.tap(_button('Send OTP'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(_button('Verify OTP'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 3));

    final fade = tester.widget<Opacity>(
      find
          .ancestor(of: find.byType(LoginPanel), matching: find.byType(Opacity))
          .first,
    );
    expect(fade.opacity, 0);
    // The subtitle and the leaves stay.
    expect(find.text('It all starts with a calm mind.'), findsOneWidget);
  });

  testWidgets('returning user with onboarding incomplete skips the login', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FeelFreeApp(signedInAs: AuthOutcome.onboardingIncomplete),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 13));
    expect(find.byType(LoginPanel), findsNothing);
    expect(find.text('It all starts with a calm mind.'), findsOneWidget);
  });
}
