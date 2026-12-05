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
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = DoctorModel.specialtyFilters.first;
  String _selectedGovernorate = DoctorModel.governorates.first;
  final Set<int> _favoriteIds = {};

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

      final matchesType = _selectedType == 'All' ||
          doctor.primarySpecialty == _selectedType ||
          doctor.specialties.contains(_selectedType);

      final matchesGov =
          _selectedGovernorate == StringsManager.allGovernorates ||
              doctor.governorate == _selectedGovernorate;

      return matchesQuery && matchesType && matchesGov;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final doctors = _filteredDoctors;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorsManager.figmaSkySurface,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(27.r)),
              ),
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: ColorsManager.figmaNavy,
                          size: 22.r,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      SizedBox(width: 10.w),
                      Image.asset(AssetsManager.appLogo, height: 34.h),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              StringsManager.doctors,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 40.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              StringsManager.doctorsSubtitle,
                              style: TextStyle(
                                color: ColorsManager.figmaTeal,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Image.asset(
                        AssetsManager.doctorHeaderBanner,
                        height: 132.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
                children: [

                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(fontSize: 15.sp, color: ColorsManager.figmaNavy),
                    decoration: InputDecoration(
                      hintText: StringsManager.searchForDoctor,
                      hintStyle: TextStyle(
                        color: ColorsManager.figmaTeal,
                        fontSize: 14.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: ColorsManager.figmaNavy,
                        size: 22.r,
                      ),
                      filled: true,
                      fillColor: ColorsManager.figmaIceBlue,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: const BorderSide(
                          color: ColorsManager.figmaSkySurface,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: const BorderSide(
                          color: ColorsManager.figmaBlue,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.h),

                  Text(
                    StringsManager.doctorType,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    height: 46.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: DoctorModel.specialtyFilters.length,
                      separatorBuilder: (_, _) => SizedBox(width: 10.w),
                      itemBuilder: (context, index) {
                        final type = DoctorModel.specialtyFilters[index];
                        final isSelected = type == _selectedType;
                        return ChoiceChip(
                          label: Text(
                            type,
                            style: TextStyle(
                              color: isSelected
                                  ? ColorsManager.white
                                  : ColorsManager.figmaNavy,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedType = type),
                          selectedColor: ColorsManager.figmaBlue,
                          backgroundColor: ColorsManager.figmaChipBlue,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected
                                ? ColorsManager.figmaBlue
                                : ColorsManager.figmaSkySurface,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13.r),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 18.h),

                  Text(
                    StringsManager.location,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaMintSurface,
                      borderRadius: BorderRadius.circular(13.r),
                      border: const Border.fromBorderSide(
                        BorderSide(color: ColorsManager.figmaSkySurface),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedGovernorate,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: ColorsManager.figmaNavy,
                          size: 24.r,
                        ),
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
                  SizedBox(height: 20.h),

                  if (doctors.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 54.h),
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
                    ...doctors.map(_buildDoctorCard),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(DoctorModel doctor) {
    final isFav = _favoriteIds.contains(doctor.id);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.doctorDetailsRoute,
        arguments: doctor,
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: ColorsManager.figmaWarmCream,
          borderRadius: BorderRadius.circular(24.r),
          border: const Border.fromBorderSide(
            BorderSide(color: ColorsManager.figmaSkySurface),
          ),
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaShadow,
              blurRadius: 8.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40.r,
              backgroundColor: ColorsManager.figmaIceBlue,
              backgroundImage: AssetImage(doctor.avatarAsset),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          doctor.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: ColorsManager.figmaTeal,
                            size: 17.r,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            doctor.governorate,
                            style: TextStyle(
                              color: ColorsManager.figmaTeal,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    doctor.primarySpecialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaTeal,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: const Color(0xFFFFB300),
                        size: 22.r,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        doctor.rating.toStringAsFixed(1),
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: SizedBox(
                          height: 38.h,
                          child: FilledButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              Routes.availableAppointmentsRoute,
                              arguments: doctor,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: ColorsManager.figmaIceBlue,
                              foregroundColor: ColorsManager.figmaNavy,
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11.r),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_month_outlined,
                                  size: 16.r,
                                  color: ColorsManager.figmaNavy,
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    StringsManager.bookAppointment,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (isFav) {
                              _favoriteIds.remove(doctor.id);
                            } else {
                              _favoriteIds.add(doctor.id);
                            }
                          });
                        },
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav ? Colors.red : ColorsManager.muted,
                          size: 22.r,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
