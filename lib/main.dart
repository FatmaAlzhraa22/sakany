import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'data/app_repositories.dart';
import 'data/favorites.dart';
import 'data/repositories/apartment_repository.dart';
import 'data/repositories/message_repository.dart';
import 'firebase_options.dart';
import 'logic/cubits/apartment_cubit.dart';
import 'logic/cubits/message_cubit.dart';
import 'logic/cubits/request_cubit.dart';
import 'logic/cubits/review_cubit.dart';
import 'logic/cubits/user_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // مشروع Firebase بتاع الفريق (sakany-6c07e) — الإعدادات من firebase_options.dart.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // نقطة واحدة لكل الـrepositories: Firestore لو فيه مستخدم مسجّل،
  // وإلا بيانات محلية عشان التطبيق يفضل شغال.
  await AppRepositories.init();
  await Favorites.load();

  runApp(const SakaniApp());
}

class SakaniApp extends StatelessWidget {
  const SakaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repositories = AppRepositories.instance;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApartmentRepository>(
          create: (_) => repositories.apartments,
        ),
        RepositoryProvider<MessageRepository>(
          create: (_) => MessageRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => UserCubit(repositories.users)),
          BlocProvider(
            create: (context) =>
                ApartmentCubit(context.read<ApartmentRepository>()),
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
          routerConfig: router,
        ),
      ),
    );
  }
}
