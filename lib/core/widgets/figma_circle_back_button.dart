import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../resources/colors_manager.dart';

class FigmaCircleBackButton extends StatelessWidget {
  const FigmaCircleBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.maybePop(context),
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: ColorsManager.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.chevron_left_rounded,
          color: ColorsManager.black,
          size: 24.r,
        ),
      ),
    );
  }
}
