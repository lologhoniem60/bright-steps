import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../resources/colors_manager.dart';
import '../resources/strings_manager.dart';

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: ColorsManager.muted, thickness: .7)),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        child: Text(
          StringsManager.or,
          style: TextStyle(fontSize: 14.sp, color: ColorsManager.ink),
        ),
      ),
      const Expanded(child: Divider(color: ColorsManager.muted, thickness: .7)),
    ],
  );
}
