import 'package:biz_homecare_technician/screens/bookingScreen/model/booking_gst_model.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/model/amount_item.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/payment_success_screen.dart';
import 'package:biz_homecare_technician/screens/paymentScreen/qr_payment_sheet.dart';
import 'package:biz_homecare_technician/utils/commonWidgets/common_text_field.dart';
import 'package:biz_homecare_technician/utils/common_image_loader.dart';
import 'package:biz_homecare_technician/utils/common_widgets.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:biz_homecare_technician/utils/utils.dart';
import 'package:biz_homecare_technician/utils/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../utils/AppTextStyles.dart';
import 'bloc/payment_bloc.dart';
import 'bloc/payment_event.dart';
import 'bloc/payment_state.dart';

// --- Named color constants (move these to constants.dart) ---
const Color _addButtonBg = Color(0XFFFFEBE2);
const Color _addButtonFg = Color(0XFFEA520F);
const Color _importantBg = Color(0XFFFFF7ED);
const Color _importantBorder = Color(0XFFFFD6A7);

class CollectPaymentScreen extends StatefulWidget {
  final BookingDetailData bookingData;

  const CollectPaymentScreen({super.key, required this.bookingData});

  static Widget builder({required BookingDetailData bookingData}) =>
      BlocProvider(
        create: (_) => PaymentBloc(),
        child: CollectPaymentScreen(bookingData: bookingData),
      );

  @override
  State<CollectPaymentScreen> createState() => _CollectPaymentScreenState();
}

class _CollectPaymentScreenState extends State<CollectPaymentScreen> {
  late Razorpay _razorpay;

  // FIX: Removed unused priceController.
  // gstController is kept only for display; editability is controlled by
  // whether the server pre-filled a value (see GST field below).
  final TextEditingController gstController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    gstController.text = widget.bookingData.gstAmount ?? "";
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    gstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: BoxDecoration(
                  color: secondaryBlueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12.0),
                child: Icon(Icons.arrow_back_ios_new, color: secondaryBlue, size: 16),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              "Collect Payment",
              style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: warningOrange.withAlpha(25),
              border: Border.all(color: warningOrange.withAlpha(45)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 16.0),
            child: Text(
              'Pending',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.orange.shade900),
            ),
          ),
        ],
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(10),
          child: Container(height: 1, color: Colors.grey.shade200),
        ),
      ),

      // FIX: Single BlocListener at body level handles all state changes.
      // Removed redundant inner BlocConsumer whose listener was empty.
      body: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state.qrData != null) {
            final paymentBloc = context.read<PaymentBloc>();
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (_) => BlocProvider.value(
                value: paymentBloc,
                child: const QrPaymentSheet(),
              ),
            );
          }

          if (state.paymentSuccess) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => PaymentSuccessScreen(
                  bookingData: widget.bookingData,
                  invoiceData: state.invoiceData,
                  totalAmount: state.total,
                  paymentType: state.paymentMethod,
                ),
              ),
                  (route) => false,
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ── CUSTOMER DETAILS ──────────────────────────────────
                _card(
                  "Customer Details",
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailRow(
                        "Name",
                        widget.bookingData.client?.fullName ?? "",
                      ),
                      const SizedBox(height: 16),
                      _detailRow(
                        "Address",
                        [
                          widget.bookingData.bookingAddress?.clientaddress?.addressLine1,
                          widget.bookingData.bookingAddress?.clientaddress?.addressLine2,
                          widget.bookingData.bookingAddress?.clientaddress?.city,
                          widget.bookingData.bookingAddress?.clientaddress?.state,
                          widget.bookingData.bookingAddress?.clientaddress?.country,
                        ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
                        valueAlign: TextAlign.end,
                        valueFlex: 5,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── SERVICE SUMMARY ───────────────────────────────────
                _card(
                  "Service Summary",
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.bookingData.category?.title ?? "",
                          style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.bookingData.category?.description ?? "",
                          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${formatDate(widget.bookingData.appointmentDate ?? "")} • ${formatSlotTime(widget.bookingData.slotTime ?? "")}",
                          style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── AMOUNT BREAKDOWN ──────────────────────────────────
                // FIX: card() is now properly closed; payment method card
                // is a sibling, not nested inside Amount Breakdown.
                _card(
                  "Amount Breakdown",
                  BlocBuilder<PaymentBloc, PaymentState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          ...state.items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            final bool isDefaultItem = index == 0 || index == 1;
                            final String defaultTitle =
                            index == 0 ? "Materials" : index == 1 ? "Labour" : item.title;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: CommonTextField(
                                      key: ValueKey('title_$index'),
                                      label: index == 0 ? 'Title' : '',
                                      hint: 'Title',
                                      enabled: !isDefaultItem,
                                      initialValue: item.title,
                                      controller: index==0||index==1?TextEditingController(text: item.title):null,
                                      onChanged: (value) {
                                        context.read<PaymentBloc>().add(
                                          UpdateItemEvent(index: index, title: value),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CommonTextField(
                                      key: ValueKey('price_$index'),
                                      label: index == 0 ? 'Price' : '',
                                      hint: '₹ Price',
                                      keyboardType: TextInputType.number,
                                      initialValue: item.value,
                                      onChanged: (value) {
                                        context.read<PaymentBloc>().add(
                                          UpdateItemEvent(
                                            index: index,
                                            title: isDefaultItem ? defaultTitle : item.title,
                                            price: value,
                                            gst: widget.bookingData.gstValue.toString(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  if (!isDefaultItem)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0, bottom: 12),
                                      child: InkWell(
                                        onTap: () => context
                                            .read<PaymentBloc>()
                                            .add(RemoveItemEvent(index)),
                                        child: const Icon(Icons.delete, color: Colors.red),
                                      ),
                                    )
                                  else
                                    const SizedBox(width: 30),
                                ],
                              ),
                            );
                          }),

                          // Add row button
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () => context.read<PaymentBloc>().add(AddItemEvent()),
                              child: Container(
                                width: 65,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: _addButtonBg,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Add",
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: _addButtonFg,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.add_circle_outline, color: _addButtonFg, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          Divider(thickness: 0.5, color: Colors.grey, height: 30),

                          // FIX: enabled logic was inverted.
                          // Lock the field when a value is pre-filled (not empty).
                          CommonTextField(
                            label: 'GST',
                            hint: 'GST',
                            // Editable only when no server value was provided
                            enabled: gstController.text.isEmpty,
                            controller: gstController,
                          ),

                          Divider(thickness: 0.5, color: Colors.grey),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: secondaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "₹ ${state.total.toStringAsFixed(2)}",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // ── PAYMENT METHOD ────────────────────────────────────
                // FIX: This card is now a proper sibling, not nested inside
                // Amount Breakdown.
                _card(
                  "Select Payment Method",
                  Column(
                    children: [
                      _paymentTile("cash", "Cash", "Collect cash from customer"),
                      _paymentTile("online", "Online", "Customer pays online"),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── IMPORTANT NOTICE ──────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _importantBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _importantBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0, top: 3.0),
                        child: CommonImageLoader(imageSource: icWarning, height: 22, width: 22),
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: "Important:\n",
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _addButtonFg,
                                  height: 1.8,
                                ),
                              ),
                              TextSpan(
                                text:
                                "Ensure you have collected the full payment amount before confirming. Once confirmed, this action cannot be undone.",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: _addButtonFg,
                                  height: 1.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ── SUBMIT BUTTON ─────────────────────────────────────
                BlocBuilder<PaymentBloc, PaymentState>(
                  builder: (context, state) {
                    return primaryButton(
                      isLoading: state.loading,
                          () {
                        final hasInvalidRow = state.items.any(
                              (item) =>
                          (item.title.trim().isEmpty && item.value.trim().isNotEmpty) ||
                              (item.title.trim().isNotEmpty && item.value.trim().isEmpty),
                        );

                        final hasValidRow = state.items.any(
                              (item) =>
                          item.title.trim().isNotEmpty && item.value.trim().isNotEmpty,
                        );

                        if (!hasValidRow) {
                          showOverlayMessage('Please add at least one amount breakdown');
                          return;
                        }
                        if (hasInvalidRow) {
                          showOverlayMessage(
                              'Please complete or remove incomplete amount breakdown');
                          return;
                        }

                        final filledItems = state.items
                            .where((e) =>
                        e.title.trim().isNotEmpty || e.value.trim().isNotEmpty)
                            .toList();

                        context.read<PaymentBloc>().add(
                          CreateInvoice(
                            bookingId: widget.bookingData.bookingId ?? "",
                            paymentType: state.paymentMethod,
                            items: filledItems.map((e) => e.toJson()).toList(),
                          ),
                        );
                      },
                      label: 'Make a Payment',
                      icon: icMakePayment,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────

  Widget _card(String title, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  /// Reusable label/value row for the customer details card.
  Widget _detailRow(
      String label,
      String value, {
        TextAlign valueAlign = TextAlign.start,
        int valueFlex = 1,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyMedium.copyWith(color: textSecondary)),
        const Spacer(),
        Flexible(
          flex: valueFlex,
          child: Text(value, style: AppTextStyles.bodyMedium, textAlign: valueAlign),
        ),
      ],
    );
  }

  Widget _paymentTile(String type, String title, String subTitle) {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        final bool selected = state.paymentMethod == type;
        return InkWell(
          onTap: () =>
              context.read<PaymentBloc>().add(SelectPaymentMethodEvent(type)),
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0.5,
            color: selected ? const Color(0XFFF0FDF4) : Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Row(
                children: [
                  _buildPaymentIcon(type, selected),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: AppTextStyles.bodyLarge
                                .copyWith(fontWeight: FontWeight.w500)),
                        Text(subTitle,
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: textSecondary)),
                      ],
                    ),
                  ),
                  if (selected) CommonImageLoader(imageSource: icCheckMark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentIcon(String type, bool selected) {
    final String icon = switch (type) {
      "cash" => icWallet,
      "upi" => icMobile,
      _ => icCard,
    };
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? const Color(0XFFF0FDF4) : const Color(0XFFF3F4F6),
      ),
      padding: const EdgeInsets.all(12),
      child: CommonImageLoader(
        imageSource: icon,
        color: selected ? Colors.green : Colors.grey,
      ),
    );
  }

  // ── RAZORPAY HANDLERS ────────────────────────────────────────────────────
  // TODO: Dispatch BLoC events here instead of only printing.

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (kDebugMode) print("Payment Success: ${response.paymentId}");
    // context.read<PaymentBloc>().add(RazorpaySuccessEvent(response.paymentId));
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (kDebugMode) print("Payment Error: ${response.message}");
    // context.read<PaymentBloc>().add(RazorpayErrorEvent(response.message));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (kDebugMode) print("Wallet: ${response.walletName}");
  }
}