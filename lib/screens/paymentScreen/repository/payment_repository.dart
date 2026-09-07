import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/model/create_invoice_model.dart';
import 'package:flutter/foundation.dart';

class PaymentRepository {
  final Dio _dio = Dio();

  /*static const String keyId = "rzp_test_AMw2XFZeuPOVLj";
  static const String keySecret = "6E3sMR0UbtP95wSifCyQrF1L";

  String get _auth => "Basic ${base64Encode(utf8.encode('$keyId:$keySecret'))}";*/

  /// CREATE UPI QR
  Future<Map<String, dynamic>?> createQr(InvoiceData invoiceData) async {
    try {
      final response = await _dio.post(
        "https://api.razorpay.com/v1/payments/qr_codes",
        data: {
          "type": "upi_qr",
          "name": "Biz Home Care",
          "description": "Service Payment",
          "usage": "single_use",
          "fixed_amount": true,
          "payment_amount": ((invoiceData.totalAmount?.toDouble() ?? 0) * 100)
              .toInt(),
        },
        options: Options(
          headers: {
            "Authorization":
                "Basic ${base64Encode(utf8.encode('${invoiceData.razorpayKeyId}:${invoiceData.razorpayKeySecret}'))}",
            "Content-Type": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } on DioException catch (e) {
      if (e.response != null) {
        if (kDebugMode) {
          print("Razorpay error: ${e.response?.data}");
        }
      } else {
        if (kDebugMode) {
          print("Network error: ${e.message}");
        }
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print("Unexpected error: $e");
      }
      return null;
    }
  }

  /// CHECK PAYMENT STATUS
  Future<Response?> checkPaymentStatus(
    InvoiceData invoiceData,
    String qrId,
  ) async {
    try {
      final response = await _dio.get(
        "https://api.razorpay.com/v1/payments/qr_codes/$qrId/payments",
        options: Options(
          headers: {
            "Authorization":
                "Basic ${base64Encode(utf8.encode('${invoiceData.razorpayKeyId}:${invoiceData.razorpayKeySecret}'))}",
            "Content-Type": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        final payments = response.data["items"];

        if (payments != null && payments.isNotEmpty) {
          final payment = payments[0];

          if (payment["status"] == "captured") {
            return response;
          }
        }
      }

      return null;
    } on DioException catch (e) {
      if (kDebugMode) {
        print("API Error: ${e.response?.data ?? e.message}");
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print("Unexpected Error: $e");
      }
      return null;
    }
  }
}
