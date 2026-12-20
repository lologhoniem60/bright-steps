import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../doctors_service.dart';
import '../widgets/doctor_avatar_image.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({
    super.key,
    this.initialDoctors,
    this.loadFromApi = true,
  });

  final List<DoctorModel>? initialDoctors;
  final bool loadFromApi;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  List<DoctorModel> _doctors = const [];
  List<SpecialtyModel> _specialties = const [];
  List<GovernorateModel> _governorates = const [];
  Map<int, String> _specialtyNames = const {};
  Map<int, String> _governorateNames = const {};

  int? _selectedSpecialtyId;
  int? _selectedGovId;
  bool _isInitialLoading = false;
  bool _isFiltering = false;
  String? _errorMessage;

  final Set<int> _favoriteIds = {};
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDoctors != null) {
      _doctors = widget.initialDoctors!;
    }
    if (widget.loadFromApi) {
      _loadInitialCatalog();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialCatalog() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    final result = await DoctorsService.fetchInitialCatalog();
    if (!mounted) return;

    setState(() {
      _isInitialLoading = false;
      _specialties = result.specialties;
      _governorates = result.governorates;
      _specialtyNames = {
        for (final s in result.specialties) s.specialtyId: s.specialtyName,
      };
      _governorateNames = {
        for (final g in result.governorates) g.govId: g.govName,
      };
      if (result.isSuccess) {
        _doctors = result.doctors;
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  Future<void> _fetchFilteredDoctors() async {
    if (!widget.loadFromApi) return;

    setState(() {
      _isFiltering = true;
      _errorMessage = null;
    });

    final result = await DoctorsService.fetchDoctors(
      govId: _selectedGovId,
      specialtyId: _selectedSpecialtyId,
      search: _searchController.text,
      specialtyNames: _specialtyNames,
      governorateNames: _governorateNames,
    );

    if (!mounted) return;
    setState(() {
      _isFiltering = false;
      if (result.isSuccess) {
        _doctors = result.doctors;
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    if (!widget.loadFromApi) {
      setState(() {});
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      _fetchFilteredDoctors,
    );
  }

  List<DoctorModel> get _visibleDoctors {
    Iterable<DoctorModel> list = _doctors;
    if (!widget.loadFromApi) {
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        list = list.where(
          (d) =>
              d.name.toLowerCase().contains(query) ||
              d.primarySpecialty.toLowerCase().contains(query),
        );
      }
    }
    if (_showFavoritesOnly) {
      list = list.where((d) => _favoriteIds.contains(d.id));
    }
    return list.toList();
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
    final doctors = _visibleDoctors;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: ColorsManager.figmaBlue,
                onRefresh: _loadInitialCatalog,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                    if (_isInitialLoading || _isFiltering)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: ColorsManager.figmaBlue,
                          ),
                        ),
                      )
                    else if (_errorMessage != null)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 36.h,
                        ),
                        child: Column(
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            FilledButton(
                              onPressed: _loadInitialCatalog,
                              style: FilledButton.styleFrom(
                                backgroundColor: ColorsManager.figmaBlue,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    else if (doctors.isEmpty)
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
                onChanged: _onSearchChanged,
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
          if (_specialties.isEmpty)
            SizedBox(
              height: 52.h,
              child: Center(
                child: Text(
                  _isInitialLoading ? '...' : 'No specialties available',
                  style: TextStyle(
                    color: ColorsManager.muted,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int index = 0; index < _specialties.length; index++) ...[
                    if (index > 0) SizedBox(width: 9.w),
                    Builder(
                      builder: (context) {
                        final specialty = _specialties[index];
                        final isSelected =
                            _selectedSpecialtyId == specialty.specialtyId;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedSpecialtyId =
                                  isSelected ? null : specialty.specialtyId;
                            });
                            _fetchFilteredDoctors();
                          },
                          child: Container(
                            constraints: BoxConstraints(
                              minWidth: 103.w,
                              maxWidth: 156.w,
                              minHeight: 52.h,
                            ),
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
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
                              specialty.specialtyName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 13.5.sp,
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
    final isAll = _selectedGovId == null;
    final dropdownItems = <DropdownMenuItem<int?>>[
      DropdownMenuItem<int?>(
        value: null,
        child: Text(
          StringsManager.selectGovernorate,
          style: TextStyle(
            color: ColorsManager.figmaNavy,
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      ..._governorates.map(
        (gov) => DropdownMenuItem<int?>(
          value: gov.govId,
          child: Text(
            gov.govName,
            style: TextStyle(
              color: ColorsManager.figmaNavy,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ];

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
              child: DropdownButton<int?>(
                value: _selectedGovId,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: ColorsManager.black,
                  size: 22.r,
                ),
                selectedItemBuilder: (context) => [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      StringsManager.selectGovernorate,
                      style: TextStyle(
                        color: isAll
                            ? ColorsManager.figmaHintMuted
                            : ColorsManager.figmaNavy,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ..._governorates.map(
                    (gov) => Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        gov.govName,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
                items: dropdownItems,
                onChanged: (val) {
                  setState(() => _selectedGovId = val);
                  _fetchFilteredDoctors();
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
                      child: DoctorAvatarImage(
                        doctor: doctor,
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
                            if (doctor.governorate.isNotEmpty) ...[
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
