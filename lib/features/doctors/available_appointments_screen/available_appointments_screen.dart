import 'package:flutter/material.dart';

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
            // Top Header
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F4FC),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(26)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: ColorsManager.navy,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          StringsManager.availableAppointments,
                          style: TextStyle(
                            color: ColorsManager.navy,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          StringsManager.availableAppointmentsSubtitle,
                          style: TextStyle(
                            color: ColorsManager.sky,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: ColorsManager.white,
                    backgroundImage: AssetImage(doctor.avatarAsset),
                  ),
                ],
              ),
            ),

            // Doctor Mini Summary Card
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: ColorsManager.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: ColorsManager.border.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFB300),
                              size: 16,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              doctor.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: ColorsManager.navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '(${doctor.reviewsCount} reviews)',
                          style: const TextStyle(
                            color: ColorsManager.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 30,
                      width: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      color: ColorsManager.border.withValues(alpha: 0.5),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorsManager.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            doctor.primarySpecialty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ColorsManager.sky,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: ColorsManager.paleBlue,
                      backgroundImage: AssetImage(doctor.avatarAsset),
                    ),
                  ],
                ),
              ),
            ),

            // Days & Time Slots List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                itemCount: doctor.availableDays.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, dayIndex) {
                  final day = doctor.availableDays[dayIndex];
                  final selectedSlot =
                      _selectedSlots[dayIndex] ?? day.slots.first;

                  return Container(
                    decoration: BoxDecoration(
                      color: ColorsManager.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: ColorsManager.border.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFFD9ECFA),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(17),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                day.fullDateLabel,
                                style: const TextStyle(
                                  color: ColorsManager.navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_month_outlined,
                                color: ColorsManager.navy,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () => _bookSlot(day, selectedSlot),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ColorsManager.navy,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        StringsManager.book,
                                        style: TextStyle(
                                          color: ColorsManager.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.check_box_outlined,
                                        color: ColorsManager.white,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: day.slots.map((slot) {
                                    final isSelected = slot == selectedSlot;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedSlots[dayIndex] = slot;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? ColorsManager.blue
                                              : ColorsManager.paleBlue,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isSelected
                                                ? ColorsManager.blue
                                                : ColorsManager.border
                                                    .withValues(alpha: 0.6),
                                          ),
                                        ),
                                        child: Text(
                                          slot,
                                          style: TextStyle(
                                            color: isSelected
                                                ? ColorsManager.white
                                                : ColorsManager.navy,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
