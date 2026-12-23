import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../logic/cubits/auth_cubit.dart';

/// شاشة البداية: بتستنى Firebase يقول فيه مستخدم مسجّل ولا لأ،
/// وبعدها تروح على الرئيسية أو على تسجيل الدخول.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// عشان ما نتنقلش أكتر من مرة لو الحالة اتغيرت بسرعة.
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // لو الحالة اتحسمت قبل ما الشاشة تتبني (زي الخروج من الحساب)،
    // بنتنقل على طول من غير ما نستنى حدث جديد.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _go(context.read<AuthCubit>().state);
    });
  }

  void _go(AuthState state) {
    if (_navigated || !mounted) return;

    if (state is AuthSignedIn) {
      _navigated = true;
      context.go('/');
    } else if (state is AuthSignedOut) {
      _navigated = true;
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is AuthSignedIn || current is AuthSignedOut,
      listener: (context, state) => _go(state),
      child: Scaffold(
        body: SizedBox.expand(
          child: Image.asset(
            'assets/images/sakany_background.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
