part of 'change_pass_bloc.dart';


abstract class ChangePasswordEvent {}

class ChangePasswordSubmit extends ChangePasswordEvent {
  final String oldPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordSubmit({
    required this.oldPassword,
    required this.newPassword,
    required this.confirmPassword,
  });
}