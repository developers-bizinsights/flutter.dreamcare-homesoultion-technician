  import 'package:shared_preferences/shared_preferences.dart';

  class SessionManager {
    static final SessionManager _instance = SessionManager._internal();
    factory SessionManager() => _instance;

    SessionManager._internal();

    late SharedPreferences _generalPref;

    static Future<void> init() async {
      _instance._generalPref = await SharedPreferences.getInstance();
    }

    static const String PREF_GENERAL = "PREF_GENERAL";
    static const String USER_EMAIL = "USER_EMAIL";
    static const String USER_ROLE = "USER_ROLE";
    static const String USER_MOB = "USER_MOB";
    static const String USER_NAME = "USER_NAME";
    static const String IS_LOGIN = "isLogin";
    static const String KEY_TOKEN = "token";
    static const String USER_ID = "USER_ID";

    static const String NOTIFICATION_COUNT = "NOTIFICATION_COUNT";
    static const String ORGANISATION_ID = "ORGANISATION_ID";
    static const String PROFILE_IMAGE = "PROFILE_IMAGE";
    static const String ORGANISATION = "ORGANISATION";
    static const String MAPPED_PROD = "MAPPED_PROD";
    static const String IS_ADMIN = "IS_ADMIN";
    static const String ROLE = "ROLE";
    static const String LANGUAGE_CODE = "LANGUAGE_CODE";

    static const String PHONE_NO = "PHONE_NO";
    static const String COUNTRY_ID = "COUNTRY_ID";
    static const String BRANCH_ID = "BRANCH_ID";
    static const String BRANCH_CODE = "BRANCH_CODE";
    static const String PHONE_CODE = "PHONE_CODE";

    static const String USER_TYPE = "USER_TYPE";
    static const String CURRENT_ROLE = "CURRENT_ROLE";
    static const String CURRENT_ROLE_NAME = "CURRENT_ROLE_NAME";
    static const String STUDENTS_NAME = "STUDENTS_NAME";


    bool get isLogin => _generalPref?.getBool(IS_LOGIN) ?? false;

    set isLogin(bool status) => _generalPref?.setBool(IS_LOGIN, status) ?? false;

    String get token => _generalPref.getString(KEY_TOKEN) ?? "";
    set token(String token) => _generalPref.setString(KEY_TOKEN, token) ?? "";

    String get currentRole => _generalPref.getString(CURRENT_ROLE) ?? "";
    set currentRole(String role) => _generalPref.setString(CURRENT_ROLE, role) ?? "";

    String get currentRoleName => _generalPref?.getString(CURRENT_ROLE_NAME) ?? "";
    set currentRoleName(String role) => _generalPref?.setString(CURRENT_ROLE_NAME, role) ?? "";

    String get studentsName => _generalPref.getString(STUDENTS_NAME) ?? "";
    set studentsName(String name) => _generalPref.setString(STUDENTS_NAME, name) ?? "";

    ///StudentId
    String get userId => _generalPref.getString(USER_ID) ?? '';
    set userId(String status) => _generalPref.setString(USER_ID, status) ?? '';

    String get profileImage => _generalPref.getString(PROFILE_IMAGE) ?? "";

    set profileImage(String status) =>
        _generalPref.setString(PROFILE_IMAGE, status) ?? "";

    int get organisationId => _generalPref.getInt(ORGANISATION_ID) ?? 0;

    set organisationId(int status) =>
        _generalPref.setInt(ORGANISATION_ID, status) ?? 0;

    String get organisation => _generalPref.getString(ORGANISATION) ?? "";

    set organisation(String status) =>
        _generalPref.setString(ORGANISATION, status) ?? "";

    String get userName => _generalPref.getString(USER_NAME) ?? "";

    set userName(String status) =>
        _generalPref.setString(USER_NAME, status) ?? "";

    String get role => _generalPref.getString(ROLE) ?? "";

    set role(String status) => _generalPref.setString(ROLE, status) ?? "";

    bool get isAdmin => _generalPref.getBool(IS_ADMIN) ?? false;

    set isAdmin(bool status) => _generalPref.setBool(IS_ADMIN, status) ?? false;

    String get userEmail => _generalPref.getString(USER_EMAIL) ?? "";

    set userEmail(String status) =>
        _generalPref.setString(USER_EMAIL, status);

    String get userRole => _generalPref.getString(USER_EMAIL) ?? "";

    set userRole(String status) =>
        _generalPref.setString(USER_ROLE, status);

    String get userMob => _generalPref.getString(USER_MOB) ?? "";

    set userMob(String mob) =>
        _generalPref.setString(USER_MOB, mob);

    String get phoneNo => _generalPref.getString(PHONE_NO) ?? "";

    set phoneNo(String status) => _generalPref.setString(PHONE_NO, status);

    int get countryId => _generalPref.getInt(COUNTRY_ID) ?? 0;

    set countryId(int status) => _generalPref.setInt(COUNTRY_ID, status);

    int get branchId => _generalPref.getInt(BRANCH_ID) ?? 0;

    set branchId(int status) => _generalPref.setInt(BRANCH_ID, status);

    String get branchCode => _generalPref.getString(BRANCH_CODE) ?? "";

    set branchCode(String status) =>
        _generalPref.setString(BRANCH_CODE, status);

    String get languageCode => _generalPref.getString(LANGUAGE_CODE) ?? "";
    set languageCode(String status) => _generalPref.setString(LANGUAGE_CODE, status);

    String get phoneCode => _generalPref.getString(PHONE_CODE) ?? "";

    set phoneCode(String status) =>
        _generalPref.setString(PHONE_CODE, status);

    int get notificationCount => _generalPref.getInt(NOTIFICATION_COUNT) ?? 0;

    set notificationCount(int count) =>
        _generalPref.setInt(NOTIFICATION_COUNT, count);

    List<String> get mappedProducts =>
        _generalPref.getStringList(MAPPED_PROD) ?? [];

    set mappedProducts(List<String> count) =>
        _generalPref.setStringList(MAPPED_PROD, count);

    void clear() {
      _generalPref.remove(IS_LOGIN);
      _generalPref.remove(KEY_TOKEN);
      _generalPref.remove(USER_NAME);
      _generalPref.remove(USER_EMAIL);
      _generalPref.remove(USER_ROLE);
      _generalPref.remove(USER_MOB);
      _generalPref.remove(USER_ID);
      _generalPref.remove(PROFILE_IMAGE);
      _generalPref.remove(ROLE);
      _generalPref.remove(CURRENT_ROLE);
      _generalPref.remove(CURRENT_ROLE_NAME);
      _generalPref.remove(ORGANISATION_ID);
      _generalPref.remove(ORGANISATION);
      _generalPref.remove(PHONE_NO);
      _generalPref.remove(PHONE_CODE);
      _generalPref.remove(COUNTRY_ID);
      _generalPref.remove(BRANCH_ID);
      _generalPref.remove(BRANCH_CODE);
      _generalPref.remove(NOTIFICATION_COUNT);
      _generalPref.remove(LANGUAGE_CODE);
      _generalPref.remove(MAPPED_PROD);
    }
  }
