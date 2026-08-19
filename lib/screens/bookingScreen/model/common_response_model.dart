class CommonResponseModel {
  CommonResponseModel({
    this.httpStatus,
    this.httpCode,
    this.message,
    this.data,
  });

  CommonResponseModel.fromJson(dynamic json) {
    httpStatus = json['http_status'] ?? 0;
    httpCode = json['http_code'] ?? "";
    message = json['message'] ?? "";
    data = json['data'] ?? "";
  }

  int? httpStatus;
  String? httpCode;
  String? message;
  String? data;
}


