import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/figma_bottom_nav_bar.dart';
import '../../../core/widgets/figma_circle_back_button.dart';
import '../../../models/child_model.dart';

class ChildProfileDashboardScreen extends StatefulWidget {
  const ChildProfileDashboardScreen({super.key, this.child});

  final ChildModel? child;

  @override
  State<ChildProfileDashboardScreen> createState() =>
      _ChildProfileDashboardScreenState();
}

class _ChildProfileDashboardScreenState
    extends State<ChildProfileDashboardScreen> {
  ChildModel? _child;

  @override
  void initState() {
    super.initState();
    _child = widget.child;
  }

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  String get _displayName {
    final name = _child?.name?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Ahmed Mohamed';
  }

  String get _firstName => _displayName.split(' ').first;

  String get _ageText {
    final raw = _child?.birthDate;
    if (raw != null && raw.isNotEmpty) {
      final dob = DateTime.tryParse(raw);
      if (dob != null) {
        final now = DateTime.now();
        var years = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          years--;
        }
        if (years > 0) {
          return 'Age: $years ${years == 1 ? 'year' : 'years'}';
        }
      }
    }
    return 'Age: 6 years';
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.pushNamed(
      context,
      Routes.kidsProfileRoute,
      arguments: _child,
    );
    if (!mounted) return;
    if (updated is ChildModel) {
      setState(() => _child = updated);
    }
  }

  void _onBottomNavTap(int index) {
    if (index == 0) {
      Navigator.pop(context, _child);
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
          padding: EdgeInsets.only(bottom: 18.h),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 16.h),
              _buildProfileCard(),
              SizedBox(height: 22.h),
              _buildMyProgressSection(),
              SizedBox(height: 18.h),
              _buildExamResultsSection(),
              SizedBox(height: 16.h),
              _buildGamesHistorySection(),
              SizedBox(height: 16.h),
              _buildBottomSummaryPill(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FigmaBottomNavBar(
        currentIndex: 0,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 0),
      child: Row(
        children: [
          FigmaCircleBackButton(onTap: () => Navigator.pop(context, _child)),
          Expanded(
            child: Center(
              child: Text(
                StringsManager.childsProfile,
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

  Widget _buildProfileCard() {
    final avatarPath = _child?.avatarId != null
        ? AssetsManager.assetFromAvatarId(_child!.avatarId)
        : AssetsManager.figmaProfileBoyAvatar;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaProfileCardBg,
        borderRadius: BorderRadius.circular(56.r),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 6.r,
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _openEditProfile,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 96.w,
                  height: 96.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorsManager.figmaSkySurface.withValues(alpha: 0.55),
                  ),
                  padding: EdgeInsets.all(4.r),
                  child: ClipOval(
                    child: Image.asset(avatarPath, fit: BoxFit.contain),
                  ),
                ),
                Positioned(
                  right: 2.w,
                  bottom: 2.h,
                  child: Container(
                    width: 26.r,
                    height: 26.r,
                    decoration: const BoxDecoration(
                      color: ColorsManager.figmaBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      color: ColorsManager.white,
                      size: 14.r,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            width: 2.5.w,
            height: 92.h,
            decoration: BoxDecoration(
              color: ColorsManager.figmaCyan,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w700,
                    shadows: _textShadow,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Image.asset(
                      AssetsManager.figmaIconPuzzleBlue,
                      width: 26.r,
                      height: 26.r,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        StringsManager.autism,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: _openEditProfile,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: ColorsManager.figmaTipsHeaderBg,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: ColorsManager.figmaTeal,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ColorsManager.figmaDropShadow,
                              offset: Offset(0, 4.h),
                              blurRadius: 4.r,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              AssetsManager.figmaIconEditPen,
                              width: 20.r,
                              height: 20.r,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              StringsManager.edit,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Image.asset(
                      AssetsManager.figmaIconCalendarAge,
                      width: 24.r,
                      height: 24.r,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      _ageText,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        shadows: _textShadow,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyProgressSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaProfileCardBg,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AssetsManager.figmaIconStar3d,
                width: 24.r,
                height: 24.r,
              ),
              SizedBox(width: 8.w),
              Text(
                StringsManager.myProgress,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  bgColor: ColorsManager.figmaLocationCream,
                  iconAsset: AssetsManager.figmaIconGamepad,
                  value: '24',
                  label: StringsManager.gamesPlayed,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildStatCard(
                  bgColor: ColorsManager.figmaProfilePinkCard,
                  iconAsset: AssetsManager.figmaTrophyGold,
                  value: '85%',
                  label: StringsManager.bestScore,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildStatCard(
                  bgColor: ColorsManager.figmaProfileGreenCard,
                  iconAsset: AssetsManager.figmaIconCheckGreen,
                  value: '12',
                  label: StringsManager.activitiesCompleted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required Color bgColor,
    required String iconAsset,
    required String value,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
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
      child: Column(
        children: [
          Image.asset(iconAsset, width: 46.r, height: 46.r, fit: BoxFit.contain),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              color: ColorsManager.figmaNavy,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              shadows: _textShadow,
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
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamResultsSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorsManager.white,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 6.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: ColorsManager.figmaProfileCardBg,
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow,
                  offset: Offset(0, 3.h),
                  blurRadius: 4.r,
                ),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  AssetsManager.figmaIconExamClipboard,
                  width: 34.r,
                  height: 34.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    StringsManager.examResults,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _buildViewAllButton(
                  onTap: () => Navigator.pushNamed(
                    context,
                    Routes.childAssessmentRoute,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Image.asset(
                        AssetsManager.figmaIconBarChart,
                        width: 44.r,
                        height: 44.r,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                StringsManager.latestExam,
                                style: TextStyle(
                                  color: ColorsManager.figmaNavy,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              '80%',
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w800,
                                shadows: _textShadow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 2.5.w,
                  height: 42.h,
                  margin: EdgeInsets.symmetric(horizontal: 8.w),
                  color: ColorsManager.figmaCyan,
                ),
                Expanded(
                  child: Row(
                    children: [
                      Image.asset(
                        AssetsManager.figmaIconTrendUp,
                        width: 36.r,
                        height: 36.r,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                StringsManager.improvement,
                                style: TextStyle(
                                  color: ColorsManager.figmaNavy,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              '+15%',
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w800,
                                shadows: _textShadow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamesHistorySection() {
    const historyItems = [
      (
        title: StringsManager.puzzleFun,
        subtitle: 'Played 2 days ago',
        icon: AssetsManager.figmaIconPuzzleMini,
        color: ColorsManager.figmaHistoryYellow,
      ),
      (
        title: StringsManager.coloringTime,
        subtitle: 'Played 3 days ago',
        icon: AssetsManager.figmaIconStar3d,
        color: ColorsManager.figmaHistoryPink,
      ),
      (
        title: StringsManager.memoryGame,
        subtitle: 'Played 5 days ago',
        icon: AssetsManager.figmaIconMemoryMini,
        color: ColorsManager.figmaHistoryBlue,
      ),
      (
        title: StringsManager.numbersGame,
        subtitle: 'Played 1 week ago',
        icon: AssetsManager.figmaQuizNumbers,
        color: ColorsManager.figmaHistoryGreen,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: ColorsManager.figmaProfileCardBg,
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow,
                  offset: Offset(0, 3.h),
                  blurRadius: 4.r,
                ),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  AssetsManager.figmaIconGamepad,
                  width: 38.r,
                  height: 34.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    StringsManager.gamesHistory,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _buildViewAllButton(
                  onTap: () => Navigator.pushNamed(context, Routes.gamesRoute),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Row(
              children: List.generate(historyItems.length, (index) {
                final item = historyItems[index];
                return Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: item.color,
                            borderRadius: BorderRadius.circular(9.r),
                            boxShadow: [
                              BoxShadow(
                                color: ColorsManager.figmaDropShadow,
                                offset: Offset(0, 4.h),
                                blurRadius: 4.r,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Image.asset(
                                item.icon,
                                width: 38.r,
                                height: 36.r,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: 4.h),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy,
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(height: 1.h),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.subtitle,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy
                                        .withValues(alpha: 0.75),
                                    fontSize: 8.5.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index < historyItems.length - 1)
                        Container(
                          width: 1.5.w,
                          height: 60.h,
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          color: ColorsManager.figmaCyan.withValues(alpha: 0.6),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewAllButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ColorsManager.figmaTeal, width: 1),
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              offset: Offset(0, 4.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              StringsManager.viewAll,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 2.w),
            Icon(
              Icons.chevron_right_rounded,
              color: ColorsManager.figmaNavy,
              size: 18.r,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSummaryPill() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaProfileCardBg,
        borderRadius: BorderRadius.circular(50.r),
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
          Expanded(
            child: Row(
              children: [
                Image.asset(
                  AssetsManager.figmaIconHeartRed,
                  width: 22.r,
                  height: 22.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          StringsManager.childsCondition,
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        StringsManager.autism,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 2.5.w,
            height: 36.h,
            margin: EdgeInsets.symmetric(horizontal: 8.w),
            color: ColorsManager.figmaCyan,
          ),
          Expanded(
            child: Row(
              children: [
                Image.asset(
                  AssetsManager.figmaIconCuteStar,
                  width: 36.r,
                  height: 36.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    "You're doing great,\n$_firstName",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
