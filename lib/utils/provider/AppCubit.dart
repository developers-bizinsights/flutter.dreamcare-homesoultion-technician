import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'AppState.dart';
class AppCubit extends Cubit<AppState> {
  AppCubit() : super(const AppState());

  void updateNotificationCount(int count) {
    emit(state.copyWith(notificationCount: count));
  }

  void toggleTheme() {
    emit(state.copyWith(isDarkMode: !state.isDarkMode));
  }

  void updateSubscription(bool status) {
    emit(state.copyWith(isSubscribed: status));
  }

  void changeLanguage(String languageCode) {
    emit(state.copyWith(locale: Locale(languageCode)));
  }
}