import 'package:biz_homecare_technician/screens/bookingScreen/model/booking_gst_model.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/model/common_response_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/session_manager.dart';
import '../booking_screen.dart';
import '../model/booking_list_model.dart';
import '../model/booking_slots_model.dart';
import '../model/client_subscription_model.dart';
import '../model/saved_address_model.dart';

part 'booking_event.dart';

part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc() : super(BookingInitial()) {
    ApiClient apiClient = ApiClient();
    final sessionManager = SessionManager();

    on<LoadBookingSlots>((event, emit) async {
      if (state is BookingSlotLoading) return;

      emit(BookingSlotLoading());

      final ApiResult<BookingSlotsModel> result = await apiClient.request(
        path: "booking/v1/api_fetchslotsbydate",
        method: "POST",
        data: {
          "category_id": event.categoryId,
          "appointment_date": event.appointmentDate,
        },
        fromJson: (json) => BookingSlotsModel.fromJson(json),
      );

      if (result is ApiSuccess<BookingSlotsModel>) {
        if (result.data.httpCode == "OK") {
          emit(BookingSlotLoaded(slots: result.data.data!));
        } else {
          showOverlayMessage(result.data.message.toString());
        }
      } else if (result is ApiFailure<BookingSlotsModel>) {
        showOverlayMessage(result.exception.message);
        emit(BookingSlotError(message: result.exception.message));
      }
    });

    on<LoadSavedAddress>((event, emit) async {
      if (state is SavedAddLoading) return;

      emit(SavedAddLoading());

      final ApiResult<SavedAddressModel> addressResult = await apiClient
          .request(
            path: "client/v1/api_fetchclientaddress",
            method: "POST",
            data: {'client_id': sessionManager.userId},
            fromJson: (json) => SavedAddressModel.fromJson(json),
          );

      final ApiResult<ClientSubscriptionModel> subscriptionResult =
          await apiClient.request(
            path: "client/v1/api_clientsubscriptionflag",
            method: "POST",
            fromJson: (json) => ClientSubscriptionModel.fromJson(json),
          );

      List<SavedAddressData> addresses = [];
      SubscribedData subscribedData = SubscribedData();

      if (addressResult is ApiSuccess<SavedAddressModel>) {
        if (addressResult.data.httpCode == "OK") {
          addresses = addressResult.data.data ?? [];
        }
      }

      if (subscriptionResult is ApiSuccess<ClientSubscriptionModel>) {
        if (subscriptionResult.data.httpCode == "OK") {
          subscribedData = subscriptionResult.data.data ?? SubscribedData();
        }
      }

      emit(
        SavedAddLoaded(addresses: addresses, subscribedData: subscribedData),
      );
    });

    on<GetAllBookings>((event, emit) async {
      if (state is BookServiceLoading) return;

      emit(AllBookingsLoading());

      final ApiResult<BookingListModel> result = await apiClient.request(
        path: "user/v1/api_bookinglist",
        method: "POST",
        data: {},
        fromJson: (json) => BookingListModel.fromJson(json),
      );

      if (result is ApiSuccess<BookingListModel>) {
        if (result.data.httpCode == "OK") {
          emit(AllBookingsLoaded(bookingData: result.data.data?.rows ?? []));
        } else {
          emit(AllBookingsError(message: result.data.message ?? ""));
        }
      } else if (result is ApiFailure<BookingListModel>) {
        if (result.exception.statusCode != 404) {
          showOverlayMessage(result.exception.message);
        }
        emit(AllBookingsError(message: result.exception.message));
      }
    });

    /*on<SendBookingOTP>((event, emit) async {
      if (state is BookServiceLoading) return;

      emit(SendBookingOtpLoading());

      final ApiResult<CommonResponseModel> result = await apiClient.request(
        path: "booking/v1/api_sendbookingotp",
        method: "POST",
        data: {"booking_id": event.bookingId},
        fromJson: (json) => CommonResponseModel.fromJson(json),
      );

      if (result is ApiSuccess<CommonResponseModel>) {
        if (result.data.httpCode == "OK") {
          emit(SendBookingOtpSuccess());
        } else {
          emit(SendBookingOtpError(message: result.data.message ?? ""));
        }
      } else if (result is ApiFailure<CommonResponseModel>) {
        if (result.exception.statusCode != 404) {
          showOverlayMessage(result.exception.message);
        }
        emit(SendBookingOtpError(message: result.exception.message));
      }
    });*/

    on<GetBookingDetails>((event, emit) async {
      if (state is BookServiceLoading) return;

      emit(BookingDetailsLoading());

      final ApiResult<BookingDetailsResponse> result = await apiClient.request(
        path: "booking/v1/api_selectbyid",
        method: "POST",
        data: {"booking_id": event.bookingId},
        fromJson: (json) => BookingDetailsResponse.fromJson(json),
      );

      if (result is ApiSuccess<BookingDetailsResponse>) {
        if (result.data.httpCode == "OK") {
          emit(BookingDetailsLoaded(bookingDetailData: result.data.data??BookingDetailData()));
        }
      } else if (result is ApiFailure<BookingDetailsResponse>) {
        if (result.exception.statusCode != 404) {
          showOverlayMessage(result.exception.message);
        }
        emit(BookingDetailsError(message: result.exception.message));
      }
    });

    on<VerifyOTP>((event, emit) async {
      if (state is VerifyOTPLoading) return;

      emit(VerifyOTPLoading());

      final ApiResult<CommonResponseModel> result = await apiClient.request(
        path: "booking/v1/api_verifybookingotp",
        method: "POST",
        data: {"booking_id": event.bookingId, "otp_code": event.otp},
        fromJson: (json) => CommonResponseModel.fromJson(json),
      );

      if (result is ApiSuccess<CommonResponseModel>) {
        if (result.data.httpCode == "OK") {
          emit(VerifyOTPSuccess());
        } else {
          emit(VerifyOTPError(message: result.data.message ?? ""));
        }
      } else if (result is ApiFailure<CommonResponseModel>) {
        if (result.exception.statusCode != 404) {
          showOverlayMessage(result.exception.message);
        }
        emit(VerifyOTPError(message: result.exception.message));
      }
    });
    on<UpdateStatus>((event, emit) async {
      showOverlayLoader();

      final ApiResult<CommonResponseModel> result = await apiClient.request(
        path: "booking/v1/api_updatebookingstatus",
        method: "POST",
        data: {"booking_id": event.bookingId, "status": event.status},
        fromJson: (json) => CommonResponseModel.fromJson(json),
      );
      hideOverlayLoader();
      if (result is ApiSuccess<CommonResponseModel>) {
        if (result.data.httpCode == "OK") {
          if (state is AllBookingsLoaded) {
            final updatedBookings = (state as AllBookingsLoaded).bookingData
                .map((booking) {
                  if (booking.bookingId == event.bookingId) {
                    return booking.copyWith(
                      status: mapStatus(event.status),
                      statusLabel: event.status,
                    );
                  }
                  return booking;
                })
                .toList();

            emit(AllBookingsLoaded(bookingData: updatedBookings));
          }
        } else {
          emit(UpdateStatusError(message: result.data.message ?? ""));
        }
      } else if (result is ApiFailure<CommonResponseModel>) {
        if (result.exception.statusCode != 404) {
          showOverlayMessage(result.exception.message);
        }
        emit(UpdateStatusError(message: result.exception.message));
      }
    });
  }
}
