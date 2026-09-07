import 'package:biz_homecare_technician/utils/AppTextStyles.dart';
import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/payment_bloc.dart';
import 'bloc/payment_event.dart';
import 'bloc/payment_state.dart';
class QrPaymentSheet extends StatelessWidget {
  const QrPaymentSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        final bloc = context.read<PaymentBloc>();

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.96,
          minChildSize: 0.80,
          maxChildSize: 0.96,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  /// DRAG HANDLE
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  /// HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Scan & Pay",
                        style: AppTextStyles.h3.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          Navigator.pop(context);
                          bloc.add(CancelQrPollingEvent());
                        },
                      )
                    ],
                  ),


                  /// QR AREA

                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: [
                          if (state.qrData == null)
                            const Column(
                              children: [
                                SizedBox(height: 120),
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text("Generating QR code..."),
                              ],
                            )
                          else
                            SizedBox(
                              height: MediaQuery.of(context).size.height*0.85,
                              width: double.infinity,
                              child: CommonImageLoader(
                                imageSource: state.qrData!["image_url"],

                              ),
                            ),
                        ],
                      ),
                    ),
                  ),



                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }
}