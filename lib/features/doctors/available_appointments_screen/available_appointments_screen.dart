import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../doctors_service.dart';
import '../widgets/doctor_avatar_image.dart';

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
  bool _isFavorite = false;
  int? _bookingDayIndex;

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  Future<void> _bookSlot(
    AppointmentDayModel day,
    String slot,
    int dayIndex,
  ) async {
    if (_bookingDayIndex != null) return;
    setState(() => _bookingDayIndex = dayIndex);

    final consultationDate = DoctorsService.combineDateAndTimeSlot(day, slot);
    final childName = PrefsManager.getChildName()?.trim();
    final childId = PrefsManager.getChildId();
    final notes = (childName != null && childName.isNotEmpty)
        ? 'Child: $childName${childId != null ? ' (ID: $childId)' : ''}'
        : null;

    final result = await DoctorsService.bookConsultation(
      doctorId: widget.doctor.id,
      consultationDate: consultationDate,
      notes: notes,
    );

    if (!mounted) return;
    setState(() => _bookingDayIndex = null);

    if (result.isSuccess) {
      Navigator.pushNamed(
        context,
        Routes.appointmentBookedRoute,
        arguments: AppointmentBookingModel(
          doctor: widget.doctor,
          dateLabel: day.fullDateLabel,
          timeSlot: slot,
          consultation: result.consultation,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ?? 'Could not book appointment. Please try again.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.only(bottom: 20.h),
          children: [
            _buildHeader(context, doctor),
            _buildDoctorInfoStrip(doctor),
            SizedBox(height: 6.h),
            for (int dayIndex = 0;
                dayIndex < doctor.availableDays.length;
                dayIndex++) ...[
              if (dayIndex > 0) SizedBox(height: 18.h),
              _buildDayCard(doctor.availableDays[dayIndex], dayIndex),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DoctorModel doctor) {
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
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 14.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              GestureDetector(
                onTap: () => setState(() => _isFavorite = !_isFavorite),
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  margin: EdgeInsets.only(right: 8.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ColorsManager.black, width: 1.4),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _isFavorite ? Colors.red : ColorsManager.black,
                    size: 14.r,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: 34.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      StringsManager.availableAppointments,
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 34.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        shadows: _textShadow,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      StringsManager.availableAppointmentsSubtitle,
                      style: TextStyle(
                        color: ColorsManager.figmaTeal,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 6.w),
              DoctorAvatarImage(
                doctor: doctor,
                width: 148.w,
                height: 154.h,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorInfoStrip(DoctorModel doctor) {
    return Container(
      width: double.infinity,
      color: ColorsManager.white,
      padding: EdgeInsets.fromLTRB(12.w, 14.h, 16.w, 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            children: [
              Container(
                constraints: BoxConstraints(minWidth: 66.w, minHeight: 33.h),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: ColorsManager.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: ColorsManager.figmaDropShadow,
                      blurRadius: 4.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AssetsManager.figmaStarGold,
                      width: 21.w,
                      height: 19.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      doctor.rating.toStringAsFixed(1),
                      style: TextStyle(
                        color: ColorsManager.figmaNavy,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        shadows: _textShadow,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                '(${doctor.reviewsCount} reviews)',
                style: TextStyle(
                  color: ColorsManager.figmaNavy,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          _buildCyanVerticalBar(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  doctor.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaNavy,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    shadows: _textShadow,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  doctor.primarySpecialty,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ColorsManager.figmaTeal,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _buildCyanVerticalBar(),
          DoctorAvatarImage(
            doctor: doctor,
            width: 42.w,
            height: 42.h,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildCyanVerticalBar() {
    return Container(
      width: 6.w,
      height: 68.h,
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1CC2DC),
            Color(0xFF39D2EB),
          ],
        ),
        borderRadius: BorderRadius.circular(3.r),
      ),
    );
  }

  Widget _buildDayCard(AppointmentDayModel day, int dayIndex) {
    final selectedSlot = _selectedSlots[dayIndex] ?? day.slots.first;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(6.w, 8.h, 6.w, 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        border: Border.all(color: ColorsManager.figmaTeal, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaDropShadow,
            blurRadius: 4.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: 66.h),
            margin: EdgeInsets.symmetric(horizontal: 12.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: ColorsManager.figmaIceBlue,
              border:
                  Border.all(color: ColorsManager.figmaSlotActive, width: 1.1),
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
                SizedBox(width: 24.r),
                Expanded(
                  child: Text(
                    day.fullDateLabel,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.figmaNavy,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      shadows: _textShadow,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  color: ColorsManager.figmaTeal,
                  size: 24.r,
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _bookingDayIndex == null
                      ? () => _bookSlot(day, selectedSlot, dayIndex)
                      : null,
                  child: Container(
                    constraints: BoxConstraints(minHeight: 58.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.figmaBookCream,
                      borderRadius: BorderRadius.circular(7.r),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsManager.figmaDropShadow,
                          blurRadius: 4.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: _bookingDayIndex == dayIndex
                        ? Center(
                            child: SizedBox(
                              width: 22.r,
                              height: 22.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: ColorsManager.figmaNavy,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  StringsManager.book,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ColorsManager.figmaNavy,
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w800,
                                    shadows: _textShadow,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.check_box_outlined,
                                color: ColorsManager.figmaTeal,
                                size: 26.r,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              for (int i = 0; i < day.slots.length; i++) ...[
                SizedBox(width: 7.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedSlots[dayIndex] = day.slots[i];
                      });
                    },
                    child: Container(
                      constraints: BoxConstraints(minHeight: 58.h),
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: day.slots[i] == selectedSlot
                            ? const Color(0xFF9ACCE0)
                            : ColorsManager.figmaSlotHeader,
                        borderRadius: BorderRadius.circular(7.r),
                        border: day.slots[i] == selectedSlot
                            ? Border.all(
                                color: ColorsManager.figmaNavy,
                                width: 1.4,
                              )
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: ColorsManager.figmaDropShadow,
                            blurRadius: 4.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Text(
                        day.slots[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w800,
                          shadows: _textShadow,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
