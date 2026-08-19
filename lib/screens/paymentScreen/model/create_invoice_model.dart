class CreateInvoiceModel {
  CreateInvoiceModel({this.httpStatus, this.httpCode, this.message, this.data});

  CreateInvoiceModel.fromJson(dynamic json) {
    httpStatus = json['http_status'];
    httpCode = json['http_code'];
    message = json['message'];
    data = json['data'] != null ? InvoiceData.fromJson(json['data']) : null;
  }

  num? httpStatus;
  String? httpCode;
  String? message;
  InvoiceData? data;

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

class InvoiceData {
  InvoiceData({
    this.billId,
    this.itemsTotal,
    this.gstAmount,
    this.subTotal,
    this.totalAmount,
    this.razorpayOrderId,
    this.paymentType,
    this.razorpayKeySecret,
    this.razorpayKeyId,
  });

  InvoiceData.fromJson(dynamic json) {
    billId = json['bill_id'];
    itemsTotal = json['items_total'];
    subTotal = json['sub_total'];

    gstAmount = json['gst_amount'];
    totalAmount = json['total_amount'];

    razorpayOrderId = json['razorpay_order_id'];
    paymentType = json['payment_type'];
    razorpayKeyId = json['key_id'];
    razorpayKeySecret = json['key_secret'];
  }

  String? billId;
  num? itemsTotal;
  num? gstAmount;
  num? subTotal;
  num? totalAmount;
  String? razorpayOrderId;

  String? razorpayKeyId;
  String? razorpayKeySecret;
  String? paymentType;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['bill_id'] = billId;
    map['items_total'] = itemsTotal;
    map['gst_amount'] = gstAmount;
    map['sub_total'] = subTotal;
    map['total_amount'] = totalAmount;
    map['razorpay_order_id'] = razorpayOrderId;
    map['key_id'] = razorpayKeyId;
    map['key_secret'] = razorpayKeySecret;
    map['payment_type'] = paymentType;

    return map;
  }
}
