import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({super.key, required this.doctor});

  final DoctorModel doctor;

  Future<void> _openMap(BuildContext context) async {
    final googleMapsUri = Uri.parse(doctor.mapUrl);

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

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ColorsManager.figmaHeaderBlue,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(28.r)),
                ),
                padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 22.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 30.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            doctor.primarySpecialty,
                            style: TextStyle(
                              color: ColorsManager.figmaTeal,
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              Routes.doctorReviewsRoute,
                              arguments: doctor,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 9.h,
                              ),
                              decoration: BoxDecoration(
                                color: ColorsManager.figmaWarmCream,
                                borderRadius: BorderRadius.circular(23.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: ColorsManager.figmaShadow,
                                    blurRadius: 6.r,
                                    offset: Offset(0, 2.h),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    color: const Color(0xFFFFB300),
                                    size: 22.r,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    doctor.rating.toStringAsFixed(1),
                                    style: TextStyle(
                                      color: ColorsManager.figmaNavy,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Container(
                                    height: 16.h,
                                    width: 1,
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 8.w),
                                    color: ColorsManager.figmaTeal
                                        .withValues(alpha: 0.45),
                                  ),
                                  Text(
                                    '(${doctor.reviewsCount} reviews)',
                                    style: TextStyle(
                                      color: ColorsManager.figmaNavy,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    CircleAvatar(
                      radius: 54.r,
                      backgroundColor: ColorsManager.white,
                      backgroundImage: AssetImage(doctor.avatarAsset),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _buildSectionCard(
                      icon: Icons.medical_services_outlined,
                      title: StringsManager.specialties,
                      child: Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: doctor.specialties
                            .map(
                              (specialty) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 7.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorsManager.white,
                                  borderRadius: BorderRadius.circular(18.r),
                                  border: Border.all(
                                    color: ColorsManager.border
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Text(
                                  specialty,
                                  style: TextStyle(
                                    color: ColorsManager.navy,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    _buildSectionCard(
                      icon: Icons.person_outline_rounded,
                      title: StringsManager.aboutTheDoctor,
                      child: Text(
                        doctor.about,
                        style: TextStyle(
                          color: ColorsManager.ink,
                          fontSize: 14.sp,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: ColorsManager.figmaLocationCream,
                        borderRadius: BorderRadius.circular(21.r),
                        boxShadow: [
                          BoxShadow(
                            color: ColorsManager.figmaShadow,
                            blurRadius: 6.r,
                            offset: Offset(0, 2.h),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15.r),
                            child: Image.asset(
                              AssetsManager.clinicMapPreview,
                              width: 152.w,
                              height: 124.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      color: Colors.redAccent,
                                      size: 22.r,
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        StringsManager.locationAndAddress,
                                        style: TextStyle(
                                          color: ColorsManager.figmaNavy,
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  doctor.clinicAddress,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy,
                                    fontSize: 14.sp,
                                    height: 1.3,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                SizedBox(
                                  height: 38.h,
                                  child: OutlinedButton(
                                    onPressed: () => _openMap(context),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: ColorsManager.white,
                                      side: const BorderSide(
                                        color: ColorsManager.figmaBlue,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18.r),
                                      ),
                                    ),
                                    child: Text(
                                      StringsManager.seeOnMap,
                                      style: TextStyle(
                                        color: ColorsManager.figmaBlue,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Expanded(
                          flex: 4,
                          child: Container(
                            padding: EdgeInsets.all(14.r),
                            decoration: BoxDecoration(
                              color: ColorsManager.figmaDetailMint,
                              borderRadius: BorderRadius.circular(19.r),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.call_outlined,
                                      color: ColorsManager.figmaNavy,
                                      size: 18.r,
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      StringsManager.contact,
                                      style: TextStyle(
                                        color: ColorsManager.figmaNavy,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                SizedBox(
                                  width: double.infinity,
                                  height: 40.h,
                                  child: FilledButton.icon(
                                    onPressed: () => _makePhoneCall(context),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ColorsManager.figmaBlue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18.r),
                                      ),
                                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                                    ),
                                    icon: Icon(Icons.call_rounded, size: 15.r),
                                    label: Text(
                                      StringsManager.directCall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),

                        Expanded(
                          flex: 6,
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              Routes.availableAppointmentsRoute,
                              arguments: doctor,
                            ),
                            child: Container(
                              padding: EdgeInsets.all(12.r),
                              decoration: BoxDecoration(
                                color: ColorsManager.figmaDetailMint,
                                borderRadius: BorderRadius.circular(19.r),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          StringsManager.availableAppointments,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: ColorsManager.figmaNavy,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Icon(
                                        Icons.calendar_month_rounded,
                                        color: ColorsManager.figmaNavy,
                                        size: 16.r,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.chevron_left_rounded,
                                        color: ColorsManager.figmaNavy,
                                        size: 20.r,
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: doctor.availableDays
                                              .take(3)
                                              .map(
                                                (day) => Expanded(
                                                  child: Container(
                                                    margin: EdgeInsets.symmetric(
                                                      horizontal: 2.w,
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      vertical: 6.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: ColorsManager
                                                          .figmaHeaderBlue,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        11.r,
                                                      ),
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          day.shortDay,
                                                          style: TextStyle(
                                                            color: ColorsManager
                                                                .figmaNavy,
                                                            fontSize: 11.sp,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                          ),
                                                        ),
                                                        Text(
                                                          day.shortDate,
                                                          style: TextStyle(
                                                            color: ColorsManager
                                                                .figmaTeal,
                                                            fontSize: 10.sp,
                                                            fontWeight:
                                                                FontWeight.w700,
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
                                        color: ColorsManager.figmaNavy,
                                        size: 20.r,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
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
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: ColorsManager.figmaDetailMint,
        borderRadius: BorderRadius.circular(21.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ColorsManager.figmaNavy, size: 24.r),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}
