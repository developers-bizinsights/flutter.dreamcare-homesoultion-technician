import 'package:biz_homecare_technician/screens/accountScreen/account_screen.dart';
import 'package:biz_homecare_technician/screens/bookingScreen/booking_review_screen.dart';
import 'package:biz_homecare_technician/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/AppTextStyles.dart';
import '../../utils/common_image_loader.dart';
import '../../utils/constants.dart';
import '../../utils/utils.dart';
import 'bloc/booking_bloc.dart';
import 'model/booking_list_model.dart';

enum BookingStatus { upcoming, completed, cancelled }

BookingStatus mapStatus(String status) {
  switch (status) {
    case "assigned":
      return BookingStatus.upcoming;

    case "completed":
      return BookingStatus.completed;

    case "cancelled":
      return BookingStatus.cancelled;

    default:
      return BookingStatus.upcoming;
  }
}

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  static BlocProvider<BookingBloc> builder({Key? key}) {
    return BlocProvider(
      create: (_) => BookingBloc(),
      child: MyBookingsScreen(key: key),
    );
  }

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late AppLocalizations lang;
  final sessionManager = SessionManager();
  List<BookingData> bookings = [];

  @override
  void initState() {
    context.read<BookingBloc>().add(GetAllBookings());
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lang = AppLocalizations.of(context)!;
  }

  Future<void> _onRefresh() async {
    context.read<BookingBloc>().add(GetAllBookings());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context)=>AccountScreen())),
            child: Icon(Icons.account_circle_rounded, color: warningOrange,size: 28),
          ),
          SizedBox(width: 16),
        ],
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.myBookings,
              style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w400),
            ),
            SizedBox(height: 3),
            Text(
              lang.trackManageBooking,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              return TabBar(
                controller: _tabController,
                labelColor: secondaryBlue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: secondaryBlue,
                tabs: [
                  _tab(lang.upcoming, BookingStatus.upcoming, 0),
                  _tab(lang.completed, BookingStatus.completed, 1),
                  _tab(lang.cancelled, BookingStatus.cancelled, 2),
                ],
              );
            },
          ),
        ),
      ),
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state is AllBookingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AllBookingsLoaded) {
            bookings = state.bookingData;
            if (bookings.isEmpty) {
              return Center(child: Text(lang.noBookingsFound));
            }
            return TabBarView(
              controller: _tabController,
              children: [
                _bookingList(BookingStatus.upcoming),
                _bookingList(BookingStatus.completed),
                _bookingList(BookingStatus.cancelled),
              ],
            );
          }

          if (state is AllBookingsError) {
            return Center(child: Text(lang.noBookingsFound));
          }

          return SizedBox();
        },
      ),
    );
  }

  Tab _tab(String label, BookingStatus status, int index) {
    final count = bookings.where((b) => b.status?.name == status.name).length;

    return Tab(
      child: AnimatedBuilder(
        animation: _tabController,
        builder: (context, _) {
          final isSelected = _tabController.index == index;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isSelected ? secondaryBlue : Colors.grey,
                ),
              ),
              const SizedBox(width: 6),
              CircleAvatar(
                radius: 10,
                backgroundColor: isSelected
                    ? secondaryBlue
                    : Colors.grey.shade200,
                child: Text(
                  '$count',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 12,
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bookingList(BookingStatus status) {
    final filtered = bookings.where((b) => b.status == status).toList();
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: secondaryBlue,
      backgroundColor: Colors.white,
      strokeWidth: 3,
      displacement: 40,
      child: filtered.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(child: Text(lang.noBookingsFound)),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, index) {
                return _bookingCard(filtered[index]);
              },
            ),
    );
  }

  Widget _bookingCard(BookingData booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withAlpha(13)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${lang.bookedOn} ${formatMMDY(booking.createdAt ?? "")}',
                    style: AppTextStyles.bodySmall.copyWith(color: Colors.grey),
                  ),
                ],
              ),
              const Spacer(),

              SizedBox(
                height: 25,
                child: PopupMenuButton<String>(
                  enabled: booking.statusLabel?.toLowerCase() != "in-progress",
                  color: Colors.white,
                  onSelected: (value) {
                    context.read<BookingBloc>().add(
                      UpdateStatus(
                        bookingId: booking.bookingId ?? "",
                        status: value,
                      ),
                    );
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      enabled:
                          booking.statusLabel?.toLowerCase() != "in-progress",

                      value: "In-Progress",
                      child: const Text("In-Progress"),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: booking.status == BookingStatus.upcoming
                          ? Color(0XFFFFF5E4)
                          : booking.status == BookingStatus.completed
                          ? Color(0XFFF0FDF4)
                          : Color(0XFFFFF0F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          capitalize(booking.statusLabel ?? ""),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: booking.status == BookingStatus.upcoming
                                ? Color(0XFFEF2E2E)
                                : booking.status == BookingStatus.completed
                                ? Color(0XFF00A63E)
                                : Color(0XFFEF2E2E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (booking.statusLabel?.toLowerCase() ==
                            "assigned") ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: Color(0XFFDE8E07),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 4),
              if (booking.statusLabel?.toLowerCase() == "in-progress")
                InkWell(
                  onTap: () {
                    if (booking.statusLabel?.toLowerCase() == 'in-progress') {
                      navigateTo(
                        context,
                        BookingReviewScreen.builder(bookingData: booking),
                      );
                    }
                  },
                  child: Container(
                    height: 25,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0XFFDBEAFE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      capitalize("Create Bill"),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: secondaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Service info
          Row(
            children: [
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CommonImageLoader(
                      imageSource: "$imageBaseURL${booking.category?.imagePath}",
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.category?.title ?? "",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      booking.subcategory?.title ?? "",
                      style: AppTextStyles.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 12),
                child: Row(
                  children: [
                    CommonImageLoader(imageSource: icCalendar),
                    const SizedBox(width: 6),
                    Text(
                      booking.appointmentDate ?? "",
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    CommonImageLoader(imageSource: icClock),
                    const SizedBox(width: 6),
                    Text(
                      formatSlotTime(booking.slotTime ?? ""),
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonImageLoader(imageSource: icLocation),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "${booking.bookingAddress?.clientaddress?.addressLine1}, ${booking.bookingAddress?.clientaddress?.addressLine2}, ${booking.bookingAddress?.clientaddress?.city}, ${booking.bookingAddress?.clientaddress?.state}, ${booking.bookingAddress?.clientaddress?.postalCode}",
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
