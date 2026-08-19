class BookingSlotsModel {
  BookingSlotsModel({
      this.httpStatus, 
      this.httpCode, 
      this.message, 
      this.data,});

  BookingSlotsModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(BookingSlotData.fromJson(v));
      });
    }
  }
  num? httpStatus;
  String? httpCode;
  String? message;
  List<BookingSlotData>? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['http_status'] = httpStatus;
    map['http_code'] = httpCode;
    map['message'] = message;
    if (data != null) {
      map['data'] = data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class BookingSlotData {
  BookingSlotData({
      this.slotId, 
      this.slotTime,
      this.slotDate,
      this.isBooked,
      this.isDisabled,});

  BookingSlotData.fromJson(dynamic json) {
    slotId = json['slot_id'];
    slotDate = json['slotDate']??"";
    slotTime = json['slot_time'];
    isBooked = json['is_booked'];
    isDisabled = json['is_disabled'];
  }
  String? slotId;
  String? slotTime;
  String? slotDate;
  bool? isBooked;
  bool? isDisabled;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['slot_id'] = slotId;
    map['slot_time'] = slotTime;
    map['is_booked'] = isBooked;
    map['is_disabled'] = isDisabled;
    map['slotDate'] = slotDate;
    return map;
  }

}