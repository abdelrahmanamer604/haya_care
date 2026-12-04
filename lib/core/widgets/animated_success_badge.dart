import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:lottie/lottie.dart';

class AnimatedSuccessBadge extends StatelessWidget {
  const AnimatedSuccessBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110.r,
      height: 110.r,
      child: Lottie.asset(
        AppAssets.animSuccess,
        repeat: false,
        fit: BoxFit.contain,
      ),
    );
  }
}
