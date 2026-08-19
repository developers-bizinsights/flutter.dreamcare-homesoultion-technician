import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/AppTextStyles.dart';
import '../../utils/commonWidgets/common_text_field.dart';
import '../../utils/common_widgets.dart';
import '../../utils/constants.dart';
import '../../utils/widgets.dart';
import 'bloc/change_pass_bloc.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  static Widget builder() => BlocProvider(
        create: (_) => ChangePasswordBloc(),
        child: const ChangePasswordScreen(),
      );

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey          = GlobalKey<FormState>();
  final _oldPassController     = TextEditingController();
  final _newPassController     = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  void _onSubmit(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ChangePasswordBloc>().add(
        ChangePasswordSubmit(
          oldPassword:     _oldPassController.text,
          newPassword:     _newPassController.text,
          confirmPassword: _confirmPassController.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(
          'Change Password',
          style: AppTextStyles.h2,
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 8),

                Text(
                  'Update your password',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey.shade500,
                  ),
                ),

                const SizedBox(height: 32),

                // ── Current password ──────────────────────────
                CommonTextField(
                  controller: _oldPassController,
                  label: 'Current Password',
                  hint: 'Enter your current password',
                  isRequired: true,
                  obscureText: true,
                  prefixIcon: icLock,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Current password is required';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // ── New password ──────────────────────────────
                CommonTextField(
                  controller: _newPassController,
                  label: 'New Password',
                  hint: 'Enter your new password',
                  isRequired: true,
                  obscureText: true,
                  prefixIcon: icLock,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'New password is required';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    if (value == _oldPassController.text) {
                      return 'New password must differ from current';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // ── Confirm password ──────────────────────────
                CommonTextField(
                  controller: _confirmPassController,
                  label: 'Confirm Password',
                  hint: 'Re-enter your new password',
                  isRequired: true,
                  obscureText: true,
                  prefixIcon: icLock,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _newPassController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // ── Submit button ─────────────────────────────
                BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
                  listener: (context, state) {
                    if (state is ChangePasswordSuccess) {
                      showOverlayMessage(state.message);
                      Navigator.pop(context);
                    }
                    if (state is ChangePasswordError) {
                      showOverlayMessage(state.message);
                    }
                  },
                  builder: (context, state) {
                    return primaryButton(
                      label: 'Update Password',
                      isLoading: state is ChangePasswordLoading,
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