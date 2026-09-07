
import 'package:biz_homecare_technician/screens/paymentScreen/model/create_invoice_model.dart';
import 'package:equatable/equatable.dart';
import '../model/amount_item.dart';

class PaymentState extends Equatable {
  final List<AmountItem> items;
  final String paymentMethod;
  final String gst;
  final bool loading;
  final Map<String, dynamic>? qrData;
  final bool paymentSuccess;
  final InvoiceData? invoiceData;
  final bool openCheckout;
  final double checkoutAmount;

  const PaymentState({
    this.items = const [],
    this.paymentMethod = "cash",
    this.gst = "",
    this.loading = false,
    this.qrData,
    this.paymentSuccess = false,
    this.openCheckout = false,
    this.checkoutAmount = 0,
    this.invoiceData,
  });

  double get total {
    double sum = 0;

    for (var item in items) {
      sum += double.tryParse(item.value) ?? 0;
    }

    double gstValue = double.tryParse(gst) ?? 0;

    sum += (sum * gstValue) / 100;

    return sum;
  }

  PaymentState copyWith({
    List<AmountItem>? items,
    String? paymentMethod,
    String? gst,
    bool? loading,
    Map<String, dynamic>? qrData,
    bool? paymentSuccess,
    bool? openCheckout,
    double? checkoutAmount,
    InvoiceData? invoiceData,
  }) {
    return PaymentState(
      items: items ?? this.items,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      gst: gst ?? this.gst,
      loading: loading ?? this.loading,
      qrData: qrData,
      paymentSuccess: paymentSuccess ?? this.paymentSuccess,
      openCheckout: openCheckout ?? this.openCheckout,
      checkoutAmount: checkoutAmount ?? this.checkoutAmount,
      invoiceData: invoiceData ?? this.invoiceData,
    );
  }

  @override
  List<Object?> get props => [
    items,
    paymentMethod,
    gst,
    loading,
    qrData,
    paymentSuccess,
    openCheckout,
    checkoutAmount,
    invoiceData,
  ];
}
