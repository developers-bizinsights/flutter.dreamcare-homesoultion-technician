import 'package:flutter/material.dart';

import '../../screens/authentication/login_screen.dart';
import '../../utils/common_widgets.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static NavigatorState? get _navigator => navigatorKey.currentState;

  /// Push new screen
  static Future<dynamic>? push(Widget page) {
    return _navigator?.push(MaterialPageRoute(builder: (_) => page));
  }

  /// Replace current screen
  static Future<dynamic>? pushReplacement(Widget page) {
    return _navigator?.pushReplacement(MaterialPageRoute(builder: (_) => page));
  }

  /// Logout and clear entire stack
  static void logoutUser() {
    pop();
    _navigator?.push(MaterialPageRoute(builder: (_) => LoginScreen.builder()));
    showOverlayMessage("Your session has expired. Please login again.");
  }

  /// Pop screen
  static void pop() {
    if (_navigator?.canPop() ?? false) {
      _navigator?.pop();
    }
  }
}
