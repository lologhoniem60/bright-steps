import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/prefs_manager/prefs_manager.dart';
import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/routes_manager.dart';
import '../../../../core/resources/strings_manager.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await PrefsManager.clearUserData();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.loginRoute,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      appBar: AppBar(
        title: Text(
          StringsManager.more,
          style: TextStyle(
            color: ColorsManager.navy,
            fontWeight: FontWeight.w800,
            fontSize: 22.sp,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 54.h,
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.childrenListRoute),
                icon: Icon(Icons.switch_account_rounded, size: 22.r),
                label: Text(
                  StringsManager.switchChildProfile,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: ColorsManager.blue,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54.h,
              child: OutlinedButton.icon(
                onPressed: () => _signOut(context),
                icon: Icon(Icons.logout_rounded, color: Colors.red, size: 22.r),
                label: Text(
                  StringsManager.signOut,
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 1.2),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
