import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../logic/cubits/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _showPassword = false;
  bool _isArabic = true;

  String tr(String ar, String en) => _isArabic ? ar : en;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _login() {
    FocusScope.of(context).unfocus();

    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage(
        tr(
          'من فضلك أدخل البريد الإلكتروني وكلمة المرور',
          'Please enter your email and password',
        ),
      );
      return;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _showMessage(
        tr(
          'من فضلك أدخل بريدًا إلكترونيًا صحيحًا',
          'Please enter a valid email address',
        ),
      );
      return;
    }

    // الدخول الحقيقي عبر Firebase، والـrouter هو اللي بينقل بعد النجاح.
    context.read<AuthCubit>().signIn(email: email, password: password);
  }

  void _changeLanguage(bool arabic) {
    setState(() => _isArabic = arabic);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) => current is AuthError,
      listener: (context, state) {
        if (state is AuthError) _showMessage(state.message);
      },
      builder: (context, state) {
        final loading = state is AuthLoading;

        return Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFD6E4D0), AppColors.mint],
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TextButton(
                              onPressed: () => _changeLanguage(true),
                              child: Text(
                                'العربية',
                                style: TextStyle(
                                  color: _isArabic ? AppColors.primary : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Text('|'),
                            TextButton(
                              onPressed: () => _changeLanguage(false),
                              child: Text(
                                'English',
                                style: TextStyle(
                                  color: !_isArabic ? AppColors.primary : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Icon(Icons.language, color: AppColors.primary),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1F000000),
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'سكني',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tr('سكني', 'Sakany'),
                          style: textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'بيتك وجيرانك.. أقرب إليك',
                            'Your home and neighbors in one place',
                          ),
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('أهلاً بعودتك', 'Welcome Back'),
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr(
                              'سجّل دخولك للوصول إلى طلباتك وشققك المحفوظة',
                              'Sign in to access your requests and favorite apartments',
                            ),
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: tr('البريد الإلكتروني', 'Email Address'),
                            hint: 'name@example.com',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: tr('كلمة المرور', 'Password'),
                            hint: '••••••••',
                            controller: _password,
                            obscure: !_showPassword,
                            textDirection: TextDirection.ltr,
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() => _showPassword = !_showPassword);
                              },
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              label: Text(
                                _showPassword
                                    ? tr('إخفاء كلمة المرور', 'Hide Password')
                                    : tr('إظهار كلمة المرور', 'Show Password'),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: () => context.push('/forgot-password'),
                              child: Text(
                                tr('نسيت كلمة المرور؟', 'Forgot Password?'),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          PrimaryButton(
                            label: tr('تسجيل الدخول', 'Login'),
                            icon: _isArabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            loading: loading,
                            onPressed: _login,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  tr('أو تابع باستخدام', 'Or continue with'),
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _SocialButton(
                                  label: 'Google',
                                  icon: Icons.g_mobiledata,
                                  onPressed: () => _showMessage(
                                    tr(
                                      'سيتم تفعيل Google Login لاحقًا',
                                      'Google Login will be available soon',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SocialButton(
                                  label: 'Apple',
                                  icon: Icons.apple,
                                  onPressed: () => _showMessage(
                                    tr(
                                      'سيتم تفعيل Apple Login لاحقًا',
                                      'Apple Login will be available soon',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tr('ليس لديك حساب؟', "Don't have an account?"),
                        style: textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.push('/signup'),
                        child: Text(
                          tr('إنشاء حساب', 'Sign Up'),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.textDark, size: 24),
      label: Text(
        label,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.border),
        backgroundColor: AppColors.mint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}
