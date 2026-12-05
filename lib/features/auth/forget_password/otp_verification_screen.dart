import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:pinput/pinput.dart';

import '../../../core/resources/assets_manager.dart';
import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/widgets/custom_primary_button.dart';
import 'forget_password_service.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, this.email = ''});

  final String email;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLoading = false;

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _pinController.text.trim();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 6-digit code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_isLoading) return;

    setState(() => _isLoading = true);
    final result = await ForgetPasswordService.verifyCode(
      email: widget.email,
      code: code,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      Navigator.pushNamed(
        context,
        Routes.resetPasswordRoute,
        arguments: {
          'email': widget.email,
          'code': code,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Invalid verification code'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _resendCode() async {
    if (_isLoading || widget.email.isEmpty) return;

    setState(() => _isLoading = true);
    final result = await ForgetPasswordService.forgotPassword(
      emailOrPhone: widget.email,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.message ??
              (result.isSuccess
                  ? 'Verification code resent'
                  : 'Failed to resend code'),
        ),
        backgroundColor: result.isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 54.w,
      height: 58.h,
      textStyle: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: ColorsManager.navy,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: ColorsManager.sky, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.figmaShadow,
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: ColorsManager.blue, width: 2),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: ColorsManager.paleBlue,
      ),
    );

    return Scaffold(
      backgroundColor: ColorsManager.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: ColorsManager.blue,
                    size: 22.r,
                  ),
                  label: Text(
                    StringsManager.back,
                    style: TextStyle(
                      color: ColorsManager.blue,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 26.w),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Image.asset(
                      AssetsManager.verifyCode,
                      height: 200.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 22.h),
                    Text(
                      StringsManager.otpSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ColorsManager.navy,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Pinput(
                      length: 6,
                      controller: _pinController,
                      focusNode: _focusNode,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      onCompleted: (pin) => _verify(),
                    ),
                    SizedBox(height: 22.h),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorsManager.figmaSkySurface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              padding: EdgeInsets.fromLTRB(28.w, 26.h, 28.w, 22.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : CustomPrimaryButton(
                          label: StringsManager.verifyCode,
                          onPressed: _verify,
                          arrow: true,
                        ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: _isLoading ? null : _resendCode,
                    child: Text(
                      StringsManager.resendCode,
                      style: TextStyle(
                        color: ColorsManager.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                      ),
                    ),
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
