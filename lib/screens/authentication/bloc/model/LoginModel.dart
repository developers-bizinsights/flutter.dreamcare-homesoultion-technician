class LoginModel {
  LoginModel({
      this.httpStatus, 
      this.httpCode, 
      this.message, 
      this.data,});

  LoginModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    data = json['data'] != null ? LoginData.fromJson(json['data']) : null;
  }
  num? httpStatus;
  String? httpCode;
  String? message;
  LoginData? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['http_status'] = httpStatus;
    map['http_code'] = httpCode;
    map['message'] = message;
    if (data != null) {
      map['data'] = data?.toJson();
    }
    return map;
  }

}

class LoginData {
  LoginData({
      this.user, 
      this.accessToken, 
      this.refreshToken,});

  LoginData.fromJson(dynamic json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    accessToken = json['access_token'];
    refreshToken = json['refresh_token'];
  }
  User? user;
  String? accessToken;
  String? refreshToken;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (user != null) {
      map['user'] = user?.toJson();
    }
    map['access_token'] = accessToken;
    map['refresh_token'] = refreshToken;
    return map;
  }

}

class User {
  User({
      this.fullName, 
      this.email, 
      this.role,});

  User.fromJson(dynamic json) {
    fullName = json['full_name'];
    email = json['email'];
    role = json['role'];
  }
  String? fullName;
  String? email;
  String? role;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['full_name'] = fullName;
    map['email'] = email;
    map['role'] = role;
    return map;
  }

}