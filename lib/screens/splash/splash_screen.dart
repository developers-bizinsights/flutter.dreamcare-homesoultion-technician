import 'package:dream_care_technician/screens/bookingScreen/booking_screen.dart';
import 'package:dream_care_technician/utils/common_image_loader.dart';
import 'package:dream_care_technician/utils/constants.dart';
import 'package:dream_care_technician/utils/session_manager.dart';
import 'package:dream_care_technician/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/AppTextStyles.dart';
import '../authentication/login_screen.dart';
import 'bloc/splash_bloc.dart';

class SplashScreen extends StatelessWidget {
   SplashScreen({super.key});

  final sessionManager = SessionManager();
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashBloc()..add(LoadSplash()),
      child: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          if (state is SplashCompleted) {
            if (sessionManager.isLogin) {
              navigateTo(context, MyBookingsScreen.builder());
            } else {
              navigateTo(context, LoginScreen.builder());
            }
          }
        },
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Spacer(),
                  CommonImageLoader(imageSource: splashLogo),
                  Spacer(),
                  Text('Version 1.0.0', style: AppTextStyles.caption),
                  SizedBox(height: 20),
                  Text(
                    '© ${DateTime.now().year} Home Services Inc.',
                    style: AppTextStyles.caption,
                  ),
                  SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
