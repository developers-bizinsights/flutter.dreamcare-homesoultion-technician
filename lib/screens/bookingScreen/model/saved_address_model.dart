class SavedAddressModel {
  SavedAddressModel({
      this.httpStatus, 
      this.httpCode, 
      this.message, 
      this.data,});

  SavedAddressModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(SavedAddressData.fromJson(v));
      });
    }
  }
  num? httpStatus;
  String? httpCode;
  String? message;
  List<SavedAddressData>? data;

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

class SavedAddressData {
  SavedAddressData({
      this.clientAddressId, 
      this.clientId, 
      this.country, 
      this.state, 
      this.addressType,
      this.city,
      this.postalCode,
      this.addressLine1, 
      this.addressLine2, 
      this.isDefault, 
      this.createdAt, 
      this.updatedAt,});

  SavedAddressData.fromJson(dynamic json) {
    clientAddressId = json['client_address_id'];
    clientId = json['client_id'];
    country = json['country'];
    state = json['state'];
    city = json['city'];
    addressType = json['address_type'];
    postalCode = json['postal_code'];
    addressLine1 = json['address_line1'];
    addressLine2 = json['address_line2'];
    isDefault = json['is_default'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  String? clientAddressId;
  String? clientId;
  String? country;
  String? state;
  String? city;
  String? postalCode;
  String? addressType;
  String? addressLine1;
  String? addressLine2;
  bool? isDefault;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['client_address_id'] = clientAddressId;
    map['client_id'] = clientId;
    map['address_type'] = addressType;
    map['country'] = country;
    map['state'] = state;
    map['city'] = city;
    map['postal_code'] = postalCode;
    map['address_line1'] = addressLine1;
    map['address_line2'] = addressLine2;
    map['is_default'] = isDefault;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}