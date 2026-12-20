import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/prefs_manager/prefs_manager.dart';
import '../../../../core/resources/assets_manager.dart';
import '../../../../core/resources/colors_manager.dart';
import '../../../../core/resources/routes_manager.dart';
import '../../../../core/resources/strings_manager.dart';
import '../../../../models/child_model.dart';
import '../../../kids_profile/kids_profile_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ChildModel? _child;

  @override
  void initState() {
    super.initState();
    _loadCachedChild();
    _fetchChild();
  }

  void _loadCachedChild() {
    final childId = PrefsManager.getChildId();
    final parentId = PrefsManager.getParentId();
    if (childId != null && parentId != null) {
      _child = ChildModel(
        childId: childId,
        name: PrefsManager.getChildName(),
        gender: PrefsManager.getChildGender(),
        birthDate: PrefsManager.getChildBirthDate(),
        avatarId: PrefsManager.getChildAvatarId(),
        parentId: parentId,
      );
    }
  }

  Future<void> _fetchChild() async {
    final parentId = PrefsManager.getParentId();
    if (parentId == null) return;
    final children = await KidsProfileService.getChildrenByParent(parentId);
    if (!mounted) return;
    final selected = KidsProfileService.resolveSelectedChild(children);
    if (selected != null) {
      setState(() {
        _child = selected;
      });
    }
  }

  Future<void> _openChildProfile() async {
    final updated = await Navigator.pushNamed(
      context,
      Routes.childProfileDashboardRoute,
      arguments: _child,
    );
    if (!mounted) return;
    if (updated is ChildModel) {
      setState(() {
        _child = updated;
      });
    } else {
      await _fetchChild();
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarAsset = AssetsManager.assetFromAvatarId(_child?.avatarId);
    final childName = _child?.name?.trim();
    final welcomeTitle = (childName != null && childName.isNotEmpty)
        ? '${StringsManager.welcome}, $childName'
        : StringsManager.welcome;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              decoration: BoxDecoration(
                color: ColorsManager.figmaSkySurface,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(27.r)),
              ),
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(AssetsManager.appLogo, height: 36.h),
                      Stack(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            color: ColorsManager.blue,
                            size: 28.r,
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 9.r,
                              height: 9.r,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF5252),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(avatarAsset, height: 88.h),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              welcomeTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorsManager.navy,
                                fontSize: 30.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              StringsManager.welcomeQuote,
                              style: TextStyle(
                                color: ColorsManager.sky,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  TextField(
                    style: TextStyle(fontSize: 15.sp, color: ColorsManager.navy),
                    decoration: InputDecoration(
                      hintText: StringsManager.search,
                      hintStyle: TextStyle(fontSize: 14.sp, color: ColorsManager.sky),
                      prefixIcon: Icon(Icons.search, color: ColorsManager.navy, size: 22.r),
                      filled: true,
                      fillColor: ColorsManager.figmaIceBlue,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: const BorderSide(color: ColorsManager.figmaSkySurface, width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: const BorderSide(color: ColorsManager.blue, width: 1.6),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 1.12,
                    children: [
                      _buildCategoryCard(
                        title: StringsManager.childProfile,
                        subtitle: StringsManager.trackCondition,
                        image: avatarAsset,
                        bgColor: ColorsManager.figmaIceBlue,
                        textColor: ColorsManager.navy,
                        subTextColor: ColorsManager.sky,
                        onTap: _openChildProfile,
                      ),
                      _buildCategoryCard(
                        title: StringsManager.doctors,
                        subtitle: StringsManager.chooseDoctor,
                        image: AssetsManager.doctors,
                        bgColor: const Color(0xFFFDE8EC),
                        textColor: ColorsManager.navy,
                        subTextColor: ColorsManager.sky,
                        onTap: () =>
                            Navigator.pushNamed(context, Routes.doctorsRoute),
                      ),
                      _buildCategoryCard(
                        title: StringsManager.games,
                        subtitle: StringsManager.interactiveGames,
                        image: AssetsManager.games,
                        bgColor: ColorsManager.figmaWarmCream,
                        textColor: ColorsManager.navy,
                        subTextColor: ColorsManager.sky,
                        onTap: () => Navigator.pushNamed(context, Routes.gamesRoute),
                      ),
                      _buildCategoryCard(
                        title: StringsManager.childAssessment,
                        subtitle: StringsManager.assessSkills,
                        image: AssetsManager.childAssessment,
                        bgColor: ColorsManager.figmaMintSurface,
                        textColor: ColorsManager.navy,
                        subTextColor: ColorsManager.sky,
                        onTap: () => Navigator.pushNamed(context, Routes.childAssessmentRoute, arguments: _child),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  Container(
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaReviewSurface,
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
                    child: Row(
                      children: [
                        Image.asset(AssetsManager.everyWord, height: 94.h),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Text(
                            StringsManager.everyWordBanner,
                            style: TextStyle(
                              color: ColorsManager.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.sp,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 22.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildQuickAction(Icons.info_outline_rounded, StringsManager.aboutUs),
                      _buildQuickAction(Icons.star_rounded, StringsManager.favorites),
                      _buildQuickAction(Icons.newspaper_rounded, StringsManager.usefulArticles),
                      _buildQuickAction(Icons.headset_mic_rounded, StringsManager.contactUs),
                    ],
                  ),
                  SizedBox(height: 14.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String subtitle,
    required String image,
    required Color bgColor,
    required Color textColor,
    required Color subTextColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22.r),
        ),
        padding: EdgeInsets.all(14.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26.r,
              backgroundColor: Colors.white,
              backgroundImage: AssetImage(image),
            ),
            SizedBox(height: 10.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: subTextColor,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: ColorsManager.figmaIceBlue,
            borderRadius: BorderRadius.circular(13.r),
          ),
          child: Icon(icon, color: ColorsManager.blue, size: 24.r),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            color: ColorsManager.navy,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
