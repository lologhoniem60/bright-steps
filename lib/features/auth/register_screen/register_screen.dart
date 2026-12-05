import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/validations/validations.dart';
import '../../../core/widgets/auth_or_divider.dart';
import '../../../core/widgets/custom_primary_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../widgets/auth_header_widget.dart';
import '../widgets/password_criteria_widget.dart';
import 'register_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _secondNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _passwordFocusNode;

  bool _passwordVisible = false;
  bool _confirmVisible = false;
  bool _isPasswordFocused = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _secondNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _passwordController.addListener(_onPasswordChanged);
    _passwordFocusNode = FocusNode();
    _passwordFocusNode.addListener(_onFocusChanged);
    _confirmPasswordController = TextEditingController();
  }

  void _onPasswordChanged() {
    setState(() {});
  }

  void _onFocusChanged() {
    setState(() {
      _isPasswordFocused = _passwordFocusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _secondNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.removeListener(_onPasswordChanged);
    _passwordController.dispose();
    _passwordFocusNode.removeListener(_onFocusChanged);
    _passwordFocusNode.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> signup() async {
    if (_formKey.currentState?.validate() == true) {
      setState(() {
        _isLoading = true;
      });

      final result = await RegisterService.register(
        firstName: _firstNameController.text,
        lastName: _secondNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phone: _phoneController.text,
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      if (result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'تم إنشاء الحساب بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'Registration failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22.w, 10.h, 22.w, 18.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 8.h),
                const AuthHeaderWidget(
                  title: StringsManager.createYourAccount,
                  subtitle: StringsManager.registerSubtitle,
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  controller: _firstNameController,
                  validator: Validations.validateFirstName,
                  hint: StringsManager.firstNameHint,
                  icon: Icons.person_outline_rounded,
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  controller: _secondNameController,
                  validator: Validations.validateLastName,
                  hint: StringsManager.secondNameHint,
                  icon: Icons.person_outline_rounded,
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  controller: _emailController,
                  validator: Validations.validateEmail,
                  hint: StringsManager.emailHint,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  controller: _phoneController,
                  validator: Validations.validatePhone,
                  hint: StringsManager.phoneNumberHint,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  validator: Validations.validatePassword,
                  hint: StringsManager.passwordHint,
                  icon: Icons.lock_outline_rounded,
                  obscureText: !_passwordVisible,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _passwordVisible = !_passwordVisible),
                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.r,
                    ),
                  ),
                ),
                if (_isPasswordFocused || _passwordController.text.isNotEmpty) ...[
                  SizedBox(height: 10.h),
                  PasswordCriteriaWidget(password: _passwordController.text),
                ],
                SizedBox(height: 14.h),
                CustomTextField(
                  controller: _confirmPasswordController,
                  validator: (value) => Validations.validatePasswordConfirmation(
                    _passwordController.text,
                    value,
                  ),
                  hint: StringsManager.confirmPasswordHint,
                  icon: Icons.lock_outline_rounded,
                  obscureText: !_confirmVisible,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _confirmVisible = !_confirmVisible),
                    icon: Icon(
                      _confirmVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.r,
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: ColorsManager.blue),
                      )
                    : CustomPrimaryButton(
                        label: StringsManager.signUp,
                        onPressed: signup,
                        height: 50,
                        arrow: true,
                      ),
                SizedBox(height: 14.h),
                const AuthOrDivider(),
                SizedBox(height: 14.h),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        StringsManager.alreadyHaveAccount,
                        style: TextStyle(
                          color: ColorsManager.muted,
                          fontSize: 13.sp,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, Routes.loginRoute),
                        child: Text(
                          StringsManager.signIn,
                          style: TextStyle(
                            color: ColorsManager.blue,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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
