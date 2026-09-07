part of 'splash_bloc.dart';

abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashLoading extends SplashState {
  final String? splashLogo;
  SplashLoading(this.splashLogo);
  String? get logoUrl => splashLogo;
}

class SplashCompleted extends SplashState {
  final String? splashLogo;
  final bool isLoggedIn;
  SplashCompleted(this.splashLogo, this.isLoggedIn);
  String? get logoUrl => splashLogo;
}
