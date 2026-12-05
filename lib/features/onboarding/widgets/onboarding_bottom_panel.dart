import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/colors_manager.dart';
import 'curved_panel_clipper.dart';

class OnboardingBottomPanel extends StatelessWidget {
  const OnboardingBottomPanel({
    super.key,
    required this.pageIndex,
    required this.pageCount,
    required this.panelHeight,
    required this.onNext,
  });

  final int pageIndex;
  final int pageCount;
  final double panelHeight;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: panelHeight,
      width: double.infinity,
      child: ClipPath(
        clipper: const CurvedPanelClipper(),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ColorsManager.figmaIceBlue, ColorsManager.figmaMintSurface],
            ),
            border: Border(
              top: BorderSide(color: ColorsManager.figmaSkySurface, width: 1.2),
            ),
          ),
          padding: EdgeInsets.fromLTRB(28.w, 36.h, 28.w, 30.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pageCount, (index) {
                  final active = index == pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.symmetric(horizontal: 5.w),
                    width: active ? 12.r : 9.r,
                    height: active ? 12.r : 9.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? ColorsManager.navy : ColorsManager.sky,
                    ),
                  );
                }),
              ),
              const Spacer(),
              SizedBox(
                width: 270.w,
                height: 54.h,
                child: FilledButton(
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.navy,
                    shape: const StadiumBorder(),
                    textStyle: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        pageIndex == pageCount - 1 ? 'Get Started' : 'Next',
                      ),
                      if (pageIndex == pageCount - 1) ...[
                        SizedBox(width: 8.w),
                        Icon(Icons.arrow_forward_rounded, size: 19.r),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
