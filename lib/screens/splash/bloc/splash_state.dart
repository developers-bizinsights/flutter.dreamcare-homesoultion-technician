part of 'splash_bloc.dart';

abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashCompleted extends SplashState {
  final bool isLoggedIn;
  SplashCompleted(this.isLoggedIn);
}
