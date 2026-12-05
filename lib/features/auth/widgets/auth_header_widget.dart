import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';

class AuthHeaderWidget extends StatelessWidget {
  const AuthHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 210.r,
          height: 210.r,
          child: Image.asset(
            AssetsManager.appLogo,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          StringsManager.appTagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ColorsManager.sky,
            fontSize: 19.sp,
            fontWeight: FontWeight.w500,
            height: 1.15,
          ),
        ),
        SizedBox(height: 28.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ColorsManager.navy,
            fontSize: 26.sp,
            height: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ColorsManager.sky,
            fontSize: 18.sp,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}
