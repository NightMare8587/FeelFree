import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The one solid green on the screen: the focal point.
class SendOtpButton extends StatelessWidget {
  const SendOtpButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed ?? () {},
        child: Container(
          height: 40,
          alignment: Alignment.center,
          child: Text(
            'Send OTP',
            style: TextStyle(
              fontSize: 15,
              letterSpacing: .3,
              color: AppColors.base,
            ),
          ),
        ),
      ),
    );
  }
}
