import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/colors_manager.dart';
import '../../../core/validations/password_criteria_validations.dart';

class PasswordCriteriaWidget extends StatelessWidget {
  const PasswordCriteriaWidget({
    super.key,
    required this.password,
  });

  final String password;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCriterion(
          'At least 8 characters',
          PasswordCriteriaValidations.hasMinLength(password),
        ),
        SizedBox(height: 5.h),
        _buildCriterion(
          'At least one uppercase letter',
          PasswordCriteriaValidations.hasUppercase(password),
        ),
        SizedBox(height: 5.h),
        _buildCriterion(
          'At least one lowercase letter',
          PasswordCriteriaValidations.hasLowercase(password),
        ),
        SizedBox(height: 5.h),
        _buildCriterion(
          'At least one number',
          PasswordCriteriaValidations.hasNumber(password),
        ),
        SizedBox(height: 5.h),
        _buildCriterion(
          'At least one special character (!@#\$&*~)',
          PasswordCriteriaValidations.hasSpecialCharacter(password),
        ),
      ],
    );
  }

  Widget _buildCriterion(String text, bool met) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 18.r,
          color: met ? Colors.green : ColorsManager.muted,
        ),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            color: met ? ColorsManager.ink : ColorsManager.muted,
            fontWeight: met ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
