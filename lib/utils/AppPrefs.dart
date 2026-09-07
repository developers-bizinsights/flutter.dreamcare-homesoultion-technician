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
  static const String keySplashLogo = "splash_logo_url";

  bool get isLoggedIn => _prefs?.getBool(keyIsLoggedIn) ?? false;
  String? get splashLogoUrl => _prefs?.getString(keySplashLogo);

  Future<void> setLoggedIn(bool value) async {
    await _prefs?.setBool(keyIsLoggedIn, value);
  }

  Future<void> setSplashLogoUrl(String value) async {
    await _prefs?.setString(keySplashLogo, value);
  }

  Future<void> clear() async {
    await _prefs?.clear();
  }
}
