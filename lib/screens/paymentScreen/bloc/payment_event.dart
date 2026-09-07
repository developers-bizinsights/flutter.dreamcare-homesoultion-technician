import 'package:biz_homecare_technician/screens/paymentScreen/model/amount_item.dart';
import 'package:equatable/equatable.dart';

import '../model/create_invoice_model.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class AddItemEvent extends PaymentEvent {}

class RemoveItemEvent extends PaymentEvent {
  final int index;

  const RemoveItemEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class UpdateItemEvent extends PaymentEvent {
  final int index;
  final String? title;
  final String? price;
  final String? gst;

  const UpdateItemEvent({
    required this.index,
    this.title,
    this.price,
    this.gst,
  });

  @override
  List<Object?> get props => [index, title, price];
}

class UpdateGstEvent extends PaymentEvent {
  final String gst;

  const UpdateGstEvent(this.gst);

  @override
  List<Object?> get props => [gst];
}

class SelectPaymentMethodEvent extends PaymentEvent {
  final String method;

  const SelectPaymentMethodEvent(this.method);

  @override
  List<Object?> get props => [method];
}

class CreateQrEvent extends PaymentEvent {
  final InvoiceData invoiceData;

  const CreateQrEvent({required this.invoiceData});

  @override
  List<Object?> get props => [invoiceData];
}

class CheckQrPaymentEvent extends PaymentEvent {
  final InvoiceData invoiceData;
  final String qrId;

  const CheckQrPaymentEvent({required this.invoiceData, required this.qrId});

  @override
  List<Object?> get props => [invoiceData,qrId];
}

class StartOnlinePaymentEvent extends PaymentEvent {
  final double amount;

  const StartOnlinePaymentEvent(this.amount);
}

class CancelQrPollingEvent extends PaymentEvent {
  const CancelQrPollingEvent();
}

class CreateInvoice extends PaymentEvent {
  final String bookingId;
  final String paymentType;
  final List<Map<String, dynamic>> items;

  const CreateInvoice({
    required this.bookingId,
    required this.paymentType,
    required this.items,
  });
}

class VerifyPayment extends PaymentEvent {
  final String orderId;
  final String paymentId;
  final String signature;
  final String billId;

  const VerifyPayment({
    required this.orderId,
    required this.paymentId,
    required this.signature,
    required this.billId,
  });
}
