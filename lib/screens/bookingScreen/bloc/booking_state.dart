part of 'booking_bloc.dart';

abstract class BookingState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class BookingInitial extends BookingState {}

final class BookingSlotLoading extends BookingState {}

final class BookingSlotLoaded extends BookingState {
  final List<BookingSlotData> slots;

  BookingSlotLoaded({required this.slots});
}

final class BookingSlotError extends BookingState {
  final String message;

  BookingSlotError({this.message = ''});
}

final class SavedAddLoading extends BookingState {}

final class SavedAddLoaded extends BookingState {
  final List<SavedAddressData> addresses;
  final SubscribedData subscribedData;

  SavedAddLoaded({required this.addresses, required this.subscribedData});

  SavedAddLoaded copyWith({
    List<SavedAddressData>? addresses,
    SubscribedData? subscribedData,
  }) {
    return SavedAddLoaded(
      addresses: addresses ?? this.addresses,
      subscribedData: subscribedData ?? this.subscribedData,
    );
  }
}

final class SavedAddError extends BookingState {
  final String message;

  SavedAddError({this.message = ''});
}

final class BookServiceLoading extends BookingState {}

final class BookedService extends BookingState {
  final String bookingId;

  BookedService({required this.bookingId});
}

final class BookServiceError extends BookingState {
  final String message;

  BookServiceError({this.message = ''});
}

final class AddNewAddressLoading extends BookingState {}

final class AddNewAddressSuccess extends BookingState {
  AddNewAddressSuccess();
}

final class AddNewAddressError extends BookingState {
  final String message;

  AddNewAddressError({this.message = ''});
}

final class AllBookingsLoading extends BookingState {}

final class AllBookingsLoaded extends BookingState {
  final List<BookingData> bookingData;

  AllBookingsLoaded({required this.bookingData});

  @override
  List<Object?> get props => [...bookingData];
}

final class AllBookingsError extends BookingState {
  final String message;

  AllBookingsError({this.message = ''});
}

class SendBookingOtpLoading extends BookingState {}

class SendBookingOtpSuccess extends BookingState {}

class SendBookingOtpError extends BookingState {
  final String message;

  SendBookingOtpError({this.message = ''});
}

class BookingDetailsLoading extends BookingState {}

class BookingDetailsLoaded extends BookingState {
  final BookingDetailData bookingDetailData;

  BookingDetailsLoaded({required this.bookingDetailData});
}

class BookingDetailsError extends BookingState {
  final String message;

  BookingDetailsError({this.message = ''});
}

class VerifyOTPLoading extends BookingState {}

class VerifyOTPSuccess extends BookingState {}

class VerifyOTPError extends BookingState {
  final String message;

  VerifyOTPError({this.message = ''});
}

class UpdateStatusLoading extends BookingState {}

class UpdateStatusSuccess extends BookingState {}

class UpdateStatusError extends BookingState {
  final String message;

  UpdateStatusError({this.message = ''});
}
