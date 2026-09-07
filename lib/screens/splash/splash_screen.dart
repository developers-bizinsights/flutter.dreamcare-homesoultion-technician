import 'package:biz_homecare_technician/screens/bookingScreen/booking_screen.dart';
import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:biz_homecare_technician/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/AppTextStyles.dart';
import '../authentication/login_screen.dart';
import 'bloc/splash_bloc.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashBloc()..add(LoadSplash()),
      child: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          if (state is SplashCompleted) {
            if (state.isLoggedIn) {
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
                children: [
                  const Spacer(),
                  BlocBuilder<SplashBloc, SplashState>(
                    builder: (context, state) {
                      String? imageToShow;
                      bool isLoading = true;

                      if (state is SplashLoading) {
                        isLoading = false;
                        imageToShow = state.splashLogo;
                      } else if (state is SplashCompleted) {
                        imageToShow = state.splashLogo;
                        isLoading = false;
                      }

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (imageToShow != null && imageToShow.isNotEmpty)
                            CommonImageLoader(
                              imageSource: imageToShow,
                              width: 260,
                              height: 180,
                              fit: BoxFit.contain,
                              placeholder: const SizedBox.shrink(),
                              onLoadCompleted: () {
                                context
                                    .read<SplashBloc>()
                                    .add(BrandingImageLoaded());
                              },
                            ),
                          if (isLoading) ...[
                            const SizedBox(height: 32),
                            const SizedBox(
                              width: 36,
                              height: 36,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.5,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(primaryColor),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const Spacer(),
                  Text('Version 1.0.0', style: AppTextStyles.caption),

                  const SizedBox(height: 20),

                  Text(
                    '© ${DateTime.now().year} Home Services Inc.',
                    style: AppTextStyles.caption,
                  ),

                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

