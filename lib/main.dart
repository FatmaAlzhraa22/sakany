import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'data/app_repositories.dart';
import 'data/repositories/apartment_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/message_repository.dart';
import 'firebase_options.dart';
import 'logic/cubits/apartment_cubit.dart';
import 'logic/cubits/auth_cubit.dart';
import 'logic/cubits/message_cubit.dart';
import 'logic/cubits/request_cubit.dart';
import 'logic/cubits/review_cubit.dart';
import 'logic/cubits/user_cubit.dart';

/// نسخة واحدة من المصادقة، بتتشارك بين الـrouter والـAuthCubit.
final AuthRepository _authRepository = FirebaseAuthRepository();

final AuthCubit _authCubit = AuthCubit(_authRepository);

/// الـrouter بيتبني مرة واحدة، مش مع كل build.
final GoRouter _router = createRouter(
  authRepository: _authRepository,
  authCubit: _authCubit,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // مشروع Firebase بتاع الفريق (sakany-6c07e) — الإعدادات من firebase_options.dart.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // نقطة واحدة لكل الـrepositories: Firestore لو فيه مستخدم مسجّل،
  // وإلا بيانات محلية عشان التطبيق يفضل شغال.
  await AppRepositories.init();

  runApp(const SakaniApp());
}

class SakaniApp extends StatefulWidget {
  const SakaniApp({super.key});

  @override
  State<SakaniApp> createState() => _SakaniAppState();
}

class _SakaniAppState extends State<SakaniApp> {
  StreamSubscription<AuthState>? _session;

  @override
  void initState() {
    super.initState();
    // أول ما حد يسجّل دخول أو يخرج، بنعيد بناء الـrepositories على أساس
    // المستخدم الحالي. من غير كده التطبيق بيفضل على البيانات المحلية
    // اللي اتبنت وقت التشغيل وهو مش مسجّل، والفنيين والحجوزات مايظهروش.
    _session = _authCubit.stream
        .where((state) => state is AuthSignedIn || state is AuthSignedOut)
        .listen((_) => _reloadRepositories());
  }

  @override
  void dispose() {
    _session?.cancel();
    super.dispose();
  }

  Future<void> _reloadRepositories() async {
    await AppRepositories.refresh();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repositories = AppRepositories.instance;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApartmentRepository>(
          create: (_) => ApartmentRepository(),
        ),
        RepositoryProvider<MessageRepository>(
          create: (_) => MessageRepository(),
        ),
      ],
      child: MultiBlocProvider(
        // المفتاح بيتغير مع مصدر البيانات، فالـcubits بتتبني من جديد
        // ببيانات المستخدم الحالي بدل ما تفضل ماسكة القديمة.
        key: ValueKey(repositories.mode),
        providers: [
          // المصادقة الأول، لأن شاشة البداية والـrouter بيقروا منها.
          BlocProvider.value(value: _authCubit),
          BlocProvider(create: (_) => UserCubit(repositories.users)),
          BlocProvider(
            create: (context) => ApartmentCubit(context.read<ApartmentRepository>()),
          ),
          BlocProvider(create: (_) => RequestCubit(repositories.bookings)),
          BlocProvider(
            create: (context) => MessageCubit(context.read<MessageRepository>()),
          ),
          BlocProvider(create: (_) => ReviewCubit(repositories.technicians)),
        ],
        child: MaterialApp.router(
          title: 'سكني',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          locale: const Locale('ar'),
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _router,
        ),
      ),
    );
  }
}
