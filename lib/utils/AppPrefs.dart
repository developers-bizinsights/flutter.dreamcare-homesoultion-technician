import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  static final AppPrefs _instance = AppPrefs._internal();
  factory AppPrefs() => _instance;
  AppPrefs._internal();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String keyIsLoggedIn = "is_logged_in";

  bool get isLoggedIn => _prefs?.getBool(keyIsLoggedIn) ?? false;

  Future<void> setLoggedIn(bool value) async {
    await _prefs?.setBool(keyIsLoggedIn, value);
  }

  Future<void> clear() async {
    await _prefs?.clear();
  }
}
