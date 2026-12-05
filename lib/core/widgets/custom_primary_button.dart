import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../resources/colors_manager.dart';

class CustomPrimaryButton extends StatelessWidget {
  const CustomPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
    this.arrow = false,
  });

  final String label;
  final VoidCallback onPressed;
  final double height;
  final bool arrow;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: height.h,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: ColorsManager.blue,
        shape: const StadiumBorder(),
        textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label),
          if (arrow) ...[
            SizedBox(width: 8.w),
            Icon(Icons.arrow_forward_rounded, size: 18.r),
          ],
        ],
      ),
    ),
  );
}
