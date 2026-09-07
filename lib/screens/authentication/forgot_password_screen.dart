import 'package:biz_homecare_technician/utils/AppTextStyles.dart';
import 'package:biz_homecare_technician/utils/commonWidgets/common_text_field.dart';
import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:biz_homecare_technician/utils/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final int otpLength = 4;

  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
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

              const SizedBox(height: 24),

              Center(child: CommonImageLoader(imageSource: forgotPassword)),
              const SizedBox(height: 12),

              Center(
                child: Text(
                  'Forgot Password?',
                  style: AppTextStyles.h1.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
              SizedBox(height: 5),
              Center(
                child: Text(
                  'Don\'t worry! It happens. Please enter\nthe email associated with your account',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.normal,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),

              const SizedBox(height: 36),

              Form(
                key: formKey,
                child: CommonTextField(
                  label: "Email Address",
                  hint: "Enter your email",
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: icEmail,
                  isRequired: true,
                  validator: (value){
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }

                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: 64),

              primaryButton(label: "Send Reset Link", icon: icLinkArrow, () {
                if (formKey.currentState!.validate()) {

                  showOverlayMessage("Reset link sent successfully");
                }
                Navigator.pop(context);
              }),
            ],
          ),
        ),
      ),
    );
  }
}
