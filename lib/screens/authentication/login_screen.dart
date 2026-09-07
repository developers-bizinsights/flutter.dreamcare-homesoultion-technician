import 'package:biz_homecare_technician/screens/authentication/bloc/auth_bloc.dart';
import 'package:biz_homecare_technician/screens/authentication/forgot_password_screen.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/booking_screen.dart';
import 'package:biz_homecare_technician/utils/common_widgets.dart';
import 'package:biz_homecare_technician/utils/utils.dart';
import 'package:biz_homecare_technician/utils/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/AppTextStyles.dart';
import '../../utils/commonWidgets/common_text_field.dart';
import '../../utils/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static Widget builder() =>
      BlocProvider(create: (_) => AuthBloc(), child: const LoginScreen());

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubmit(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        LoginEvent(
          _emailController.text.trim(),
          _passwordController.text, // ✅ passwords are not trimmed
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),

                Text(
                  'Welcome Back!',
                  style: AppTextStyles.h1.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to your account',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey.shade500,
                  ),
                ),

                const SizedBox(height: 32),

                CommonTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter your email',
                  isRequired: true,
                  prefixIcon: icEmail,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    final emailRegex = RegExp(
                      r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                CommonTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  isRequired: true,
                  obscureText: true,
                  prefixIcon: icLock,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    return null;
                  },
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        navigateTo(context, const ForgotPasswordScreen()),
                    child: Text(
                      'Forgot Password?',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: secondaryBlue,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is LoginSuccess) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MyBookingsScreen(),
                        ),
                            (route) => false,
                      );
                    }
                    if (state is LoginError) {
                      showOverlayMessage(state.message);
                    }
                  },
                  builder: (context, state) {
                    return primaryButton(
                      label: 'Log In',
                      isLoading: state is LoginLoading,
                          () => _onSubmit(context),
                    );
                  },
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}