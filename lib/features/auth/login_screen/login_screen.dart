import 'package:flutter/material.dart';

import '../../../core/resources/colors_manager.dart';
import '../../../core/resources/routes_manager.dart';
import '../../../core/resources/strings_manager.dart';
import '../../../core/validations/validations.dart';
import '../../../core/widgets/auth_or_divider.dart';
import '../../../core/widgets/custom_primary_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../kids_profile/kids_profile_service.dart';
import '../widgets/auth_header_widget.dart';
import 'login_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _remember = true;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    if (_formKey.currentState?.validate() == true) {
      setState(() {
        _isLoading = true;
      });

      final result = await LoginService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      if (result.statusCode == 200) {
        final parentId = result.parentId;
        final children = parentId != null
            ? await KidsProfileService.getChildrenByParent(parentId)
            : const [];
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'تم تسجيل الدخول بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        if (children.isEmpty) {
          Navigator.pushReplacementNamed(context, Routes.kidsProfileRoute);
        } else {
          Navigator.pushReplacementNamed(
            context,
            Routes.selectChildRoute,
            arguments: children,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),
                const AuthHeaderWidget(
                  title: StringsManager.welcomeBack,
                  subtitle: StringsManager.loginSubtitle,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _emailController,
                  validator: Validations.validateEmail,
                  hint: StringsManager.emailHint,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _passwordController,
                  validator: Validations.validatePassword,
                  hint: StringsManager.passwordHint,
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                  suffix: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: 25,
                      height: 30,
                      child: Checkbox(
                        value: _remember,
                        activeColor: ColorsManager.blue,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) =>
                            setState(() => _remember = value ?? false),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(StringsManager.rememberMe, style: TextStyle(fontSize: 12)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, Routes.forgotPasswordRoute),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        StringsManager.forgotPassword,
                        style: TextStyle(color: ColorsManager.blue, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: ColorsManager.blue),
                      )
                    : CustomPrimaryButton(label: StringsManager.signIn, onPressed: signIn),
                const SizedBox(height: 10),
                const AuthOrDivider(),
                const SizedBox(height: 10),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      StringsManager.dontHaveAccount,
                      style: TextStyle(color: ColorsManager.muted, fontSize: 12),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, Routes.registerRoute),
                      child: const Text(
                        StringsManager.signUp,
                        style: TextStyle(
                          color: ColorsManager.blue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
