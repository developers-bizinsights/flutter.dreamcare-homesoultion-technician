part of 'booking_bloc.dart';

abstract class BookingEvent {}

class LoadBookingSlots extends BookingEvent {
  final String categoryId;
  final String appointmentDate;

  LoadBookingSlots(this.categoryId, this.appointmentDate);
}

class LoadSavedAddress extends BookingEvent {
  LoadSavedAddress();
}

class BookService extends BookingEvent {
  final String categoryId;
  final String subCategoryId;
  final String timeSlotId;
  final String appointmentDate;
  final String addressId;
  final String slotTime;

  BookService({
    required this.appointmentDate,
    required this.subCategoryId,
    required this.categoryId,
    required this.timeSlotId,
    required this.addressId,
    required this.slotTime,
  });
}

class AddNewAddress extends BookingEvent {
  final String addressType;
  final String clientAddressId;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String pinCode;

  AddNewAddress({
    required this.clientAddressId,
    required this.addressLine1,
    required this.addressLine2,
    required this.addressType,
    required this.pinCode,
    required this.city,
  });
}

class GetAllBookings extends BookingEvent {}

class UpdateStatus extends BookingEvent{
  final String bookingId;
  final String status;

  UpdateStatus({required this.bookingId, required this.status});
}

class SendBookingOTP extends BookingEvent {
  final String bookingId;

  SendBookingOTP({required this.bookingId});
}

class GetBookingDetails extends BookingEvent {
  final String bookingId;

  GetBookingDetails({required this.bookingId});
}

class VerifyOTP extends BookingEvent {
  final String bookingId;
  final String otp;

  VerifyOTP({required this.bookingId, required this.otp});
}
