import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../kids_profile/kids_profile_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), _goNext);
  }

  Future<void> _goNext() async {
    _timer?.cancel();
    if (!mounted) return;
    final bool onboardingSeen = PrefsManager.isOnboardingSeen();
    if (!onboardingSeen) {
      Navigator.pushReplacementNamed(context, Routes.onboardingRoute);
      return;
    }

    final parentId = PrefsManager.getParentId();
    if (PrefsManager.isRememberMe() &&
        PrefsManager.isTokenValid() &&
        parentId != null) {
      final result = await KidsProfileService.fetchChildrenByParent(parentId);
      if (!mounted) return;
      if (!result.isSuccess) {
        await PrefsManager.clearUserData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.errorMessage ??
                  'Unable to connect to the server. Please sign in again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
        return;
      }
      if (result.children.isEmpty) {
        Navigator.pushReplacementNamed(context, Routes.kidsProfileRoute);
      } else {
        Navigator.pushReplacementNamed(
          context,
          Routes.selectChildRoute,
          arguments: result.children,
        );
      }
      return;
    }

    Navigator.pushReplacementNamed(context, Routes.loginRoute);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                child: TextButton(
                  onPressed: _goNext,
                  child: Text(
                    StringsManager.skip,
                    style: TextStyle(
                      color: ColorsManager.blue,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.appLogo,
                      height: 320.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 54.h),
                    CupertinoActivityIndicator(
                      radius: 18.r > 0 ? 18.r : 16,
                      color: ColorsManager.blue,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
