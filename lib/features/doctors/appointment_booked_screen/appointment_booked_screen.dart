import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../widgets/doctor_avatar_image.dart';

class AppointmentBookedScreen extends StatelessWidget {
  const AppointmentBookedScreen({super.key, required this.booking});

  final AppointmentBookingModel booking;

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  String _formatClinicLine(String rawAddress) {
    final trimmed = rawAddress.trim();
    final commaIdx = trimmed.indexOf(',');
    if (trimmed.toLowerCase().contains('clinic') && commaIdx != -1) {
      final locationPart = trimmed.substring(commaIdx + 1).trim();
      return '${StringsManager.clinicPrefix}  $locationPart';
    }
    return '${StringsManager.clinicPrefix}  $trimmed';
  }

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
          padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 24.h),
          child: Column(
            children: [
              SizedBox(
                width: 196.w,
                height: 162.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 10.w,
                      top: 0,
                      child: Image.asset(
                        AssetsManager.appointmentBookedCalendar,
                        width: 154.w,
                        height: 154.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      right: 8.w,
                      bottom: 0,
                      child: Image.asset(
                        AssetsManager.appointmentBookedCheck,
                        width: 77.w,
                        height: 77.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                StringsManager.appointmentBookedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w800,
                  shadows: _textShadow,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                StringsManager.appointmentBookedSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.figmaTeal,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 20.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
                decoration: BoxDecoration(
                  color: ColorsManager.white,
                  borderRadius: BorderRadius.circular(31.r),
                  boxShadow: [
                    BoxShadow(
                      color: ColorsManager.figmaDropShadow,
                      blurRadius: 6.r,
                      spreadRadius: 3.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      leading: _buildWhiteIconCircle(
                        ClipOval(
                          child: Image.asset(
                            childAvatar,
                            width: 58.w,
                            height: 58.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      label: StringsManager.childLabel,
                      labelColor: ColorsManager.figmaNavy,
                      value: childName,
                      valueColor: ColorsManager.figmaTeal,
                    ),
                    _buildTealDivider(),
                    _buildSummaryRow(
                      leading: _buildWhiteIconCircle(
                        ClipOval(
                          child: DoctorAvatarImage(
                            doctor: booking.doctor,
                            width: 52.w,
                            height: 52.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      label: StringsManager.doctorLabel,
                      labelColor: ColorsManager.figmaTeal,
                      value: booking.doctor.name,
                      valueColor: ColorsManager.figmaNavy,
                      subtitle: _formatClinicLine(booking.doctor.clinicAddress),
                    ),
                    _buildTealDivider(),
                    _buildSummaryRow(
                      leading: _buildWhiteIconCircle(
                        Image.asset(
                          AssetsManager.figmaCalendarIcon,
                          width: 40.w,
                          height: 42.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                      label: StringsManager.dateLabel,
                      labelColor: ColorsManager.figmaTeal,
                      value: booking.dateLabel,
                      valueColor: ColorsManager.figmaNavy,
                    ),
                    _buildTealDivider(),
                    _buildSummaryRow(
                      leading: _buildWhiteIconCircle(
                        Image.asset(
                          AssetsManager.figmaClockIcon,
                          width: 48.w,
                          height: 48.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                      label: StringsManager.timeLabel,
                      labelColor: ColorsManager.figmaTeal,
                      value: booking.timeSlot,
                      valueColor: ColorsManager.figmaNavy,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    Routes.homeRoute,
                    (route) => false,
                  );
                },
                child: Container(
                  width: 190.w,
                  height: 56.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ColorsManager.figmaBlue,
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
                    StringsManager.done,
                    style: TextStyle(
                      color: ColorsManager.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      shadows: _textShadow,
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

  Widget _buildWhiteIconCircle(Widget child) {
    return Container(
      width: 67.w,
      height: 64.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ColorsManager.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x14000000)),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTealDivider() {
    return Container(
      height: 1.1,
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 16.h),
      color: ColorsManager.figmaTeal,
    );
  }

  Widget _buildSummaryRow({
    required Widget leading,
    required String label,
    required Color labelColor,
    required String value,
    required Color valueColor,
    String? subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        leading,
        SizedBox(width: 18.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  shadows: _textShadow,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  shadows: _textShadow,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaCyan,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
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
