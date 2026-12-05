import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/colors_manager.dart';
import '../../../models/onboarding_model.dart';

class OnboardingContentWidget extends StatelessWidget {
  const OnboardingContentWidget({
    super.key,
    required this.data,
  });

  final OnboardingModel data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 26.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 290.h),
              child: SizedBox(
                width: double.infinity,
                child: Image.asset(data.image, fit: BoxFit.contain),
              ),
            ),
          ),
          SizedBox(height: 18.h),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsManager.navy,
              fontSize: 28.sp,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsManager.sky,
              fontSize: 16.sp,
              height: 1.15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
