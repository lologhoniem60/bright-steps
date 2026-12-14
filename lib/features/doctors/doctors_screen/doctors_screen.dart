import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  static const List<String> _figmaSpecialtyChips = [
    'Psychologist',
    'Speech Therapist',
    'Behavioral Specialist',
    'Pediatrician',
    'Dermatologist',
  ];

  final TextEditingController _searchController = TextEditingController();
  String? _selectedType;
  String _selectedGovernorate = DoctorModel.governorates.first;
  final Set<int> _favoriteIds = {};
  bool _showFavoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DoctorModel> get _filteredDoctors {
    final query = _searchController.text.trim().toLowerCase();
    return DoctorModel.mockDoctors.where((doctor) {
      final matchesQuery = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.primarySpecialty.toLowerCase().contains(query) ||
          doctor.specialties.any((s) => s.toLowerCase().contains(query));

      final matchesType = _selectedType == null ||
          doctor.primarySpecialty == _selectedType ||
          doctor.specialties.contains(_selectedType);

      final matchesGov =
          _selectedGovernorate == StringsManager.allGovernorates ||
              doctor.governorate == _selectedGovernorate;

      final matchesFav =
          !_showFavoritesOnly || _favoriteIds.contains(doctor.id);

      return matchesQuery && matchesType && matchesGov && matchesFav;
    }).toList();
  }

  String _formatSpecialtyChipLabel(String type) {
    if (type == 'Speech Therapist') return 'Speech\nTherapist';
    if (type == 'Behavioral Specialist') return 'Behavioral\nSpecialist';
    return type;
  }

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final doctors = _filteredDoctors;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(bottom: 12.h),
                children: [
                  _buildHeader(context),
                  SizedBox(height: 10.h),
                  _buildSearchSection(),
                  SizedBox(height: 16.h),
                  _buildDoctorTypeSection(),
                  SizedBox(height: 14.h),
                  _buildLocationSection(),
                  SizedBox(height: 18.h),
                  if (doctors.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: Center(
                        child: Text(
                          StringsManager.noDoctorsFound,
                          style: TextStyle(
                            color: ColorsManager.muted,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    ...doctors.map(_buildDoctorRow),
                ],
              ),
            ),
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ColorsManager.figmaBannerSky,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(10.w, 6.h, 6.w, 12.h),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                AssetsManager.appLogo,
                width: 59.w,
                height: 59.h,
                fit: BoxFit.contain,
              ),
              Padding(
                padding: EdgeInsets.only(left: 34.w, right: 148.w),
                child: Row(
                  children: [
                    _buildBackButton(context),
                    SizedBox(width: 24.w),
                    Expanded(
                      child: Text(
                        StringsManager.doctors,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 40.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          shadows: _textShadow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.only(left: 57.w, right: 145.w),
                child: Text(
                  StringsManager.doctorsSubtitle,
                  style: TextStyle(
                    color: ColorsManager.figmaTeal,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ],
          ),
          Positioned(
            right: 0,
            bottom: -4.h,
            child: Image.asset(
              AssetsManager.doctorHeaderBanner,
              width: 150.w,
              height: 150.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.maybePop(context),
      child: Container(
        width: 34.w,
        height: 33.h,
        decoration: BoxDecoration(
          color: ColorsManager.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              blurRadius: 4.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: ColorsManager.black,
          size: 16.r,
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 11.w),
      constraints: BoxConstraints(minHeight: 70.h),
      padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(167.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaElevationAmbient,
            offset: Offset(0, 8.h),
            blurRadius: 12.r,
            spreadRadius: 2.r,
          ),
          BoxShadow(
            color: ColorsManager.figmaElevationKey,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Container(
        constraints: BoxConstraints(minHeight: 46.h),
        decoration: BoxDecoration(
          color: ColorsManager.figmaSearchTint,
          borderRadius: BorderRadius.circular(70.r),
          border: Border.all(color: ColorsManager.figmaSearchBorder, width: 1),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Row(
          children: [
            Image.asset(
              AssetsManager.figmaSearchIcon,
              width: 24.w,
              height: 24.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  fontSize: 16.sp,
                  color: ColorsManager.figmaNavy,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  hintText: StringsManager.searchForDoctor,
                  hintStyle: TextStyle(
                    color: ColorsManager.figmaHintMuted,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorTypeSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(7.w, 12.h, 7.w, 14.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(27.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: Text(
              StringsManager.doctorType,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                shadows: _textShadow,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int index = 0;
                    index < _figmaSpecialtyChips.length;
                    index++) ...[
                  if (index > 0) SizedBox(width: 9.w),
                  Builder(
                    builder: (context) {
                      final type = _figmaSpecialtyChips[index];
                      final isSelected = _selectedType == type;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = isSelected ? null : type;
                          });
                        },
                        child: Container(
                          width: 103.w,
                          constraints: BoxConstraints(minHeight: 52.h),
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ColorsManager.figmaSkySurface
                                : ColorsManager.figmaChipBlue,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isSelected
                                  ? ColorsManager.border
                                  : ColorsManager.white,
                              width: isSelected ? 1.4 : 1,
                            ),
                          ),
                          child: Text(
                            _formatSpecialtyChipLabel(type),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                              shadows: _textShadow,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    final isAll = _selectedGovernorate == StringsManager.allGovernorates;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      padding: EdgeInsets.fromLTRB(7.w, 6.h, 30.w, 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaElevationAmbient,
            offset: Offset(0, 8.h),
            blurRadius: 12.r,
            spreadRadius: 2.r,
          ),
          BoxShadow(
            color: ColorsManager.figmaElevationKey,
            offset: Offset(0, 4.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: Text(
              StringsManager.location,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                shadows: _textShadow,
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            constraints: BoxConstraints(minHeight: 38.h),
            padding: EdgeInsets.symmetric(horizontal: 22.w),
            decoration: BoxDecoration(
              color: ColorsManager.figmaMintSurface,
              borderRadius: BorderRadius.circular(70.r),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedGovernorate,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: ColorsManager.black,
                  size: 22.r,
                ),
                selectedItemBuilder: (context) => DoctorModel.governorates
                    .map(
                      (gov) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          gov == StringsManager.allGovernorates
                              ? StringsManager.selectGovernorate
                              : gov,
                          style: TextStyle(
                            color: isAll
                                ? ColorsManager.figmaHintMuted
                                : ColorsManager.figmaNavy,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                items: DoctorModel.governorates
                    .map(
                      (gov) => DropdownMenuItem(
                        value: gov,
                        child: Text(
                          gov == StringsManager.allGovernorates
                              ? StringsManager.selectGovernorate
                              : gov,
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedGovernorate = val);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorRow(DoctorModel doctor) {
    final isFav = _favoriteIds.contains(doctor.id);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.doctorDetailsRoute,
        arguments: doctor,
      ),
      child: Container(
        width: double.infinity,
        color: ColorsManager.white,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(6.w, 10.h, 10.w, 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 69.w,
                    height: 69.w,
                    decoration: BoxDecoration(
                      color: ColorsManager.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0x59000000),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.figmaDropShadow,
                          blurRadius: 4.r,
                          offset: Offset(0, 3.h),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        doctor.avatarAsset,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ColorsManager.figmaNavy,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      shadows: _textShadow,
                                    ),
                                  ),
                                  Text(
                                    doctor.primarySpecialty,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ColorsManager.figmaNavy,
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                      shadows: _textShadow,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  doctor.governorate,
                                  style: TextStyle(
                                    color: ColorsManager.figmaBlue,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    shadows: _textShadow,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Icon(
                                  Icons.location_on_outlined,
                                  color: ColorsManager.figmaNavy,
                                  size: 22.r,
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            SizedBox(width: 10.w),
                            Text(
                              doctor.rating.toStringAsFixed(1),
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                shadows: _textShadow,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Image.asset(
                              AssetsManager.figmaStarGold,
                              width: 22.w,
                              height: 20.h,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    Routes.availableAppointmentsRoute,
                                    arguments: doctor,
                                  ),
                                  child: Container(
                                    width: 187.w,
                                    constraints:
                                        BoxConstraints(minHeight: 30.h),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorsManager.figmaWarmCream,
                                      borderRadius: BorderRadius.circular(10.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ColorsManager.figmaDropShadow,
                                          blurRadius: 4.r,
                                          offset: Offset(0, 4.h),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_month_outlined,
                                          size: 18.r,
                                          color: const Color(0xFF5A5A5A),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: Text(
                                            StringsManager.bookAppointment,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: ColorsManager.figmaNavy,
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isFav) {
                                    _favoriteIds.remove(doctor.id);
                                  } else {
                                    _favoriteIds.add(doctor.id);
                                  }
                                });
                              },
                              child: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: ColorsManager.figmaBlue,
                                size: 22.r,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  height: 5.h,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0x30000000), width: 0.8),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x3D000000),
                        Color(0x00000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: Container(
        width: double.infinity,
        color: ColorsManager.white,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 6.h, 8.w, 6.h),
              child: Row(
                children: [
                  Expanded(
                    flex: 22,
                    child: _buildNavItem(
                      iconAsset: AssetsManager.figmaHomeIcon,
                      iconWidth: 36.w,
                      iconHeight: 36.h,
                      label: StringsManager.home,
                      isActive: !_showFavoritesOnly,
                      onTap: () {
                        if (_showFavoritesOnly) {
                          setState(() => _showFavoritesOnly = false);
                        } else {
                          Navigator.maybePop(context);
                        }
                      },
                    ),
                  ),
                  Expanded(
                    flex: 25,
                    child: _buildNavItem(
                      iconAsset: AssetsManager.figmaNavFavorites,
                      iconWidth: 36.w,
                      iconHeight: 36.h,
                      label: StringsManager.favorites,
                      isActive: _showFavoritesOnly,
                      onTap: () {
                        setState(
                          () => _showFavoritesOnly = !_showFavoritesOnly,
                        );
                      },
                    ),
                  ),
                  Expanded(
                    flex: 33,
                    child: _buildNavItem(
                      iconAsset: AssetsManager.figmaNavArticles,
                      iconWidth: 38.w,
                      iconHeight: 34.h,
                      label: StringsManager.usefulArticles,
                      isActive: false,
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.tipsRoute),
                    ),
                  ),
                  Expanded(
                    flex: 20,
                    child: _buildNavItem(
                      iconAsset: AssetsManager.figmaNavMore,
                      iconWidth: 36.w,
                      iconHeight: 32.h,
                      label: StringsManager.more,
                      isActive: false,
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.moreRoute),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  height: 6.h,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0x38000000), width: 1),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x40000000),
                        Color(0x00000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String iconAsset,
    required double iconWidth,
    required double iconHeight,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconAsset,
              width: iconWidth,
              height: iconHeight,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorsManager.figmaNavy,
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
                shadows: _textShadow,
              ),
            ),
            SizedBox(height: 3.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isActive ? 50.w : 0,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF5C9CE6),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
