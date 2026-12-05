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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_formKey.currentState?.validate() != true || _isLoading) return;

    setState(() => _isLoading = true);
    final result = await ForgetPasswordService.forgotPassword(
      emailOrPhone: _emailController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Verification code sent'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushNamed(
        context,
        Routes.otpRoute,
        arguments: _emailController.text.trim(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Failed to send verification code'),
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
          padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 18.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: ColorsManager.ink, size: 24.r),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Image.asset(AssetsManager.appLogo, height: 50.h),
                    SizedBox(width: 48.w),
                  ],
                ),
                SizedBox(height: 18.h),
                Text(
                  StringsManager.forgotPasswordTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.navy,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 26.h),
                Image.asset(
                  AssetsManager.forgetPassword,
                  height: 210.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 26.h),
                Text(
                  StringsManager.forgotPasswordSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorsManager.sky,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 26.h),
                CustomTextField(
                  controller: _emailController,
                  validator: Validations.validateEmail,
                  hint: StringsManager.emailHint,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 30.h),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomPrimaryButton(
                        label: StringsManager.sendCode,
                        onPressed: _sendCode,
                        arrow: true,
                      ),
                SizedBox(height: 18.h),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, Routes.loginRoute),
                  child: Text(
                    StringsManager.backToSignIn,
                    style: TextStyle(
                      color: ColorsManager.blue,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
