import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/strings_manager.dart';

class ChooseAvatarBottomSheet extends StatefulWidget {
  const ChooseAvatarBottomSheet({
    super.key,
    required this.selectedAvatar,
    required this.onAvatarSelected,
    required this.onContinue,
  });

  final String selectedAvatar;
  final ValueChanged<String> onAvatarSelected;
  final VoidCallback onContinue;

  @override
  State<ChooseAvatarBottomSheet> createState() => _ChooseAvatarBottomSheetState();
}

class _ChooseAvatarBottomSheetState extends State<ChooseAvatarBottomSheet> {
  late String _currentSelected;

  static const List<String> _avatars = [
    AssetsManager.avatar1,
    AssetsManager.avatar2,
    AssetsManager.avatar3,
    AssetsManager.avatar4,
    AssetsManager.avatar5,
    AssetsManager.avatar6,
  ];

  @override
  void initState() {
    super.initState();
    _currentSelected = widget.selectedAvatar;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorsManager.figmaIceBlue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 26.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: ColorsManager.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              const Expanded(child: Divider(color: ColorsManager.sky, thickness: 1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  StringsManager.chooseAccountPicture,
                  style: TextStyle(
                    color: ColorsManager.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: ColorsManager.sky, thickness: 1)),
            ],
          ),
          SizedBox(height: 22.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _avatars.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 18.w,
              mainAxisSpacing: 18.h,
            ),
            itemBuilder: (context, index) {
              final avatar = _avatars[index];
              final isSelected = avatar == _currentSelected;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _currentSelected = avatar;
                  });
                  widget.onAvatarSelected(avatar);
                },
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: ColorsManager.blue, width: 3)
                            : null,
                      ),
                      child: CircleAvatar(
                        radius: 50.r,
                        backgroundColor: Colors.white,
                        backgroundImage: AssetImage(avatar),
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: 2.h,
                        right: 2.w,
                        child: Icon(
                          Icons.check_rounded,
                          color: ColorsManager.ink,
                          size: 22.r,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 26.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onContinue();
              },
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.navy,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    StringsManager.continueText,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17.sp),
                  ),
                  SizedBox(width: 8.w),
                  Icon(Icons.arrow_forward_rounded, size: 20.r),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
