import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';

import '../auth/auth_outcome.dart';
import '../theme/colors.dart';
import 'otp_field.dart';
import 'phone_field.dart';
import 'primary_button.dart';

enum _Step { phone, otp }

/// The title, the input, the button and the two quiet links.
/// The input area swaps between the phone number and the six OTP boxes
/// without moving anything else.
class LoginPanel extends StatefulWidget {
  const LoginPanel({
    super.key,
    required this.nameOpacity,
    required this.fieldOpacity,
    required this.buttonOpacity,
    required this.onVerified,
  });

  final double nameOpacity, fieldOpacity, buttonOpacity;

  /// Called when the server accepts the OTP, with what it says happens next.
  final ValueChanged<AuthOutcome> onVerified;

  @override
  State<LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends State<LoginPanel> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  Country _country = Country.parse('IN');
  _Step _step = _Step.phone;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _phone.addListener(_rebuild);
    _otp.addListener(_rebuild);
  }

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  /// No client-side validation: the server decides whether the number is good.
  /// The backend is not wired yet, so this stands in for the request.
  Future<void> _requestOtp() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _sendOtp() async {
    setState(() => _busy = true);
    await _requestOtp();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _otp.clear();
      _step = _Step.otp;
    });
  }

  /// The backend is not wired yet: this stands in for the verify request.
  /// The server decides the outcome; for now it always says onboarding is incomplete.
  Future<AuthOutcome> _verifyOtp() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return AuthOutcome.onboardingIncomplete;
  }

  Future<void> _verify() async {
    setState(() => _busy = true);
    final outcome = await _verifyOtp();
    if (!mounted) return;
    setState(() => _busy = false);
    widget.onVerified(outcome);
  }

  Future<void> _resendOtp() async {
    _otp.clear();
    await _requestOtp();
  }

  void _changeNumber() {
    _otp.clear();
    setState(() => _step = _Step.phone);
  }

  @override
  Widget build(BuildContext context) {
    final otpStep = _step == _Step.otp;

    VoidCallback? action;
    if (otpStep) {
      if (_otp.text.length == otpLength && !_busy) action = _verify;
    } else if (_phone.text.isNotEmpty && !_busy) {
      action = _sendOtp;
    }

    // Keep the group centred in the space above the keyboard.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(40, 0, 40, keyboard),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Opacity(
              opacity: widget.nameOpacity,
              child: Text(
                'FeelFree',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Borel',
                  fontSize: 46,
                  color: AppColors.forest,
                  letterSpacing: .02 * 46,
                ),
              ),
            ),
            const SizedBox(height: 40),
            IgnorePointer(
              ignoring: widget.fieldOpacity < 1,
              child: Opacity(
                opacity: widget.fieldOpacity,
                child: SizedBox(
                  height: 46,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: otpStep
                        ? OtpField(key: const ValueKey('otp'), controller: _otp)
                        : PhoneField(
                            key: const ValueKey('phone'),
                            controller: _phone,
                            country: _country,
                            onCountryChanged: (c) =>
                                setState(() => _country = c),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            IgnorePointer(
              ignoring: widget.buttonOpacity < 1,
              child: Opacity(
                opacity: widget.buttonOpacity,
                child: PrimaryButton(
                  label: otpStep ? 'Verify OTP' : 'Send OTP',
                  onPressed: action,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Always laid out, so nothing above shifts when the links appear.
            IgnorePointer(
              ignoring: !otpStep || widget.buttonOpacity < 1,
              child: Opacity(
                opacity: widget.buttonOpacity,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 350),
                  opacity: otpStep ? 1 : 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuietLink('Change Number', onTap: _changeNumber),
                      _QuietLink('Resend OTP', onTap: _resendOtp),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Smaller than the button text (15), and quieter.
class _QuietLink extends StatelessWidget {
  const _QuietLink(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.forest.withValues(alpha: .85),
          ),
        ),
      ),
    );
  }
}
