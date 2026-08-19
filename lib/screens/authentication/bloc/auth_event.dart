part of 'auth_bloc.dart';

abstract class AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  LoginEvent(this.email, this.password);

  @override
  String toString() => 'LoginEvent{email: $email, password: $password}';
}

class ForgotPassword extends AuthEvent {
  final String email;

  ForgotPassword(this.email);

  @override
  String toString() => 'ForgotPassword{email: $email}';
}
