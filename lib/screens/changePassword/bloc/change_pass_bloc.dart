import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_result.dart';
import '../../../../utils/common_widgets.dart';

part 'change_password_event.dart';
part 'change_password_state.dart';

class ChangePasswordBloc extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  final apiClient = ApiClient();

  ChangePasswordBloc() : super(ChangePasswordInitial()) {
    on<ChangePasswordSubmit>((event, emit) async {
      if (state is ChangePasswordLoading) return;

      emit(ChangePasswordLoading());

      final ApiResult result = await apiClient.request(
        path: "authentication/v1/api_changepassword",
        method: "POST",
        data: {
          "old_password": event.oldPassword,
          "password": event.newPassword,
          "confirm_password": event.confirmPassword,
        },
        fromJson: (json) => json,
      );

      if (result is ApiSuccess) {
        final httpCode = result.data['http_code'];
        final message  = result.data['message'] ?? 'Password changed successfully';

        if (httpCode == "OK") {
          emit(ChangePasswordSuccess(message: message));
        } else {
          showOverlayMessage(message);
          emit(ChangePasswordError(message: message));
        }
      } else if (result is ApiFailure) {
        final data = result.exception.data;
        final msg  = data is List && data.isNotEmpty
            ? data[0]['msg'] as String
            : result.exception.message;
        showOverlayMessage(msg);
        emit(ChangePasswordError(message: msg));
      }
    });
  }
}