class BookingDetailsResponse {
  int? httpStatus;
  String? httpCode;
  String? message;
  BookingDetailData? data;

  BookingDetailsResponse({
    this.httpStatus,
    this.httpCode,
    this.message,
    this.data,
  });

  factory BookingDetailsResponse.fromJson(Map<String, dynamic> json) {
    return BookingDetailsResponse(
      httpStatus: json['http_status'],
      httpCode: json['http_code'],
      message: json['message'],
      data: json['data'] != null ? BookingDetailData.fromJson(json['data']) : null,
    );
  }
}

class BookingDetailData {
  String? bookingId;
  String? clientId;
  String? categoryId;
  String? subcategoryId;
  dynamic timeSlotId;
  String? slotTime;
  String? appointmentDate;
  String? status;
  String? createdAt;
  String? updatedAt;
  String? gstAmount;

  Client? client;
  Category? category;
  Subcategory? subcategory;
  BookingAddress? bookingAddress;
  AssignBooking? assignbooking;

  BookingDetailData({
    this.bookingId,
    this.clientId,
    this.categoryId,
    this.subcategoryId,
    this.timeSlotId,
    this.slotTime,
    this.appointmentDate,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.gstAmount,
    this.client,
    this.category,
    this.subcategory,
    this.bookingAddress,
    this.assignbooking,
  });

  factory BookingDetailData.fromJson(Map<String, dynamic> json) {
    return BookingDetailData(
      bookingId: json['booking_id'],
      clientId: json['client_id'],
      categoryId: json['category_id'],
      subcategoryId: json['subcategory_id'],
      timeSlotId: json['time_slot_id'],
      slotTime: json['slot_time'],
      appointmentDate: json['appointment_date'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      gstAmount: json['gst_amount'],
      client: json['Client'] != null ? Client.fromJson(json['Client']) : null,
      category:
      json['Category'] != null ? Category.fromJson(json['Category']) : null,
      subcategory: json['Subcategory'] != null
          ? Subcategory.fromJson(json['Subcategory'])
          : null,
      bookingAddress: json['Bookingaddress'] != null
          ? BookingAddress.fromJson(json['Bookingaddress'])
          : null,
      assignbooking: json['Assignbooking'] != null
          ? AssignBooking.fromJson(json['Assignbooking'])
          : null,
    );
  }

  /// Extract GST number from "18%" -> 18
  int get gstValue {
    if (gstAmount == null) return 0;
    return int.tryParse(gstAmount!.replaceAll('%', '')) ?? 0;
  }
}

class Client {
  String? clientId;
  String? fullName;
  String? email;
  String? mobile;

  Client({this.clientId, this.fullName, this.email, this.mobile});

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      clientId: json['client_id'],
      fullName: json['full_name'],
      email: json['email'],
      mobile: json['mobile'],
    );
  }
}

class Category {
  String? categoryId;
  String? title;
  String? description;

  Category({this.categoryId, this.title, this.description});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'],
      title: json['title'],
      description: json['description'],
    );
  }
}

class Subcategory {
  String? subcategoryId;
  String? title;
  String? description;

  Subcategory({this.subcategoryId, this.title, this.description});

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      subcategoryId: json['subcategory_id'],
      title: json['title'],
      description: json['description'],
    );
  }
}

class BookingAddress {
  String? bookingAddressId;
  String? bookingId;
  ClientAddress? clientaddress;

  BookingAddress({this.bookingAddressId, this.bookingId, this.clientaddress});

  factory BookingAddress.fromJson(Map<String, dynamic> json) {
    return BookingAddress(
      bookingAddressId: json['booking_address_id'],
      bookingId: json['booking_id'],
      clientaddress: json['Clientaddress'] != null
          ? ClientAddress.fromJson(json['Clientaddress'])
          : null,
    );
  }
}

class ClientAddress {
  String? city;
  String? state;
  String? country;
  String? addressLine1;
  String? addressLine2;

  ClientAddress({
    this.city,
    this.state,
    this.country,
    this.addressLine1,
    this.addressLine2,
  });

  factory ClientAddress.fromJson(Map<String, dynamic> json) {
    return ClientAddress(
      city: json['city'],
      state: json['state'],
      country: json['country'],
      addressLine1: json['address_line1'],
      addressLine2: json['address_line2'],
    );
  }
}

class AssignBooking {
  String? assignBookingId;
  String? bookingId;
  User? user;

  AssignBooking({this.assignBookingId, this.bookingId, this.user});

  factory AssignBooking.fromJson(Map<String, dynamic> json) {
    return AssignBooking(
      assignBookingId: json['assign_booking_id'],
      bookingId: json['booking_id'],
      user: json['User'] != null ? User.fromJson(json['User']) : null,
    );
  }
}

class User {
  String? userId;
  String? fullName;
  String? email;
  String? mobile;

  User({this.userId, this.fullName, this.email, this.mobile});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      fullName: json['full_name'],
      email: json['email'],
      mobile: json['mobile'],
    );
  }
}