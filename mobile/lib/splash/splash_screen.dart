import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../login/leaf_frame.dart';
import '../login/phone_field.dart';
import '../login/send_otp_button.dart';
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
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_total * 1000).round()),
  )..forward();

  @override
  void dispose() {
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
          animation: _clock,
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

            final treeLeft = lerpDouble(
              treeCenterLeft,
              treeSettledLeft,
              settle,
            )!;
            final treeTop = lerpDouble(treeCenterTop, treeSettledTop, settle)!;
            final treeScale = lerpDouble(1, settledScale, settle)!;
            final treeOpacity = rise * lerpDouble(1, .6, settle)!;

            final subCenterTop = groupTop + 165 * k;
            final subSettledTop =
                size.height - media.padding.bottom - 8 - 16 * k;
            final subTop = lerpDouble(subCenterTop, subSettledTop, settle)!;
            final subSize = lerpDouble(13 * k, 12, settle)!;
            final subOpacity = lerpDouble(.75, .5, settle)! * sub;

            return Stack(
              children: [
                Positioned.fill(
                  child: Opacity(opacity: loginName, child: const LeafFrame()),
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
                Positioned(
                  left: 0,
                  right: 0,
                  top: 148 * k,
                  child: Opacity(
                    opacity: loginName,
                    child: Text(
                      _appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Borel',
                        fontSize: 42,
                        color: AppColors.forest,
                        letterSpacing: .02 * 42,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 40,
                  top: 222 * k,
                  child: IgnorePointer(
                    ignoring: fieldIn < 1,
                    child: Opacity(opacity: fieldIn, child: const PhoneField()),
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 40,
                  top: 222 * k + 44 + 14,
                  child: IgnorePointer(
                    ignoring: buttonIn < 1,
                    child: Opacity(
                      opacity: buttonIn,
                      child: const SendOtpButton(),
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
