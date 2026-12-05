import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class AvailableAppointmentsScreen extends StatefulWidget {
  const AvailableAppointmentsScreen({super.key, required this.doctor});

  final DoctorModel doctor;

  @override
  State<AvailableAppointmentsScreen> createState() =>
      _AvailableAppointmentsScreenState();
}

class _AvailableAppointmentsScreenState
    extends State<AvailableAppointmentsScreen> {
  final Map<int, String> _selectedSlots = {};

  void _bookSlot(AppointmentDayModel day, String slot) {
    Navigator.pushNamed(
      context,
      Routes.appointmentBookedRoute,
      arguments: AppointmentBookingModel(
        doctor: widget.doctor,
        dateLabel: day.fullDateLabel,
        timeSlot: slot,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorsManager.figmaIceBlue,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(24.r)),
              ),
              padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 20.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: const BoxDecoration(
                        color: ColorsManager.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: ColorsManager.figmaNavy,
                        size: 18.r,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          StringsManager.availableAppointments,
                          style: TextStyle(
                            color: ColorsManager.figmaNavy,
                            fontSize: 32.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          StringsManager.availableAppointmentsSubtitle,
                          style: TextStyle(
                            color: ColorsManager.figmaTeal,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  CircleAvatar(
                    radius: 48.r,
                    backgroundColor: ColorsManager.white,
                    backgroundImage: AssetImage(doctor.avatarAsset),
                  ),
                ],
              ),
            ),

            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              decoration: const BoxDecoration(
                color: ColorsManager.white,
                border: Border(
                  bottom: BorderSide(
                    color: ColorsManager.figmaSlotHeader,
                    width: 1.2,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: const Color(0xFFFFB300),
                            size: 18.r,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            doctor.rating.toStringAsFixed(1),
                            style: TextStyle(
                              color: ColorsManager.figmaNavy,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '(${doctor.reviewsCount} reviews)',
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 36.h,
                    width: 1.2,
                    margin: EdgeInsets.symmetric(horizontal: 14.w),
                    color: ColorsManager.figmaSlotHeader,
                  ),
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
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          doctor.primarySpecialty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ColorsManager.figmaTeal,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 36.h,
                    width: 1.2,
                    margin: EdgeInsets.symmetric(horizontal: 12.w),
                    color: ColorsManager.figmaSlotHeader,
                  ),
                  CircleAvatar(
                    radius: 22.r,
                    backgroundColor: ColorsManager.figmaIceBlue,
                    backgroundImage: AssetImage(doctor.avatarAsset),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 28.h),
                itemCount: doctor.availableDays.length,
                separatorBuilder: (_, _) => SizedBox(height: 22.h),
                itemBuilder: (context, dayIndex) {
                  final day = doctor.availableDays[dayIndex];
                  final selectedSlot =
                      _selectedSlots[dayIndex] ?? day.slots.first;

                  return Column(
                    children: [

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: ColorsManager.figmaSlotHeader,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              day.fullDateLabel,
                              style: TextStyle(
                                color: ColorsManager.figmaNavy,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Icon(
                              Icons.calendar_month_outlined,
                              color: ColorsManager.figmaNavy,
                              size: 22.r,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),

                      Row(
                        children: [
                          InkWell(
                            onTap: () => _bookSlot(day, selectedSlot),
                            borderRadius: BorderRadius.circular(7.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    StringsManager.book,
                                    style: TextStyle(
                                      color: ColorsManager.figmaNavy,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(
                                    Icons.check_box_outlined,
                                    color: ColorsManager.figmaNavy,
                                    size: 18.r,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Row(
                              children: [
                                for (int i = 0; i < day.slots.length; i++) ...[
                                  if (i > 0) SizedBox(width: 8.w),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedSlots[dayIndex] =
                                              day.slots[i];
                                        });
                                      },
                                      child: Container(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 10.h),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: day.slots[i] == selectedSlot
                                              ? ColorsManager.figmaSlotActive
                                              : ColorsManager.figmaIceBlue,
                                          borderRadius:
                                              BorderRadius.circular(7.r),
                                          border: Border.all(
                                            color: day.slots[i] == selectedSlot
                                                ? ColorsManager.figmaSlotActive
                                                : ColorsManager.figmaSlotHeader,
                                          ),
                                        ),
                                        child: Text(
                                          day.slots[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: day.slots[i] == selectedSlot
                                                ? ColorsManager.white
                                                : ColorsManager.figmaNavy,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
