import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../core/resources/colors_manager.dart';
import 'font_manager.dart';
import 'styles_manager.dart';

class ThemeManager {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ColorsManager.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ColorsManager.blue,
          primary: ColorsManager.blue,
          secondary: ColorsManager.cyan,
          surface: ColorsManager.white,
        ),
        fontFamily: FontConstants.fontFamily,
        textTheme: TextTheme(
          bodyLarge: getRegularStyle(color: ColorsManager.ink, fontSize: FontSize.s16.sp),
          bodyMedium: getRegularStyle(color: ColorsManager.ink, fontSize: FontSize.s14.sp),
          bodySmall: getRegularStyle(color: ColorsManager.muted, fontSize: FontSize.s12.sp),
          titleMedium: getMediumStyle(color: ColorsManager.ink, fontSize: FontSize.s16.sp),
          titleLarge: getBoldStyle(color: ColorsManager.navy, fontSize: FontSize.s22.sp),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: ColorsManager.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 12.h),
          hintStyle: getRegularStyle(color: ColorsManager.muted, fontSize: FontSize.s13.sp),
          labelStyle: getRegularStyle(color: ColorsManager.muted, fontSize: FontSize.s13.sp),
          errorStyle: getRegularStyle(color: Colors.red, fontSize: FontSize.s12.sp),
          prefixIconColor: ColorsManager.ink,
          suffixIconColor: ColorsManager.muted,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.r),
            borderSide: const BorderSide(color: ColorsManager.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.r),
            borderSide: const BorderSide(color: ColorsManager.blue, width: 1.4),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.r),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.r),
            borderSide: const BorderSide(color: Colors.red, width: 1.4),
          ),
        ),
      );
}
