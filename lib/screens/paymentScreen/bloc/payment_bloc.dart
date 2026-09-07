import 'package:biz_homecare_technician/core/network/api_client.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/model/common_response_model.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/bloc/payment_state.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/model/create_invoice_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_result.dart';
import '../../../utils/common_widgets.dart';
import '../model/amount_item.dart';
import 'payment_event.dart';
import 'dart:async';
import '../repository/payment_repository.dart';

Timer? _qrPollingTimer;

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentRepository razorpayRepository = PaymentRepository();
  final apiClient = ApiClient();
  Timer? paymentTimer;

  PaymentBloc()
    : super(
        PaymentState(
          items: [
            AmountItem(title: "Materials", value: ""),
            AmountItem(title: "Labour", value: "")
          ],
        ),
      ) {
    on<AddItemEvent>(_addItem);
    on<RemoveItemEvent>(_removeItem);
    on<UpdateItemEvent>(_updateItem);
    on<SelectPaymentMethodEvent>(_selectPayment);
    on<UpdateGstEvent>(_updateGst);
    on<CreateQrEvent>(_createQr);
    on<CheckQrPaymentEvent>(_checkPayment);
    on<CancelQrPollingEvent>(_cancelPolling);
    on<CreateInvoice>(_createInvoice);
    on<VerifyPayment>(_verifyPayment);

    on<StartOnlinePaymentEvent>((event, emit) {
      emit(state.copyWith(openCheckout: true, checkoutAmount: event.amount));
    });
  }

  void _addItem(AddItemEvent event, Emitter emit) {
    final updated = List<AmountItem>.from(state.items)..add(AmountItem());

    emit(state.copyWith(items: updated));
  }

  void _removeItem(RemoveItemEvent event, Emitter emit) {
    final updated = List<AmountItem>.from(state.items)..removeAt(event.index);

    emit(state.copyWith(items: updated));
  }

  void _updateItem(UpdateItemEvent event, Emitter emit) {
    final updated = List<AmountItem>.from(state.items);

    updated[event.index] = updated[event.index].copyWith(
      title: event.title,
      value: event.price,
    );
    add(UpdateGstEvent(event.gst ?? "18"));
    emit(state.copyWith(items: updated));
  }

  void _selectPayment(SelectPaymentMethodEvent event, Emitter emit) {
    emit(state.copyWith(paymentMethod: event.method));
  }

  void _updateGst(UpdateGstEvent event, Emitter emit) {
    emit(state.copyWith(gst: event.gst));
  }

  void _createQr(CreateQrEvent event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(loading: true));

    final qr = await razorpayRepository.createQr(event.invoiceData);

    emit(state.copyWith(qrData: qr, loading: false));

    if (qr != null) {
      _qrPollingTimer?.cancel();

      _qrPollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        add(
          CheckQrPaymentEvent(qrId: qr["id"], invoiceData: event.invoiceData),
        );
      });
    }
  }

  void _cancelPolling(CancelQrPollingEvent event, Emitter<PaymentState> emit) {
    emit(state.copyWith(qrData: null));

    _qrPollingTimer?.cancel();
    _qrPollingTimer = null;
  }

  Future<void> _checkPayment(CheckQrPaymentEvent event, Emitter emit) async {
    final response = await razorpayRepository.checkPaymentStatus(
      event.invoiceData,
      event.qrId,
    );
    if (response != null) {
      paymentTimer?.cancel();
      add(
        VerifyPayment(
          orderId: "orderId",
          paymentId: "paymentId",
          signature: "signature",
          billId: event.invoiceData.billId ?? "",
        ),
      );
      // emit(state.copyWith(paymentSuccess: true, qrData: null));
    }
  }

  void _verifyPayment(VerifyPayment event, Emitter emit) async {
    emit(state.copyWith(loading: true));

    final ApiResult<CommonResponseModel> result = await apiClient.request(
      path: "bill/v1/api_invoice_verifypayment",
      method: "POST",
      data: {
        "razorpay_order_id": event.orderId,
        "razorpay_payment_id": event.paymentId,
        "razorpay_signature": event.signature,
        "bill_id": event.billId,
      },
      fromJson: (json) => CommonResponseModel.fromJson(json),
    );

    if (result is ApiSuccess<CommonResponseModel>) {
      if (result.data.httpCode == "OK") {}
    } else if (result is ApiFailure<CommonResponseModel>) {
      if (result.exception.statusCode != 404) {
        showOverlayMessage(result.exception.message);
      }
      emit(state.copyWith(loading: false));
    }
  }

  void _createInvoice(CreateInvoice event, Emitter emit) async {
    emit(state.copyWith(loading: true));

    final ApiResult<CreateInvoiceModel> result = await apiClient.request(
      path: "bill/v1/api_createinvoice",
      method: "POST",
      data: {
        "booking_id": event.bookingId,
        "payment_type": event.paymentType,
        "items": event.items,
      },
      fromJson: (json) => CreateInvoiceModel.fromJson(json),
    );

    if (result is ApiSuccess<CreateInvoiceModel>) {
      if (result.data.httpCode == "CREATED") {
        if (event.paymentType == "online") {
          add(CreateQrEvent(invoiceData: result.data.data ?? InvoiceData()));
        } else {
          emit(
            state.copyWith(
              loading: false,
              paymentSuccess: true,
              invoiceData: result.data.data,
            ),
          );
        }
      }
    } else if (result is ApiFailure<CreateInvoiceModel>) {
      if (result.exception.statusCode != 404) {
        showOverlayMessage(result.exception.message);
      }
      emit(state.copyWith(loading: false));
    }
  }

  @override
  Future<void> close() {
    paymentTimer?.cancel();
    _qrPollingTimer?.cancel();
    return super.close();
  }
}
