import 'package:flutter/material.dart';

class AppState {
  final int notificationCount;
  final bool isDarkMode;
  final bool isSubscribed;
  final Locale  locale;

  const AppState({
    this.notificationCount = 0,
    this.isDarkMode = false,
    this.isSubscribed = false,
    this.locale = const Locale('en'),
  });

  AppState copyWith({
    int? notificationCount,
    bool? isDarkMode,
    bool? isSubscribed,
    Locale? locale,
  }) {
    return AppState(
      notificationCount: notificationCount ?? this.notificationCount,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      locale: locale ?? this.locale,
    );
  }
}