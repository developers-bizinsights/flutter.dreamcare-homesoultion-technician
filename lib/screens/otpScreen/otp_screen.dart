import 'dart:async';

import 'package:biz_homecare_technician/screens/bookingScreen/bloc/booking_bloc.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/model/booking_list_model.dart';
import 'package:biz_homecare_technician/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/AppTextStyles.dart';
import '../../utils/common_widgets.dart';
import '../../utils/constants.dart';
import '../../utils/session_manager.dart';
import '../../utils/widgets.dart';
import '../authentication/bloc/auth_bloc.dart';
import '../paymentScreen/collect_payment_screen.dart';

class OtpScreen extends StatefulWidget {
  final BookingData bookingData;

  const OtpScreen({super.key, required this.bookingData});

  static BlocProvider<AuthBloc> builder({required BookingData bookingData}) {
    return BlocProvider(
      create: (_) => AuthBloc(),
      child: OtpScreen(bookingData: bookingData),
    );
  }

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final int otpLength = 6;
  SessionManager sessionManager = SessionManager();
  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;
  late AppLocalizations lang;

  int _secondsRemaining = 30;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    controllers = List.generate(otpLength, (_) => TextEditingController());
    focusNodes = List.generate(otpLength, (_) => FocusNode());
    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lang = AppLocalizations.of(context)!;
  }

  void _startTimer() {
    _secondsRemaining = 30;
    _canResend = false;

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get otp => controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: BoxDecoration(
                  color: secondaryBlueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: secondaryBlue,
                    size: 16,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "OTP",
                  style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 3),
                Text(
                  "Verify your OTP",
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 10),
            Divider(thickness: 0.5),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Enter OTP",
                    style: AppTextStyles.h1.copyWith(
                      color: secondaryBlue,
                      fontWeight: FontWeight.normal,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'A 6-digit OTP has been sent to the customer\'s\nregistered mobile number',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 36),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      otpLength,
                      (index) => _otpBox(index),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text(
                    "Didn't receive the code?",
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 6),

                  GestureDetector(
                    onTap: _canResend
                        ? () {
                            _startTimer();
                          }
                        : null,
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: _canResend
                                ? lang.resendOtp
                                : "${lang.resendOtpIn}:  ",
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: textSecondary,
                            ),
                          ),
                          if (!_canResend)
                            TextSpan(
                              text:
                                  "00:${_secondsRemaining.toString().padLeft(2, '0')}",
                              style: TextStyle(color: secondaryBlue),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: secondaryBlueLight200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: secondaryBlue,
                          height: 1.6,
                        ),

                        children: [
                          TextSpan(
                            text: 'Note: ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: secondaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text:
                                'The OTP is sent to the customer for security verification. Please ask the customer to share the OTP before proceeding.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Spacer(),

            Divider(thickness: 0.5),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: BlocConsumer<BookingBloc, BookingState>(
                listener: (context, state) {
                  if (state is VerifyOTPSuccess) {
                   /* navigateTo(
                      context,
                      CollectPaymentScreen.builder(bookingData: widget.bookingData),
                    );*/
                  }
                  if (state is VerifyOTPError) {
                    showOverlayMessage(state.message);
                  }
                },
                builder: (context, state) {
                  return primaryButton(
                    label: lang.verifyContinue,
                    isLoading: state is VerifyOTPLoading,
                    () {
                      if (otp.length != otpLength) {
                        showOverlayMessage(lang.validOtp);
                        return;
                      }

                      context.read<BookingBloc>().add(
                        VerifyOTP(
                          bookingId: widget.bookingData.bookingId ?? "",
                          otp: otp,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Single OTP box
  Widget _otpBox(int index) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: SizedBox(
        width: 50,
        height: 50,
        child: Focus(
          onKeyEvent: (node, event) {
            if (event.logicalKey == LogicalKeyboardKey.backspace &&
                controllers[index].text.isEmpty &&
                index > 0) {
              focusNodes[index - 1].requestFocus();
              controllers[index - 1].clear();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.only(bottom: 2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: enableBorderColor),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                if (index < otpLength - 1) {
                  focusNodes[index + 1].requestFocus();
                } else {
                  focusNodes[index].unfocus();
                }
              }
            },
            onTap: () {
              controllers[index].selection = TextSelection(
                baseOffset: 0,
                extentOffset: controllers[index].text.length,
              );
            },
          ),
        ),
      ),
    );
  }
}
