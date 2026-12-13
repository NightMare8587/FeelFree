import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../auth/auth_outcome.dart';
import '../auth/session.dart';
import '../login/leaf_frame.dart';
import '../login/login_panel.dart';
import '../theme/colors.dart';

const _appName = 'FeelFree';
const _subtitle = 'It all starts with a calm mind.';

/// Seconds. Everything on the splash is timed against this one clock.
const _total = 12.1;
const _riseStart = 0.3, _riseEnd = 4.1;
const _nameStart = 2.3, _nameEnd = 4.9;
const _subStart = 4.5, _subEnd = 6.8;
const _settleStart = 7.9, _settleEnd = 9.7;
const _nameFadeEnd = 9.1;

// Login stage: the name returns above, then the field, then the button.
const _loginNameStart = 9.9, _loginNameEnd = 11.3;
const _fieldStart = 10.4, _fieldEnd = 11.6;
const _buttonStart = 10.9, _buttonEnd = 12.1;

/// The design was drawn on a 260 x 520 frame; everything scales from that.
const _frameWidth = 260.0;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.signedInAs});

  /// Null for a logged-out user. Everyone sees the same splash; what comes
  /// after it depends on this.
  final AuthOutcome? signedInAs;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_total * 1000).round()),
  )..forward();

  /// 0 while on the login screen, 1 once the server has accepted the OTP.
  late final AnimationController _stage = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  /// A returning user whose onboarding is unfinished skips the login.
  /// (Onboarding complete has no screen yet, so it still shows the login.)
  bool get _skipsLogin => widget.signedInAs == AuthOutcome.onboardingIncomplete;

  void _onVerified(AuthOutcome outcome) {
    Session.save(outcome);
    // Only the incomplete-onboarding screen exists so far.
    if (outcome == AuthOutcome.onboardingIncomplete) _stage.forward();
  }

  @override
  void dispose() {
    _stage.dispose();
    _clock.dispose();
    super.dispose();
  }

  /// 0..1 progress of [curve] between two points on the clock, in seconds.
  double _phase(double from, double to, Curve curve) {
    final t = _clock.value * _total;
    final raw = ((t - from) / (to - from)).clamp(0.0, 1.0);
    return curve.transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final k = size.width / _frameWidth;

    return Scaffold(
      backgroundColor: AppColors.base,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: AnimatedBuilder(
          animation: Listenable.merge([_clock, _stage]),
          builder: (context, _) {
            final rise = _phase(
              _riseStart,
              _riseEnd,
              const Cubic(.3, 0, .2, 1),
            );
            final name = _phase(
              _nameStart,
              _nameEnd,
              const Cubic(0, 0, .58, 1),
            );
            final sub = _phase(_subStart, _subEnd, const Cubic(0, 0, .58, 1));
            final settle = _phase(
              _settleStart,
              _settleEnd,
              const Cubic(.45, 0, .2, 1),
            );
            final nameFade = _phase(
              _settleStart,
              _nameFadeEnd,
              Curves.easeInOut,
            );
            final loginName = _phase(
              _loginNameStart,
              _loginNameEnd,
              Curves.easeInOut,
            );
            final fieldIn = _phase(_fieldStart, _fieldEnd, Curves.easeInOut);
            final buttonIn = _phase(_buttonStart, _buttonEnd, Curves.easeInOut);

            final stage = const Cubic(.45, 0, .2, 1).transform(_stage.value);
            final loginOut = Curves.easeInOut.transform(
              (_stage.value / .5).clamp(0.0, 1.0),
            );

            // Centered group: tree, name, subtitle.
            final groupTop = (size.height - 181 * k) / 2;
            final treeSize = 110 * k;
            final treeCenterLeft = (size.width - treeSize) / 2;
            final treeCenterTop = groupTop;

            // Settled: small, top right, clear of the status bar.
            const settledScale = .34;
            final treeSettledLeft =
                size.width - 24 * k - treeSize * settledScale;
            final treeSettledTop = media.padding.top + 6;

            // Onboarding: centred, 30% down the screen, a little bigger.
            const onboardScale = .5;
            final onboardLeft = (size.width - treeSize * onboardScale) / 2;
            final onboardTop = size.height * .30 - treeSize * onboardScale / 2;

            // Logged out: centre -> top right (login) -> centre-top (after verify).
            // Returning, onboarding incomplete: centre -> centre-top, directly.
            final double treeLeft, treeTop, treeScale, treeOpacity;
            if (_skipsLogin) {
              treeLeft = lerpDouble(treeCenterLeft, onboardLeft, settle)!;
              treeTop = lerpDouble(treeCenterTop, onboardTop, settle)!;
              treeScale = lerpDouble(1, onboardScale, settle)!;
              treeOpacity = rise;
            } else {
              treeLeft = lerpDouble(
                lerpDouble(treeCenterLeft, treeSettledLeft, settle)!,
                onboardLeft,
                stage,
              )!;
              treeTop = lerpDouble(
                lerpDouble(treeCenterTop, treeSettledTop, settle)!,
                onboardTop,
                stage,
              )!;
              treeScale = lerpDouble(
                lerpDouble(1, settledScale, settle)!,
                onboardScale,
                stage,
              )!;
              treeOpacity =
                  rise * lerpDouble(lerpDouble(1, .6, settle)!, 1, stage)!;
            }

            final subCenterTop = groupTop + 165 * k;
            final subSettledTop =
                size.height - media.padding.bottom - 8 - 16 * k;
            final subTop = lerpDouble(subCenterTop, subSettledTop, settle)!;
            final subSize = lerpDouble(13 * k, 12, settle)!;
            final subOpacity = lerpDouble(.75, .5, settle)! * sub;

            return Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: _skipsLogin ? settle : loginName,
                    child: const LeafFrame(),
                  ),
                ),
                Positioned(
                  left: treeLeft,
                  top: treeTop,
                  width: treeSize,
                  height: treeSize,
                  child: Transform.scale(
                    scale: treeScale,
                    alignment: Alignment.topLeft,
                    child: Opacity(
                      opacity: treeOpacity,
                      child: Transform.scale(
                        scale: lerpDouble(.55, 1, rise)!,
                        alignment: const Alignment(0, .8),
                        child: SvgPicture.asset(
                          'assets/images/banyan.svg',
                          fit: BoxFit.contain,
                          semanticsLabel: 'FeelFree',
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: groupTop + 121 * k,
                  child: Opacity(
                    opacity: name * (1 - nameFade),
                    child: Text(
                      _appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Borel',
                        fontSize: 26 * k,
                        color: AppColors.forest,
                        letterSpacing: lerpDouble(.06, .02, name)! * 26 * k,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: subTop,
                  child: Opacity(
                    opacity: subOpacity,
                    child: Text(
                      _subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: subSize,
                        letterSpacing: .04 * subSize,
                        color: AppColors.forest,
                      ),
                    ),
                  ),
                ),
                if (!_skipsLogin)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: _stage.value > 0,
                      child: Opacity(
                        opacity: 1 - loginOut,
                        child: LoginPanel(
                          nameOpacity: loginName,
                          fieldOpacity: fieldIn,
                          buttonOpacity: buttonIn,
                          onVerified: _onVerified,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
