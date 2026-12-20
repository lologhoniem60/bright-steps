import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';
import '../../kids_profile/kids_profile_service.dart';
import '../doctors_service.dart';
import '../widgets/doctor_avatar_image.dart';

class AvailableAppointmentsScreen extends StatefulWidget {
  const AvailableAppointmentsScreen({
    super.key,
    required this.doctor,
    this.loadFromApi = true,
  });

  final DoctorModel doctor;
  final bool loadFromApi;

  @override
  State<AvailableAppointmentsScreen> createState() =>
      _AvailableAppointmentsScreenState();
}

class _AvailableAppointmentsScreenState
    extends State<AvailableAppointmentsScreen> {
  final Map<int, String> _selectedSlots = {};
  List<AppointmentDayModel> _days = const [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFavorite = false;
  int? _bookingDayIndex;

  List<Shadow> get _textShadow => [
        Shadow(
          color: ColorsManager.figmaDropShadow,
          offset: Offset(0, 4.h),
          blurRadius: 4.r,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _days = List<AppointmentDayModel>.from(widget.doctor.availableDays);
    if (widget.loadFromApi) {
      _loadAvailableSlots();
    }
  }

  Future<void> _loadAvailableSlots() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await DoctorsService.fetchAvailableSlots(
      widget.doctor.id,
      days: 7,
    );
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _days = result.days;
        _selectedSlots.clear();
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  Future<int?> _resolveActiveChildId() async {
    final cached = PrefsManager.getChildId();
    if (cached != null && cached > 0) return cached;

    final parentId = PrefsManager.getParentId();
    if (parentId == null) return null;

    final children = await KidsProfileService.getChildrenByParent(parentId);
    final selected = KidsProfileService.resolveSelectedChild(children);
    return selected?.childId;
  }

  Future<void> _bookSlot(
    AppointmentDayModel day,
    String slot,
    int dayIndex,
  ) async {
    if (_bookingDayIndex != null) return;
    setState(() => _bookingDayIndex = dayIndex);

    final childId = await _resolveActiveChildId();
    if (!mounted) return;

    if (childId == null || childId <= 0) {
      setState(() => _bookingDayIndex = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a child profile before booking.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final consultationDate = DoctorsService.combineDateAndTimeSlot(day, slot);
    final childName = PrefsManager.getChildName()?.trim();
    final notes = (childName != null && childName.isNotEmpty)
        ? 'Child: $childName'
        : null;

    final result = await DoctorsService.bookConsultation(
      doctorId: widget.doctor.id,
      childId: childId,
      consultationDate: consultationDate,
      timeSlot: slot,
      notes: notes,
    );

    if (!mounted) return;
    setState(() => _bookingDayIndex = null);

    if (result.isSuccess) {
      await Navigator.pushNamed(
        context,
        Routes.appointmentBookedRoute,
        arguments: AppointmentBookingModel(
          doctor: widget.doctor,
          dateLabel: day.fullDateLabel,
          timeSlot: slot,
          consultation: result.consultation,
        ),
      );
      if (mounted && widget.loadFromApi) {
        await _loadAvailableSlots();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ??
                'Could not book appointment. Please try again.',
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
        child: RefreshIndicator(
          color: ColorsManager.figmaBlue,
          onRefresh: _loadAvailableSlots,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: 20.h),
            children: [
              _buildHeader(context, doctor),
              _buildDoctorInfoStrip(doctor),
              SizedBox(height: 6.h),
              if (_isLoading)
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
                    horizontal: 28.w,
                    vertical: 40.h,
                  ),
                  child: Column(
                    children: [
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ColorsManager.figmaNavy,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      FilledButton(
                        onPressed: _loadAvailableSlots,
                        style: FilledButton.styleFrom(
                          backgroundColor: ColorsManager.figmaNavy,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else if (_days.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 28.w,
                    vertical: 48.h,
                  ),
                  child: Text(
                    'No available appointments for ${doctor.name} right now.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ColorsManager.figmaTeal,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                for (int dayIndex = 0; dayIndex < _days.length; dayIndex++) ...[
                  if (dayIndex > 0) SizedBox(height: 18.h),
                  _buildDayCard(_days[dayIndex], dayIndex),
                ],
            ],
          ),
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
    final slotItems = day.resolvedSlots;
    final defaultOpenSlot = day.firstAvailableSlot?.timeSlot;
    final currentSelected = _selectedSlots[dayIndex];
    final selectedSlot = (currentSelected != null &&
            slotItems.any(
              (s) => s.timeSlot == currentSelected && !s.isBooked,
            ))
        ? currentSelected
        : defaultOpenSlot;
    final hasAvailable = selectedSlot != null;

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
          if (slotItems.length <= 3)
            Row(
              children: [
                Expanded(
                  child: _buildBookButton(
                    day: day,
                    selectedSlot: selectedSlot,
                    dayIndex: dayIndex,
                    enabled: hasAvailable,
                  ),
                ),
                for (int i = 0; i < slotItems.length; i++) ...[
                  SizedBox(width: 7.w),
                  Expanded(
                    child: _buildSlotChip(
                      slot: slotItems[i],
                      isSelected: slotItems[i].timeSlot == selectedSlot,
                      onTap: slotItems[i].isBooked
                          ? null
                          : () {
                              setState(() {
                                _selectedSlots[dayIndex] =
                                    slotItems[i].timeSlot;
                              });
                            },
                    ),
                  ),
                ],
              ],
            )
          else
            Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: slotItems.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8.w,
                    mainAxisSpacing: 10.h,
                    childAspectRatio: 2.1,
                  ),
                  itemBuilder: (_, i) {
                    final slot = slotItems[i];
                    return _buildSlotChip(
                      slot: slot,
                      isSelected: slot.timeSlot == selectedSlot,
                      onTap: slot.isBooked
                          ? null
                          : () {
                              setState(() {
                                _selectedSlots[dayIndex] = slot.timeSlot;
                              });
                            },
                    );
                  },
                ),
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: _buildBookButton(
                    day: day,
                    selectedSlot: selectedSlot,
                    dayIndex: dayIndex,
                    enabled: hasAvailable,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildBookButton({
    required AppointmentDayModel day,
    required String? selectedSlot,
    required int dayIndex,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled && _bookingDayIndex == null && selectedSlot != null
          ? () => _bookSlot(day, selectedSlot, dayIndex)
          : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          constraints: BoxConstraints(minHeight: 58.h),
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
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
                        enabled ? StringsManager.book : 'Full',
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
    );
  }

  Widget _buildSlotChip({
    required AvailableSlotModel slot,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final isBooked = slot.isBooked;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 58.h),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isBooked
              ? const Color(0xFFE5E9EE)
              : isSelected
                  ? const Color(0xFF9ACCE0)
                  : ColorsManager.figmaSlotHeader,
          borderRadius: BorderRadius.circular(7.r),
          border: !isBooked && isSelected
              ? Border.all(color: ColorsManager.figmaNavy, width: 1.4)
              : null,
          boxShadow: [
            BoxShadow(
              color: ColorsManager.figmaDropShadow,
              blurRadius: 4.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            slot.timeSlot,
            maxLines: 1,
            style: TextStyle(
              color: isBooked ? ColorsManager.muted : ColorsManager.figmaNavy,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w800,
              decoration:
                  isBooked ? TextDecoration.lineThrough : TextDecoration.none,
              shadows: isBooked ? null : _textShadow,
            ),
          ),
        ),
      ),
    );
  }
}
