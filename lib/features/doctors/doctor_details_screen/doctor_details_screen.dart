import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../doctors_service.dart';
import '../widgets/doctor_avatar_image.dart';

class DoctorDetailsScreen extends StatefulWidget {
  const DoctorDetailsScreen({
    super.key,
    required this.doctor,
    this.loadFromApi = true,
  });

  final DoctorModel doctor;
  final bool loadFromApi;

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  late List<AppointmentDayModel> _availableDays;

  DoctorModel get doctor => widget.doctor;

  @override
  void initState() {
    super.initState();
    _availableDays = List<AppointmentDayModel>.from(widget.doctor.availableDays);
    if (widget.loadFromApi) {
      _loadAvailableDays();
    }
  }

  Future<void> _loadAvailableDays() async {
    final result = await DoctorsService.fetchAvailableSlots(
      widget.doctor.id,
      days: 7,
    );
    if (!mounted) return;
    if (result.isSuccess && result.days.isNotEmpty) {
      setState(() => _availableDays = result.days);
    }
  }

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  Future<void> _openMap(BuildContext context) async {
    final googleMapsUri = Uri.parse(doctor.resolvedMapUrl);

    var launched = await launchUrl(
      googleMapsUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      launched = await launchUrl(
        googleMapsUri,
        mode: LaunchMode.platformDefault,
      );
    }

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Google Maps.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _makePhoneCall(BuildContext context) async {
    final cleanedPhone = doctor.phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleanedPhone.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone number is not available for this doctor.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    final phoneUri = Uri(scheme: 'tel', path: cleanedPhone);

    final launched = await launchUrl(
      phoneUri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the Phone app.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSpecialtiesCard(),
                    SizedBox(height: 16.h),
                    _buildAboutCard(),
                    SizedBox(height: 18.h),
                    _buildLocationCard(context),
                    SizedBox(height: 22.h),
                    _buildBottomActionsRow(context),
                  ],
                ),
              ),
            ],
          ),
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
      padding: EdgeInsets.fromLTRB(22.w, 20.h, 6.w, 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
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
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Text(
                        doctor.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          shadows: _textShadow,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.only(left: 48.w),
                  child: Text(
                    doctor.primarySpecialty,
                    style: TextStyle(
                      color: ColorsManager.figmaTeal,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Padding(
                  padding: EdgeInsets.only(left: 24.w),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.doctorReviewsRoute,
                      arguments: doctor,
                    ),
                    child: Container(
                      constraints: BoxConstraints(minHeight: 40.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorsManager.figmaRatingOuter,
                        borderRadius: BorderRadius.circular(18.r),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            AssetsManager.figmaStarGold,
                            width: 22.w,
                            height: 21.h,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            constraints: BoxConstraints(
                              minWidth: 63.w,
                              minHeight: 33.h,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: ColorsManager.figmaRatingInner,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: ColorsManager.figmaDropShadow,
                                  blurRadius: 4.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                            child: Text(
                              doctor.rating.toStringAsFixed(1),
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w800,
                                shadows: _textShadow,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Flexible(
                            child: Text(
                              '(${doctor.reviewsCount} reviews)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          DoctorAvatarImage(
            doctor: doctor,
            width: 146.w,
            height: 156.h,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtiesCard() {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 83.h),
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaDetailMint,
        borderRadius: BorderRadius.circular(21.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AssetsManager.figmaStethoscopeIcon,
                width: 32.w,
                height: 30.h,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  StringsManager.specialties,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: doctor.specialties
                .map(
                  (specialty) => Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: ColorsManager.border.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      specialty,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 153.h),
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 18.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AssetsManager.figmaBodyIcon,
                width: 32.w,
                height: 32.h,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  StringsManager.aboutTheDoctor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              doctor.about,
              style: TextStyle(
                color: ColorsManager.figmaTeal,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                height: 1.32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 176.h),
      padding: EdgeInsets.fromLTRB(10.w, 14.h, 10.w, 14.h),
      decoration: BoxDecoration(
        color: ColorsManager.figmaLocationCream,
        borderRadius: BorderRadius.circular(23.r),
        border: Border.all(color: ColorsManager.figmaCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(34.r),
            child: Image.asset(
              AssetsManager.clinicMapPreview,
              width: 188.w,
              height: 134.h,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: ColorsManager.figmaCyan,
                      size: 22.r,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        StringsManager.locationAndAddress,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: 53.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsManager.figmaAddressSubCard,
                    borderRadius: BorderRadius.circular(15.r),
                    boxShadow: [
                      BoxShadow(
                        color: ColorsManager.figmaDropShadow,
                        blurRadius: 4.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        AssetsManager.figmaHomeIcon,
                        width: 20.w,
                        height: 20.h,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          doctor.clinicAddress,
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                Center(
                  child: GestureDetector(
                    onTap: () => _openMap(context),
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 104.w,
                        minHeight: 36.h,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorsManager.figmaAddressSubCard,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: ColorsManager.figmaDropShadow,
                            blurRadius: 4.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            StringsManager.seeOnMap,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Image.asset(
                            AssetsManager.figmaBriefcaseIcon,
                            width: 20.w,
                            height: 16.h,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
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

  Widget _buildBottomActionsRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 36,
          child: Container(
            constraints: BoxConstraints(minHeight: 138.h),
            padding: EdgeInsets.fromLTRB(10.w, 16.h, 10.w, 16.h),
            decoration: BoxDecoration(
              color: ColorsManager.white,
              borderRadius: BorderRadius.circular(19.r),
              border:
                  Border.all(color: ColorsManager.figmaCardBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.figmaDropShadow,
                  blurRadius: 4.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        StringsManager.contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Image.asset(
                      AssetsManager.figmaPhoneIcon,
                      width: 24.w,
                      height: 24.h,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                GestureDetector(
                  onTap: () => _makePhoneCall(context),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(minHeight: 38.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaHeaderBlue,
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            StringsManager.directCall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Image.asset(
                          AssetsManager.figmaPhoneIcon,
                          width: 24.w,
                          height: 24.h,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 64,
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(
              context,
              Routes.availableAppointmentsRoute,
              arguments: doctor,
            ),
            child: Container(
              constraints: BoxConstraints(minHeight: 138.h),
              padding: EdgeInsets.fromLTRB(6.w, 12.h, 6.w, 14.h),
              decoration: BoxDecoration(
                color: ColorsManager.white,
                borderRadius: BorderRadius.circular(19.r),
                border:
                    Border.all(color: ColorsManager.figmaCardBorder, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: ColorsManager.figmaDropShadow,
                    blurRadius: 4.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            StringsManager.availableAppointments,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.calendar_month_outlined,
                          color: ColorsManager.figmaTeal,
                          size: 22.r,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Icon(
                        Icons.chevron_left_rounded,
                        color: ColorsManager.black,
                        size: 22.r,
                      ),
                      Expanded(
                        child: Row(
                          children: _availableDays
                              .take(3)
                              .map(
                                (day) => Expanded(
                                  child: Container(
                                    constraints:
                                        BoxConstraints(minHeight: 60.h),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 6.h,
                                      horizontal: 2.w,
                                    ),
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 3.w),
                                    decoration: BoxDecoration(
                                      color: ColorsManager.figmaHeaderBlue,
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          day.shortDay,
                                          style: TextStyle(
                                            color: ColorsManager.figmaNavy,
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            shadows: _textShadow,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          day.shortDate,
                                          style: TextStyle(
                                            color: ColorsManager.figmaNavy,
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            shadows: _textShadow,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: ColorsManager.black,
                        size: 22.r,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
