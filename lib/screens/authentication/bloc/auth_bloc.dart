import 'package:biz_homecare_technician/core/network/api_client.dart';
import 'package:biz_homecare_technician/screens/authentication/bloc/model/LoginModel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_result.dart';
import '../../../core/network/secureStorage/token_storage.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/session_manager.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final apiClient = ApiClient();
  final sessionManager = SessionManager();

  AuthBloc() : super(AuthInitial()) {
    on<LoginEvent>((event, emit) async {
      if (state is LoginLoading) return;

      emit(LoginLoading());

      final ApiResult<LoginModel> result = await apiClient.request(
        path: "authentication/v1/api_login",
        method: "POST",
        data: {"email": event.email, "password": event.password},
        fromJson: (json) => LoginModel.fromJson(json),
      );

      if (result is ApiSuccess<LoginModel>) {
        if (result.data.httpCode == "OK") {
          sessionManager.isLogin = true;
          TokenStorage.saveLoginTokens(
            accessToken: result.data.data?.accessToken ?? '',
            refreshToken: result.data.data?.refreshToken ?? '',
          );
          sessionManager.userName = result.data.data?.user?.fullName ?? '';
          sessionManager.userEmail = result.data.data?.user?.email ?? '';
          sessionManager.userRole = result.data.data?.user?.role?? '';

          emit(LoginSuccess(loginData: result.data.data!));
        } else {
          emit(LoginError(message: result.data.message ?? ''));
        }
      } else if (result is ApiFailure<LoginModel>) {
        final responseData = result.exception.message;
        if (responseData == "Validation error") {
          showOverlayMessage(result.exception.data[0]['msg']);
          emit(LoginError(message: result.exception.data[0]['msg']));
        } else {
          showOverlayMessage(responseData);
          emit(LoginError(message: responseData));
        }
      }
    });

    on<ForgotPassword>((event, emit) async {
      if (state is ForgotPasswordLoading) return;

      emit(ForgotPasswordLoading());

      final ApiResult<LoginModel> result = await apiClient.request(
        path: "authentication/v1/api_forgetpassword",
        method: "POST",
        data: {"email": event.email},
        fromJson: (json) => LoginModel.fromJson(json),
      );

      if (result is ApiSuccess<LoginModel>) {
        if (result.data.httpCode == "OK") {
          emit(ForgotPasswordSuccess());
        } else {
          emit(ForgotPasswordError(message: result.data.message ?? ''));
        }
      } else if (result is ApiFailure<LoginModel>) {
        final responseData = result.exception.data;
        if (responseData is List) {
          var message = responseData[0]['msg'];
          showOverlayMessage(message);
          emit(ForgotPasswordError(message: message));
        }
      }
    });
  }
}
