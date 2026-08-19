class ClientSubscriptionModel {
  ClientSubscriptionModel({
    this.httpStatus,
    this.httpCode,
    this.message,
    this.data,});

  ClientSubscriptionModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    data = json['data'] != null ? SubscribedData.fromJson(json['data']) : null;
  }
  num? httpStatus;
  String? httpCode;
  String? message;
  SubscribedData? data;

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

class SubscribedData {
  SubscribedData({
    this.clientaddresses,});

  SubscribedData.fromJson(dynamic json) {
    if (json['Clientaddresses'] != null) {
      clientaddresses = [];
      json['Clientaddresses'].forEach((v) {
        clientaddresses?.add(ClientAddresses.fromJson(v));
      });
    }
  }
  List<ClientAddresses>? clientaddresses;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (clientaddresses != null) {
      map['Clientaddresses'] = clientaddresses?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class ClientAddresses {
  ClientAddresses({
    this.clientAddressId,
    this.isSubscribed,});

  ClientAddresses.fromJson(dynamic json) {
    clientAddressId = json['client_address_id']??"";
    isSubscribed = json['is_subscribed']??0;
  }
  String? clientAddressId;
  num? isSubscribed;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['client_address_id'] = clientAddressId;
    map['is_subscribed'] = isSubscribed;
    return map;
  }

}