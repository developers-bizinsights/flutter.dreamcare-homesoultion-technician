class BrandingModel {
  int? httpStatus;
  String? httpCode;
  Data? data;

  BrandingModel({this.httpStatus, this.httpCode, this.data});

  BrandingModel.fromJson(Map<String, dynamic> json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['http_status'] = httpStatus;
    data['http_code'] = httpCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? fullLogo;
  String? appName;
  String? tagline;

  Data({this.fullLogo, this.appName, this.tagline});

  Data.fromJson(Map<String, dynamic> json) {
    fullLogo = json['full_logo'];
    appName = json['app_name'];
    tagline = json['tagline'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['full_logo'] = fullLogo;
    data['app_name'] = appName;
    data['tagline'] = tagline;
    return data;
  }
}
