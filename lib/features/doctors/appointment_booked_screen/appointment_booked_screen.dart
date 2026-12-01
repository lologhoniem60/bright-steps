import 'package:flutter/material.dart';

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
      backgroundColor: const Color(0xFFD6EAF8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Calendar + Checkmark Illustration
              SizedBox(
                height: 130,
                width: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.appointmentBookedCalendar,
                      height: 110,
                      fit: BoxFit.contain,
                    ),
                    Positioned(
                      right: 6,
                      bottom: 4,
                      child: Image.asset(
                        AssetsManager.appointmentBookedCheck,
                        height: 54,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                StringsManager.appointmentBookedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                StringsManager.appointmentBookedSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.sky,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 28),

              // Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ColorsManager.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: ColorsManager.paleBlue,
                        backgroundImage: AssetImage(childAvatar),
                      ),
                      label: StringsManager.childLabel,
                      value: childName,
                    ),
                    const Divider(height: 24),
                    _buildSummaryRow(
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: ColorsManager.paleBlue,
                        backgroundImage: AssetImage(booking.doctor.avatarAsset),
                      ),
                      label: StringsManager.doctorLabel,
                      value: booking.doctor.name,
                      subtitle: booking.doctor.clinicAddress,
                    ),
                    const Divider(height: 24),
                    _buildSummaryRow(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: ColorsManager.paleBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: ColorsManager.blue,
                        ),
                      ),
                      label: StringsManager.dateLabel,
                      value: booking.dateLabel,
                    ),
                    const Divider(height: 24),
                    _buildSummaryRow(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: ColorsManager.paleBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.access_time_rounded,
                          color: ColorsManager.cyan,
                        ),
                      ),
                      label: StringsManager.timeLabel,
                      value: booking.timeSlot,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Done Button
              SizedBox(
                width: 180,
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.homeRoute,
                      (route) => false,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    StringsManager.done,
                    style: TextStyle(
                      fontSize: 16,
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
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: ColorsManager.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ColorsManager.sky,
                    fontSize: 11,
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
