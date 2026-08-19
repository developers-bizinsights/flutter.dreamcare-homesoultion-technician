import '../booking_screen.dart';

class BookingListModel {
  BookingListModel({
    this.httpStatus,
    this.httpCode,
    this.message,
    this.data,});

  BookingListModel.fromJson(dynamic json) {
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
    this.count,
    this.rows,});

  Data.fromJson(dynamic json) {
    count = json['count'];
    if (json['rows'] != null) {
      rows = [];
      json['rows'].forEach((v) {
        rows?.add(BookingData.fromJson(v));
      });
    }
  }
  num? count;
  List<BookingData>? rows;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['count'] = count;
    if (rows != null) {
      map['rows'] = rows?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}class BookingData {
  String? bookingId;
  String? clientId;
  String? categoryId;
  String? subcategoryId;
  dynamic timeSlotId;
  String? slotTime;
  String? appointmentDate;
  BookingStatus? status;
  String? statusLabel;
  String? createdAt;
  String? updatedAt;
  Assignbooking? assignbooking;
  BookingAddress? bookingAddress;
  Category? category;
  Subcategory? subcategory;

  BookingData({
    this.bookingId,
    this.clientId,
    this.categoryId,
    this.subcategoryId,
    this.timeSlotId,
    this.slotTime,
    this.appointmentDate,
    this.status,
    this.statusLabel,
    this.createdAt,
    this.updatedAt,
    this.assignbooking,
    this.bookingAddress,
    this.category,
    this.subcategory,
  });

  factory BookingData.fromJson(Map<String, dynamic> json) {
    return BookingData(
      bookingId: json['booking_id'],
      clientId: json['client_id'],
      categoryId: json['category_id'],
      subcategoryId: json['subcategory_id'],
      timeSlotId: json['time_slot_id'],
      slotTime: json['slot_time'],
      appointmentDate: json['appointment_date'],
      status: mapStatus(json['status']),
      statusLabel: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      assignbooking: json['Assignbooking'] != null
          ? Assignbooking.fromJson(json['Assignbooking'])
          : null,
      bookingAddress: json['Bookingaddress'] != null
          ? BookingAddress.fromJson(json['Bookingaddress'])
          : null,
      category:
      json['Category'] != null ? Category.fromJson(json['Category']) : null,
      subcategory: json['Subcategory'] != null
          ? Subcategory.fromJson(json['Subcategory'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    map['booking_id'] = bookingId;
    map['client_id'] = clientId;
    map['category_id'] = categoryId;
    map['subcategory_id'] = subcategoryId;
    map['time_slot_id'] = timeSlotId;
    map['slot_time'] = slotTime;
    map['appointment_date'] = appointmentDate;
    map['status'] = status?.name;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;

    if (assignbooking != null) {
      map['Assignbooking'] = assignbooking!.toJson();
    }

    if (bookingAddress != null) {
      map['Bookingaddress'] = bookingAddress!.toJson();
    }

    if (category != null) {
      map['Category'] = category!.toJson();
    }

    if (subcategory != null) {
      map['Subcategory'] = subcategory!.toJson();
    }

    return map;
  }

  BookingData copyWith({
    String? bookingId,
    String? clientId,
    String? categoryId,
    String? subcategoryId,
    dynamic timeSlotId,
    String? slotTime,
    String? appointmentDate,
    BookingStatus? status,
    String? statusLabel,
    String? createdAt,
    String? updatedAt,
    Assignbooking? assignbooking,
    BookingAddress? bookingAddress,
    Category? category,
    Subcategory? subcategory,
  }) {
    return BookingData(
      bookingId: bookingId ?? this.bookingId,
      clientId: clientId ?? this.clientId,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      timeSlotId: timeSlotId ?? this.timeSlotId,
      slotTime: slotTime ?? this.slotTime,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assignbooking: assignbooking ?? this.assignbooking,
      bookingAddress: bookingAddress ?? this.bookingAddress,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
    );
  }
}

class Subcategory {
  Subcategory({
    this.title,});

  Subcategory.fromJson(dynamic json) {
    title = json['title'];
  }
  String? title;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['title'] = title;
    return map;
  }
}

class Category {
  Category({
    this.categoryId,
    this.title,
    this.imagePath
  });

  Category.fromJson(dynamic json) {
    categoryId = json['category_id'];
    title = json['title'];
    imagePath = json['image_path'];
  }
  String? categoryId;
  String? title;
  String? imagePath;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['category_id'] = categoryId;
    map['title'] = title;
    map['image_path'] = imagePath;
    return map;
  }
}

class BookingAddress {
  BookingAddress({
    this.bookingAddressId,
    this.bookingId,
    this.clientAddressId,
    this.alternativeNumber,
    this.note,
    this.clientaddress,});

  BookingAddress.fromJson(dynamic json) {
    bookingAddressId = json['booking_address_id'];
    bookingId = json['booking_id'];
    clientAddressId = json['client_address_id'];
    alternativeNumber = json['alternative_number'];
    note = json['note'];
    clientaddress = json['Clientaddress'] != null ? Clientaddress.fromJson(json['Clientaddress']) : null;
  }
  String? bookingAddressId;
  String? bookingId;
  String? clientAddressId;
  dynamic alternativeNumber;
  dynamic note;
  Clientaddress? clientaddress;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['booking_address_id'] = bookingAddressId;
    map['booking_id'] = bookingId;
    map['client_address_id'] = clientAddressId;
    map['alternative_number'] = alternativeNumber;
    map['note'] = note;
    if (clientaddress != null) {
      map['Clientaddress'] = clientaddress?.toJson();
    }
    return map;
  }

}

class Clientaddress {
  Clientaddress({
    this.country,
    this.state,
    this.city,
    this.postalCode,
    this.addressLine1,
    this.addressLine2,});

  Clientaddress.fromJson(dynamic json) {
    country = json['country'];
    state = json['state'];
    city = json['city'];
    postalCode = json['postal_code'];
    addressLine1 = json['address_line1'];
    addressLine2 = json['address_line2'];
  }
  String? country;
  String? state;
  String? city;
  String? postalCode;
  String? addressLine1;
  String? addressLine2;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['country'] = country;
    map['state'] = state;
    map['city'] = city;
    map['postal_code'] = postalCode;
    map['address_line1'] = addressLine1;
    map['address_line2'] = addressLine2;
    return map;
  }

}

class Assignbooking {
  Assignbooking({
    this.assignBookingId,
    this.bookingId,
    this.assignBy,
    this.assignTo,
    this.createdAt,
    this.updatedAt,});

  Assignbooking.fromJson(dynamic json) {
    assignBookingId = json['assign_booking_id'];
    bookingId = json['booking_id'];
    assignBy = json['assign_by'];
    assignTo = json['assign_to'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  String? assignBookingId;
  String? bookingId;
  String? assignBy;
  String? assignTo;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['assign_booking_id'] = assignBookingId;
    map['booking_id'] = bookingId;
    map['assign_by'] = assignBy;
    map['assign_to'] = assignTo;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}