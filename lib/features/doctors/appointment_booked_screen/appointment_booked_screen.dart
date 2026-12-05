import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class AppointmentBookedScreen extends StatelessWidget {
  const AppointmentBookedScreen({super.key, required this.booking});

  final AppointmentBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final childName = PrefsManager.getChildName()?.trim().isNotEmpty == true
        ? PrefsManager.getChildName()!.trim()
        : StringsManager.childProfile;
    final childAvatar =
        AssetsManager.assetFromAvatarId(PrefsManager.getChildAvatarId());

    return Scaffold(
      backgroundColor: ColorsManager.figmaSkySurface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 28.h),
          child: Column(
            children: [
              SizedBox(height: 20.h),

              SizedBox(
                height: 154.h,
                width: 164.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.appointmentBookedCalendar,
                      height: 132.h,
                      fit: BoxFit.contain,
                    ),
                    Positioned(
                      right: 6.w,
                      bottom: 4.h,
                      child: Image.asset(
                        AssetsManager.appointmentBookedCheck,
                        height: 66.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                StringsManager.appointmentBookedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                StringsManager.appointmentBookedSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.figmaTeal,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              SizedBox(height: 32.h),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: ColorsManager.white,
                  borderRadius: BorderRadius.circular(31.r),
                  boxShadow: [
                    BoxShadow(
                      color: ColorsManager.figmaShadow,
                      blurRadius: 14.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      leading: CircleAvatar(
                        radius: 26.r,
                        backgroundColor: ColorsManager.figmaIceBlue,
                        backgroundImage: AssetImage(childAvatar),
                      ),
                      label: StringsManager.childLabel,
                      value: childName,
                    ),
                    Divider(height: 26.h),
                    _buildSummaryRow(
                      leading: CircleAvatar(
                        radius: 26.r,
                        backgroundColor: ColorsManager.figmaIceBlue,
                        backgroundImage: AssetImage(booking.doctor.avatarAsset),
                      ),
                      label: StringsManager.doctorLabel,
                      value: booking.doctor.name,
                      subtitle: booking.doctor.clinicAddress,
                    ),
                    Divider(height: 26.h),
                    _buildSummaryRow(
                      leading: Container(
                        width: 50.r,
                        height: 50.r,
                        decoration: BoxDecoration(
                          color: ColorsManager.figmaIceBlue,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.calendar_month_rounded,
                          color: ColorsManager.figmaBlue,
                          size: 26.r,
                        ),
                      ),
                      label: StringsManager.dateLabel,
                      value: booking.dateLabel,
                    ),
                    Divider(height: 26.h),
                    _buildSummaryRow(
                      leading: Container(
                        width: 50.r,
                        height: 50.r,
                        decoration: BoxDecoration(
                          color: ColorsManager.figmaIceBlue,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.access_time_rounded,
                          color: ColorsManager.figmaCyan,
                          size: 26.r,
                        ),
                      ),
                      label: StringsManager.timeLabel,
                      value: booking.timeSlot,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),

              SizedBox(
                width: 204.w,
                height: 52.h,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.homeRoute,
                      (route) => false,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.figmaBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    StringsManager.done,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required Widget leading,
    required String label,
    required String value,
    String? subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        leading,
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: ColorsManager.muted,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                value,
                style: TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.sky,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
