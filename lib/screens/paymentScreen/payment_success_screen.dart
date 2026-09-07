import 'package:biz_homecare_technician/screens/bookingScreen/booking_screen.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/model/booking_gst_model.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/model/create_invoice_model.dart';
import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:biz_homecare_technician/utils/utils.dart';
import 'package:flutter/material.dart';

import '../../utils/AppTextStyles.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final BookingDetailData bookingData;
  final InvoiceData? invoiceData;
  final double? totalAmount;
  final String paymentType;

  const PaymentSuccessScreen({
    super.key,
    required this.bookingData,
    required this.invoiceData,
    this.totalAmount,
    this.paymentType = "Cash",
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, animation, secondaryAnimation) =>
              MyBookingsScreen.builder(),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
            (route) => false,
      );

    });


    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, animation, secondaryAnimation) =>
                MyBookingsScreen.builder(),
            transitionsBuilder: (_, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          ),
              (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: secondaryBlue,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              /// SUCCESS ICON
              FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: SizedBox(
                    height: 150,
                    width: 150,
                    child: Card(
                      elevation: 20,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(30.0),
                        child: CommonImageLoader(
                          imageSource: icCorrectBook,
                          color: secondaryBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),

              /// TITLE
              Text(
                "Payment Successful!",
                style: AppTextStyles.h1.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              /// AMOUNT
              Text(
                "₹${widget.totalAmount?.toStringAsFixed(2)} collected",
                style: AppTextStyles.bodyLarge.copyWith(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 28),

              /// PAYMENT INFO CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [

                    /// PAYMENT METHOD
                    _rowItem("Payment Method", capitalize(widget.paymentType)),

                    const SizedBox(height: 10),

                    /// CUSTOMER
                    _rowItem(
                        "Customer", widget.bookingData.client?.fullName ?? ""),

                    // const SizedBox(height: 10),

                    /// BOOKING ID
                    // _rowItem("Booking ID", "BK001"),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              /// FOOTER TEXT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Transaction completed successfully.\nThe booking has been marked as paid.",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowItem(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.bodySmall.copyWith(color: Colors.grey),
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
