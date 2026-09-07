
import 'package:biz_homecare_technician/screens/accountScreen/bloc/account_bloc.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/bloc/booking_bloc.dart';
import 'package:biz_homecare_technician/screens/splash/splash_screen.dart';
import 'package:biz_homecare_technician/utils/AppPrefs.dart';
import 'package:biz_homecare_technician/utils/provider/AppCubit.dart';
import 'package:biz_homecare_technician/utils/provider/AppState.dart';
import 'package:biz_homecare_technician/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/navigation_service/navigation_service.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionManager.init();
  await AppPrefs.init();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  SessionManager sessionManager = SessionManager();

  @override
  void initState() {

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AccountBloc()),
        BlocProvider(create: (context) => BookingBloc()),
        BlocProvider(create: (context) => AppCubit()),
      ],

      child: BlocBuilder<AppCubit, AppState>(
        builder: (context, state) {

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Biz Homecare',
            navigatorKey: NavigationService.navigatorKey,
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales ,

            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
            ),

            home: SplashScreen(),
          );
        },
      ),
    );
  }
}
