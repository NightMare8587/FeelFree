import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The one solid green on the screen: the focal point.
class SendOtpButton extends StatelessWidget {
  const SendOtpButton({super.key, required this.k, this.onPressed});

  final double k;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forest,
      borderRadius: BorderRadius.circular(14 * k),
      child: InkWell(
        borderRadius: BorderRadius.circular(14 * k),
        onTap: onPressed ?? () {},
        child: Container(
          height: 38 * k,
          alignment: Alignment.center,
          child: Text(
            'Send OTP',
            style: TextStyle(
              fontSize: 15 * k,
              letterSpacing: .02 * 15 * k,
              color: AppColors.base,
            ),
          ),
        ),
      ),
    );
  }
}
