import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../resources/assets_manager.dart';
import '../resources/colors_manager.dart';
import '../resources/strings_manager.dart';

class FigmaBottomNavBar extends StatelessWidget {
  const FigmaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
        border: Border(
          top: BorderSide(
            color: ColorsManager.figmaDropShadow.withValues(alpha: 0.18),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow.withValues(alpha: 0.22),
            offset: Offset(0, -3.h),
            blurRadius: 8.r,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 6.h),
          child: Row(
            children: [
              _NavItem(
                iconAsset: AssetsManager.figmaNavHomeBlue,
                label: StringsManager.home,
                isActive: currentIndex == 0,
                iconSize: 34.r,
                onTap: () => onTap(0),
              ),
              _NavItem(
                iconAsset: AssetsManager.figmaNavTipsBulb,
                label: StringsManager.tips,
                isActive: currentIndex == 1,
                iconSize: 36.r,
                onTap: () => onTap(1),
              ),
              _NavItem(
                iconAsset: AssetsManager.figmaNavFaqBox,
                label: StringsManager.faq,
                isActive: currentIndex == 2,
                iconSize: 36.r,
                onTap: () => onTap(2),
              ),
              _NavItem(
                iconAsset: AssetsManager.figmaNavMoreDots,
                label: StringsManager.more,
                isActive: currentIndex == 3,
                iconSize: 34.r,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.iconAsset,
    required this.label,
    required this.isActive,
    required this.iconSize,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final bool isActive;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 38.h,
              child: Center(
                child: Image.asset(
                  iconAsset,
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: 3.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 3.5.h,
              width: isActive ? 48.w : 0,
              decoration: BoxDecoration(
                color: ColorsManager.figmaSlotActive,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
