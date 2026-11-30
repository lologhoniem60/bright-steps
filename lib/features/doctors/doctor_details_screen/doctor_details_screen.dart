import 'package:flutter/material.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({super.key, required this.doctor});

  final DoctorModel doctor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Doctor Header
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F4FC),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(26)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doctor.name,
                                style: const TextStyle(
                                  color: ColorsManager.navy,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                doctor.primarySpecialty,
                                style: const TextStyle(
                                  color: ColorsManager.sky,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  Routes.doctorReviewsRoute,
                                  arguments: doctor,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ColorsManager.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: ColorsManager.border
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Color(0xFFFFB300),
                                        size: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${doctor.rating.toStringAsFixed(1)} (${doctor.reviewsCount} reviews)',
                                        style: const TextStyle(
                                          color: ColorsManager.navy,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: ColorsManager.white,
                          backgroundImage: AssetImage(doctor.avatarAsset),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Specialties Section
                    _buildSectionCard(
                      icon: Icons.medical_services_outlined,
                      title: StringsManager.specialties,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: doctor.specialties
                            .map(
                              (specialty) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorsManager.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: ColorsManager.border
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Text(
                                  specialty,
                                  style: const TextStyle(
                                    color: ColorsManager.navy,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // About the Doctor
                    _buildSectionCard(
                      icon: Icons.person_outline_rounded,
                      title: StringsManager.aboutTheDoctor,
                      child: Text(
                        doctor.about,
                        style: const TextStyle(
                          color: ColorsManager.ink,
                          fontSize: 13,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Location & Address
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ColorsManager.paleBlue.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: ColorsManager.border.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              AssetsManager.clinicMapPreview,
                              width: 118,
                              height: 96,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        StringsManager.locationAndAddress,
                                        style: TextStyle(
                                          color: ColorsManager.navy,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  doctor.clinicAddress,
                                  style: const TextStyle(
                                    color: ColorsManager.ink,
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 30,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(doctor.clinicAddress),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: ColorsManager.blue,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                    child: const Text(
                                      StringsManager.seeOnMap,
                                      style: TextStyle(
                                        color: ColorsManager.blue,
                                        fontSize: 11,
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
                    const SizedBox(height: 16),

                    // Contact & Available Appointments Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Contact Card
                        Expanded(
                          flex: 4,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  ColorsManager.paleBlue.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: ColorsManager.border
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.call_outlined,
                                      color: ColorsManager.navy,
                                      size: 16,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      StringsManager.contact,
                                      style: TextStyle(
                                        color: ColorsManager.navy,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  height: 36,
                                  child: FilledButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${doctor.name}: ${doctor.phone}',
                                          ),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ColorsManager.blue,
                                      shape: const StadiumBorder(),
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: const Text(
                                      StringsManager.directCall,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Available Appointments Card
                        Expanded(
                          flex: 6,
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              Routes.availableAppointmentsRoute,
                              arguments: doctor,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ColorsManager.paleBlue
                                    .withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: ColorsManager.border
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    StringsManager.availableAppointments,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: ColorsManager.navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: doctor.availableDays
                                        .take(3)
                                        .map(
                                          (day) => Expanded(
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 3,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: ColorsManager.white,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: ColorsManager.border
                                                      .withValues(alpha: 0.6),
                                                ),
                                              ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    day.shortDay,
                                                    style: const TextStyle(
                                                      color: ColorsManager.navy,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  Text(
                                                    day.shortDate,
                                                    style: const TextStyle(
                                                      color: ColorsManager.sky,
                                                      fontSize: 10,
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorsManager.paleBlue.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ColorsManager.border.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ColorsManager.blue, size: 19),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: ColorsManager.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
