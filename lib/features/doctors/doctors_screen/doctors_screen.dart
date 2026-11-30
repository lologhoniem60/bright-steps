import 'package:flutter/material.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/doctor_model.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = DoctorModel.specialtyFilters.first;
  String _selectedGovernorate = DoctorModel.governorates.first;
  final Set<int> _favoriteIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DoctorModel> get _filteredDoctors {
    final query = _searchController.text.trim().toLowerCase();
    return DoctorModel.mockDoctors.where((doctor) {
      final matchesQuery = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.primarySpecialty.toLowerCase().contains(query) ||
          doctor.specialties.any((s) => s.toLowerCase().contains(query));

      final matchesType = _selectedType == 'All' ||
          doctor.primarySpecialty == _selectedType ||
          doctor.specialties.contains(_selectedType);

      final matchesGov = _selectedGovernorate == StringsManager.allGovernorates ||
          doctor.governorate == _selectedGovernorate;

      return matchesQuery && matchesType && matchesGov;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final doctors = _filteredDoctors;

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header Banner
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F4FC),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                children: [
                  Row(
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
                      Image.asset(AssetsManager.appLogo, height: 30),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              StringsManager.doctors,
                              style: TextStyle(
                                color: ColorsManager.navy,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              StringsManager.doctorsSubtitle,
                              style: TextStyle(
                                color: ColorsManager.sky,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Image.asset(
                        AssetsManager.doctorHeaderBanner,
                        height: 88,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                children: [
                  // Search Field
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: StringsManager.searchForDoctor,
                      prefixIcon:
                          const Icon(Icons.search, color: ColorsManager.muted),
                      filled: true,
                      fillColor: ColorsManager.paleBlue.withValues(alpha: 0.7),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: ColorsManager.border.withValues(alpha: 0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: ColorsManager.blue,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Doctor Type Chips
                  const Text(
                    StringsManager.doctorType,
                    style: TextStyle(
                      color: ColorsManager.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: DoctorModel.specialtyFilters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final type = DoctorModel.specialtyFilters[index];
                        final isSelected = type == _selectedType;
                        return ChoiceChip(
                          label: Text(
                            type,
                            style: TextStyle(
                              color: isSelected
                                  ? ColorsManager.white
                                  : ColorsManager.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedType = type),
                          selectedColor: ColorsManager.blue,
                          backgroundColor: ColorsManager.paleBlue,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected
                                ? ColorsManager.blue
                                : ColorsManager.border.withValues(alpha: 0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Location Dropdown
                  const Text(
                    StringsManager.location,
                    style: TextStyle(
                      color: ColorsManager.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: ColorsManager.paleBlue.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: ColorsManager.border.withValues(alpha: 0.5),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedGovernorate,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: ColorsManager.navy,
                        ),
                        items: DoctorModel.governorates
                            .map(
                              (gov) => DropdownMenuItem(
                                value: gov,
                                child: Text(
                                  gov == StringsManager.allGovernorates
                                      ? StringsManager.selectGovernorate
                                      : gov,
                                  style: const TextStyle(
                                    color: ColorsManager.ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedGovernorate = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Doctor Cards
                  if (doctors.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          StringsManager.noDoctorsFound,
                          style: TextStyle(
                            color: ColorsManager.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    ...doctors.map(_buildDoctorCard),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(DoctorModel doctor) {
    final isFav = _favoriteIds.contains(doctor.id);
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.doctorDetailsRoute,
        arguments: doctor,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: ColorsManager.border.withValues(alpha: 0.55),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: ColorsManager.paleBlue,
              backgroundImage: AssetImage(doctor.avatarAsset),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          doctor.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ColorsManager.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        doctor.governorate,
                        style: const TextStyle(
                          color: ColorsManager.sky,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doctor.primarySpecialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ColorsManager.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB300),
                        size: 18,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        doctor.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: ColorsManager.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 30,
                          child: FilledButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              Routes.availableAppointmentsRoute,
                              arguments: doctor,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: ColorsManager.paleBlue,
                              foregroundColor: ColorsManager.navy,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              StringsManager.bookAppointment,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (isFav) {
                              _favoriteIds.remove(doctor.id);
                            } else {
                              _favoriteIds.add(doctor.id);
                            }
                          });
                        },
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav ? Colors.red : ColorsManager.muted,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
