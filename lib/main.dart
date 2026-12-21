
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

// Repositories
import 'data/repositories/user_repository.dart';
import 'data/repositories/apartment_repository.dart';
import 'data/repositories/request_repository.dart';
import 'data/repositories/message_repository.dart';
import 'data/repositories/review_repository.dart';

// Cubits
import 'logic/cubits/user_cubit.dart';
import 'logic/cubits/apartment_cubit.dart';
import 'logic/cubits/request_cubit.dart';
import 'logic/cubits/message_cubit.dart';
import 'logic/cubits/review_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Firebase Connected Successfully!');

  runApp(const SakaniApp());
}

class SakaniApp extends StatelessWidget {
  const SakaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (_) => UserRepository(),
        ),
        RepositoryProvider(
          create: (_) => ApartmentRepository(),
        ),
        RepositoryProvider(
          create: (_) => RequestRepository(),
        ),
        RepositoryProvider(
          create: (_) => MessageRepository(),
        ),
        RepositoryProvider(
          create: (_) => ReviewRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                UserCubit(context.read<UserRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                ApartmentCubit(context.read<ApartmentRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                RequestCubit(context.read<RequestRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                MessageCubit(context.read<MessageRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                ReviewCubit(context.read<ReviewRepository>()),
          ),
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
