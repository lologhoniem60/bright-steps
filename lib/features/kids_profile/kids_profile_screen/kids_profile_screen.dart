import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../models/child_model.dart';
import '../kids_profile_service.dart';
import '../widgets/choose_avatar_bottom_sheet.dart';

class KidsProfileScreen extends StatefulWidget {
  const KidsProfileScreen({super.key, this.existingChild});

  final ChildModel? existingChild;

  @override
  State<KidsProfileScreen> createState() => _KidsProfileScreenState();
}

class _KidsProfileScreenState extends State<KidsProfileScreen> {
  late final TextEditingController _fullNameController;
  DateTime? _selectedDateOfBirth;
  String _selectedGender = StringsManager.male;
  String _selectedAvatar = AssetsManager.avatar3;
  bool _isLoading = false;

  bool get _isEditMode => widget.existingChild != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingChild;
    _fullNameController = TextEditingController(text: existing?.name ?? '');
    if (existing != null) {
      _selectedDateOfBirth = existing.parsedBirthDate;
      if (existing.gender == StringsManager.male ||
          existing.gender == StringsManager.female) {
        _selectedGender = existing.gender!;
      }
      _selectedAvatar = AssetsManager.assetFromAvatarId(existing.avatarId);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }

  void _openAvatarBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChooseAvatarBottomSheet(
        selectedAvatar: _selectedAvatar,
        onAvatarSelected: (avatar) {
          setState(() {
            _selectedAvatar = avatar;
          });
        },
        onContinue: () {

        },
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 5),
      firstDate: DateTime(now.year - 18),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _selectedDateOfBirth = picked;
      });
    }
  }

  Future<void> _continue() async {
    if (_isLoading) return;

    final name = _fullNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter child full name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedDateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final parentId = widget.existingChild?.parentId ?? PrefsManager.getParentId();
    if (parentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parent session not found. Please sign in again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final avatarId = AssetsManager.avatarIdFromAsset(_selectedAvatar);
    final result = _isEditMode
        ? await KidsProfileService.updateChild(
            childId: widget.existingChild!.childId,
            name: name,
            gender: _selectedGender,
            birthDate: _selectedDateOfBirth!,
            avatarId: avatarId,
            parentId: parentId,
            conditionType: widget.existingChild!.conditionType,
          )
        : await KidsProfileService.createChild(
            name: name,
            gender: _selectedGender,
            birthDate: _selectedDateOfBirth!,
            avatarId: avatarId,
            parentId: parentId,
          );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Child profile updated successfully'
                : 'Child profile created successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
      if (_isEditMode || Navigator.canPop(context)) {
        Navigator.pop(context, result.child);
      } else {
        Navigator.pushReplacementNamed(context, Routes.homeRoute);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Failed to save child profile'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dobFormatted = _selectedDateOfBirth == null
        ? ''
        : '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}';

    return Scaffold(
      backgroundColor: ColorsManager.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ColorsManager.blue, size: 24.r),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          StringsManager.kidsProfile,
          style: TextStyle(
            color: ColorsManager.navy,
            fontWeight: FontWeight.w800,
            fontSize: 22.sp,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 18.h),
          child: Column(
            children: [
              GestureDetector(
                onTap: _openAvatarBottomSheet,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 82.r,
                      backgroundColor: ColorsManager.paleBlue,
                      backgroundImage: AssetImage(_selectedAvatar),
                    ),
                    Container(
                      padding: EdgeInsets.all(9.r),
                      decoration: BoxDecoration(
                        color: ColorsManager.blue,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 22.r,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 34.h),

              _buildFieldCard(
                icon: Icons.person_rounded,
                iconColor: const Color(0xFF9E5DF2),
                label: StringsManager.fullName,
                child: TextField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: TextStyle(
                    color: ColorsManager.ink,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 18.h),

              _buildFieldCard(
                icon: Icons.calendar_month_rounded,
                iconColor: const Color(0xFFFF6B6B),
                label: StringsManager.dateOfBirth,
                trailingIcon: Icons.calendar_today_rounded,
                onTap: _pickDateOfBirth,
                child: Text(
                  dobFormatted.isEmpty ? 'Select Date' : dobFormatted,
                  style: TextStyle(
                    color: dobFormatted.isEmpty
                        ? ColorsManager.muted
                        : ColorsManager.ink,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 18.h),

              _buildFieldCard(
                icon: Icons.male_rounded,
                iconColor: ColorsManager.blue,
                label: StringsManager.gender,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedGender,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down_rounded, size: 24.r),
                    items: [StringsManager.male, StringsManager.female]
                        .map(
                          (g) => DropdownMenuItem(
                            value: g,
                            child: Text(
                              g,
                              style: TextStyle(
                                color: ColorsManager.ink,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedGender = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              SizedBox(height: 38.h),

              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: FilledButton(
                  onPressed: _isLoading ? null : _continue,
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.navy,
                    shape: const StadiumBorder(),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 24.r,
                          width: 24.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              StringsManager.continueText,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17.sp,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(Icons.arrow_forward_rounded, size: 20.r),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Widget child,
    IconData? trailingIcon,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 62.h,
      decoration: BoxDecoration(
        color: ColorsManager.figmaIceBlue,
        borderRadius: BorderRadius.circular(18.r),
        border: const Border.fromBorderSide(
          BorderSide(color: ColorsManager.figmaSkySurface),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 26.r),
          SizedBox(width: 14.w),
          Text(
            label,
            style: TextStyle(
              color: ColorsManager.ink,
              fontWeight: FontWeight.w600,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: child,
            ),
          ),
          if (trailingIcon != null)
            IconButton(
              icon: Icon(trailingIcon, color: const Color(0xFFFF6B6B), size: 22.r),
              onPressed: onTap,
            ),
        ],
      ),
    );
  }
}
