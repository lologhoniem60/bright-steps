import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/custom_primary_button.dart';

class PasswordResetSuccessScreen extends StatelessWidget {
  const PasswordResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 22.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AssetsManager.passwordResetSuccessfully,
                height: 200.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 34.h),
              Text(
                StringsManager.passwordResetSuccessTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                StringsManager.passwordResetSuccessSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.sky,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 44.h),
              CustomPrimaryButton(
                label: StringsManager.continueToSignIn,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    Routes.loginRoute,
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
