import 'package:biz_homecare_technician/screens/bookingScreen/model/booking_list_model.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/collect_payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/navigation_service/navigation_service.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/AppTextStyles.dart';
import '../../utils/common_image_loader.dart';
import '../../utils/common_widgets.dart';
import '../../utils/constants.dart';
import '../../utils/utils.dart';
import '../../utils/widgets.dart';
import 'bloc/booking_bloc.dart';

class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({super.key, required this.bookingData});

  final BookingData bookingData;

  static BlocProvider<BookingBloc> builder({
    required BookingData bookingData,
  }) => BlocProvider(
    create: (_) => BookingBloc(),
    child: BookingReviewScreen(bookingData: bookingData),
  );

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  late AppLocalizations lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lang = AppLocalizations.of(context)!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Center(
            child: Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: secondaryBlueLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: secondaryBlue,
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.reviewSummary,
              style: AppTextStyles.h3.copyWith(color: textPrimary),
            ),
            Text(
              lang.confirmBookingDetails,
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _infoBanner(),
              /*const SizedBox(height: 16),
              _serviceCard(),*/
              const SizedBox(height: 16),
              _serviceDetails(),
              const SizedBox(height: 16),
              _locationCard(),
              const SizedBox(height: 16),
              _scheduleCard(),
              const SizedBox(height: 48),

              _confirmButton(context),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- INFO BANNER ----------------
  Widget _infoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: secondaryBlueLight200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: const BoxDecoration(
              color: secondaryBlue,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CommonImageLoader(imageSource: icCorrectBook),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${lang.bookingReady}!",
                  style: AppTextStyles.bodyLarge.copyWith(color: secondaryBlue),
                ),
                SizedBox(height: 4),
                Text(
                  lang.reviewDetailsConfirm,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: secondaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- SERVICE DETAILS ----------------
  Widget _serviceDetails() {
    return _sectionCard(lang.serviceDetails, [
      _detailRow(
        icAccount,
        lang.serviceType,
        widget.bookingData.category?.title ?? '',
      ),
      Divider(thickness: 0.6),
      SizedBox(height: 10),
      _detailRow(
        icTravel,
        lang.traveling,
        lang.free,
        trailingTag: lang.noCharge,
      ),
    ]);
  }

  // ---------------- LOCATION ----------------
  Widget _locationCard() {
    return _sectionCard(lang.serviceLocation, showTrailing: true, [
      _detailRow(
        icLocation,
        "${widget.bookingData.bookingAddress?.clientaddress?.addressLine1}, ${widget.bookingData.bookingAddress?.clientaddress?.addressLine2}",
        "${widget.bookingData.bookingAddress?.clientaddress?.city} Gujarat India",
        showTrailing: true,
      ),
    ]);
  }

  // ---------------- SCHEDULE ----------------
  Widget _scheduleCard() {
    return _sectionCard(lang.schedule, [
      _detailRow(
        icCalendar,
        lang.bookingDate,
        formatDate(widget.bookingData.appointmentDate ?? ""),
      ),
      _detailRow(
        icClock,
        lang.bookingTime,
        formatSlotTime(widget.bookingData.slotTime ?? ""),
      ),
    ]);
  }

  // ---------------- SECTION WRAPPER ----------------
  Widget _sectionCard(
    String title,
    List<Widget> children, {
    bool showTrailing = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),
              Spacer(),
              if (showTrailing)
                InkWell(
                  onTap: () {
                    if (NavigationService.navigatorKey.currentContext != null) {
                      Navigator.pop(
                        NavigationService.navigatorKey.currentContext!,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      lang.change,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: secondaryBlue,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(
    String icon,
    String title,
    String value, {
    String? trailingTag,
    String? trailingAction,
    bool? showTrailing = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: secondaryBlueLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: CommonImageLoader(imageSource: icon, color: secondaryBlue),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: showTrailing == true
                      ? AppTextStyles.bodyMedium.copyWith(color: Colors.black)
                      : AppTextStyles.bodySmall.copyWith(color: textSecondary),
                ),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: showTrailing == true ? textSecondary : Colors.black,
                  ),
                ),
              ],
            ),
          ),
          if (trailingTag != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: secondaryBlueLight200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                trailingTag,
                style: AppTextStyles.bodyMedium.copyWith(color: secondaryBlue),
              ),
            ),
          if (trailingAction != null)
            Text(
              trailingAction,
              style: AppTextStyles.bodyMedium.copyWith(
                color: secondaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- CTA ----------------
  Widget _confirmButton(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state is BookingDetailsError) {
          showOverlayMessage(state.message);
        }

        if (state is BookingDetailsLoaded) {
          navigateTo(
            context,
            CollectPaymentScreen.builder(bookingData: state.bookingDetailData),
          );
        }
      },
      builder: (context, state) {
        return primaryButton(
          label: lang.confirmBooking,
          icon: icCorrectBook,
          isLoading: state is BookingDetailsLoading,
          () {
            context.read<BookingBloc>().add(
              GetBookingDetails(bookingId: widget.bookingData.bookingId ?? ""),
            );
          },
        );
      },
    );
  }

  String formatDate(String slotDate) {
    final date = DateFormat("yyyy-MM-dd").parse(slotDate);

    return DateFormat('MMMM dd, yyyy').format(date);
  }
}
