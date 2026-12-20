import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/figma_bottom_nav_bar.dart';
import '../../../core/widgets/figma_circle_back_button.dart';
import '../../../models/child_model.dart';

class ChildAssessmentScreen extends StatelessWidget {
  const ChildAssessmentScreen({super.key, this.child});

  final ChildModel? child;

  static const List<
      ({
        String title,
        String subtitle,
        String iconAsset,
        String playAsset,
        Color bgColor,
      })> _assessments = [
    (
      title: 'Picture Matching',
      subtitle: 'Match the same pictures',
      iconAsset: AssetsManager.figmaQuizPictureMatching,
      playAsset: AssetsManager.figmaPlayGreen,
      bgColor: ColorsManager.figmaAssessGreen,
    ),
    (
      title: 'Listening Quiz',
      subtitle: 'Listen and choose the answer',
      iconAsset: AssetsManager.figmaQuizListening,
      playAsset: AssetsManager.figmaPlayBlue,
      bgColor: ColorsManager.figmaAssessBlue,
    ),
    (
      title: 'Pronunciation Quiz',
      subtitle: 'Listen and repeat',
      iconAsset: AssetsManager.figmaQuizPronunciation,
      playAsset: AssetsManager.figmaPlayPink,
      bgColor: ColorsManager.figmaAssessRed,
    ),
    (
      title: 'Shapes Quiz',
      subtitle: 'Find the correct shape',
      iconAsset: AssetsManager.figmaQuizShapes,
      playAsset: AssetsManager.figmaPlayOrange,
      bgColor: ColorsManager.figmaAssessYellow,
    ),
    (
      title: 'Numbers Quiz',
      subtitle: 'Count and choose',
      iconAsset: AssetsManager.figmaQuizNumbers,
      playAsset: AssetsManager.figmaPlayTeal,
      bgColor: ColorsManager.figmaAssessTeal,
    ),
    (
      title: 'Colors Quiz',
      subtitle: 'Choose the correct color',
      iconAsset: AssetsManager.figmaQuizColors,
      playAsset: AssetsManager.figmaPlayPurple,
      bgColor: ColorsManager.figmaAssessPurple,
    ),
  ];

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  void _onBottomNavTap(BuildContext context, int index) {
    if (index == 0) {
      Navigator.pop(context);
    } else if (index == 1) {
      Navigator.pushNamed(context, Routes.tipsRoute);
    } else if (index == 2) {
      Navigator.pushNamed(context, Routes.faqRoute);
    } else if (index == 3) {
      Navigator.pushNamed(context, Routes.moreRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 24.h),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 6.h),
              _buildPromptRow(),
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  children: _assessments.map((item) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _buildAssessmentCard(
                        context: context,
                        title: item.title,
                        subtitle: item.subtitle,
                        iconAsset: item.iconAsset,
                        playAsset: item.playAsset,
                        bgColor: item.bgColor,
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 8.h),
              _buildEncouragementBanner(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FigmaBottomNavBar(
        currentIndex: 0,
        onTap: (index) => _onBottomNavTap(context, index),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 0),
      child: Row(
        children: [
          const FigmaCircleBackButton(),
          Expanded(
            child: Center(
              child: Text(
                StringsManager.childsAssessment,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  shadows: _textShadow,
                ),
              ),
            ),
          ),
          SizedBox(width: 34.w),
        ],
      ),
    );
  }

  Widget _buildPromptRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            AssetsManager.figmaAssessmentBoy,
            width: 82.w,
            height: 92.h,
            fit: BoxFit.contain,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: ColorsManager.figmaAssessPromptBg,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: ColorsManager.figmaDropShadow,
                    offset: Offset(0, 4.h),
                    blurRadius: 4.r,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    AssetsManager.figmaIconStar3d,
                    width: 34.r,
                    height: 34.r,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      StringsManager.chooseAssessmentToStart,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        shadows: _textShadow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String iconAsset,
    required String playAsset,
    required Color bgColor,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.assessmentQuizRoute,
          arguments: {'title': title, 'child': child},
        );
      },
      child: Container(
        constraints: BoxConstraints(minHeight: 82.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 96.w,
              height: 74.h,
              child: Image.asset(iconAsset, fit: BoxFit.contain),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      shadows: _textShadow,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaTeal,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Image.asset(
              playAsset,
              width: 48.r,
              height: 48.r,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEncouragementBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 52.w),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaAssessGreatBg,
        borderRadius: BorderRadius.circular(23.r),
        border: Border.all(color: ColorsManager.figmaSlotActive, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            AssetsManager.figmaTrophyGold,
            width: 46.r,
            height: 46.r,
            fit: BoxFit.contain,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                StringsManager.youreDoingGreat,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                  shadows: _textShadow,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            Icons.star_border_rounded,
            color: ColorsManager.figmaStarYellow,
            size: 32.r,
          ),
        ],
      ),
    );
  }
}
