import 'package:bloc/bloc.dart';

import '../../../utils/AppPrefs.dart';

part 'splash_event.dart';
part 'splash_state.dart';
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(SplashInitial()) {
    on<LoadSplash>(_onLoadSplash);
  }

  Future<void> _onLoadSplash(
      LoadSplash event,
      Emitter<SplashState> emit,
      ) async {
    await Future.delayed(const Duration(seconds: 2));

    final isLoggedIn = AppPrefs().isLoggedIn;
    emit(SplashCompleted(isLoggedIn));
  }
}