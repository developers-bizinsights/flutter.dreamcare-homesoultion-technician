class ServiceBookedModel {
  ServiceBookedModel({
    this.httpStatus,
    this.httpCode,
    this.message,
    this.data,});

  ServiceBookedModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  num? httpStatus;
  String? httpCode;
  String? message;
  Data? data;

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

class Data {
  Data({
    this.bookingId,});

  Data.fromJson(dynamic json) {
    bookingId = json['booking_id'];
  }
  String? bookingId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['booking_id'] = bookingId;
    return map;
  }
}