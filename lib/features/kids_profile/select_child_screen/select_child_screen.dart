import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/child_model.dart';
import '../kids_profile_service.dart';

class SelectChildScreen extends StatefulWidget {
  const SelectChildScreen({super.key, this.initialChildren});

  final List<ChildModel>? initialChildren;

  @override
  State<SelectChildScreen> createState() => _SelectChildScreenState();
}

class _SelectChildScreenState extends State<SelectChildScreen> {
  List<ChildModel> _children = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialChildren != null && widget.initialChildren!.isNotEmpty) {
      _children = widget.initialChildren!;
    } else {
      _loadChildren();
    }
  }

  Future<void> _loadChildren() async {
    final parentId = PrefsManager.getParentId();
    if (parentId == null) return;

    setState(() => _isLoading = true);
    final children = await KidsProfileService.getChildrenByParent(parentId);
    if (!mounted) return;
    setState(() {
      _children = children;
      _isLoading = false;
    });
  }

  Future<void> _selectAndEnter(ChildModel child) async {
    await KidsProfileService.selectChild(child);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.homeRoute);
  }

  Future<void> _addChild() async {
    await Navigator.pushNamed(context, Routes.kidsProfileRoute);
    if (!mounted) return;
    await _loadChildren();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addChild,
        backgroundColor: ColorsManager.navy,
        foregroundColor: ColorsManager.white,
        icon: Icon(Icons.add_rounded, size: 22.r),
        label: Text(
          StringsManager.addChild,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.sp),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 22.h),
          child: Column(
            children: [
              SizedBox(height: 14.h),
              Image.asset(AssetsManager.appLogo, height: 54.h),
              SizedBox(height: 22.h),
              Text(
                StringsManager.selectChild,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                StringsManager.selectChildSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.sky,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 30.h),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : GridView.builder(
                        padding: EdgeInsets.only(bottom: 92.h),
                        itemCount: _children.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 18.w,
                          mainAxisSpacing: 18.h,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (context, index) {
                          final child = _children[index];
                          final avatarAsset =
                              AssetsManager.assetFromAvatarId(child.avatarId);
                          final displayName =
                              (child.name != null && child.name!.trim().isNotEmpty)
                                  ? child.name!.trim()
                                  : StringsManager.childProfile;

                          return GestureDetector(
                            onTap: () => _selectAndEnter(child),
                            child: Container(
                              decoration: BoxDecoration(
                                color: ColorsManager.paleBlue,
                                borderRadius: BorderRadius.circular(22.r),
                                border: Border.all(
                                  color: ColorsManager.border
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              padding: EdgeInsets.all(16.r),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 48.r,
                                    backgroundColor: ColorsManager.white,
                                    backgroundImage: AssetImage(avatarAsset),
                                  ),
                                  SizedBox(height: 14.h),
                                  Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: ColorsManager.navy,
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
