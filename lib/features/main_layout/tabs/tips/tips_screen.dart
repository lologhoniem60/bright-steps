import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/strings_manager.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      appBar: AppBar(
        title: Text(
          StringsManager.tips,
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
      body: Center(
        child: Text(
          StringsManager.tips,
          style: TextStyle(
            color: ColorsManager.blue,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
