import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/validations/validations.dart';
import '../../../core/widgets/custom_primary_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import 'forget_password_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.email = '',
    this.code = '',
  });

  final String email;
  final String code;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_formKey.currentState?.validate() != true || _isLoading) return;

    setState(() => _isLoading = true);
    final result = await ForgetPasswordService.resetPassword(
      email: widget.email,
      code: widget.code,
      newPassword: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Password reset successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, Routes.passwordSuccessRoute);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Failed to reset password'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 22.h),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 22.h),
                Image.asset(
                  AssetsManager.createNewPassword,
                  height: 180.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 30.h),
                Text(
                  StringsManager.createNewPasswordTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.navy,
                    fontSize: 27.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  StringsManager.createNewPasswordSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.sky,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 30.h),
                CustomTextField(
                  controller: _passwordController,
                  validator: Validations.validatePassword,
                  hint: StringsManager.newPasswordHint,
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscureNew,
                  suffix: IconButton(
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 21.r,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  controller: _confirmPasswordController,
                  validator: (val) => Validations.validatePasswordConfirmation(
                    _passwordController.text,
                    val,
                  ),
                  hint: StringsManager.confirmPasswordHint,
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscureConfirm,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 21.r,
                    ),
                  ),
                ),
                SizedBox(height: 36.h),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomPrimaryButton(
                        label: StringsManager.savePassword,
                        onPressed: _savePassword,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
