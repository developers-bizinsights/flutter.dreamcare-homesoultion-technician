import 'package:flutter/material.dart';
import '../core/navigation_service/navigation_service.dart';
import 'AppTextStyles.dart';
import 'common_image_loader.dart';
import 'constants.dart';

AppBar appBar(BuildContext context, String title) {
  return AppBar(
    backgroundColor: scaffoldBg,
    elevation: 0,
    titleSpacing: 0,
    leadingWidth: 70,
    leading: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(10),
        child: Center(
          child: Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: secondaryBlueLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: secondaryBlue,
              ),
            ),
          ),
        ),
      ),
    ),
    title: Text(title, style: AppTextStyles.h3.copyWith(color: textPrimary)),
  );
}

Widget section(String title, List<Widget> children) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borderColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

Widget row(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(value, style: AppTextStyles.bodyMedium),
      ],
    ),
  );
}

Widget priceRow(String label, String value, {bool highlight = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      Text(
        value,
        style: TextStyle(
          color: highlight ? primaryColor : textPrimary,
          fontWeight: highlight ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    ],
  );
}

Widget textField(String hint) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}


OverlayEntry? _overlayEntry;

void showOverlayMessage(String message, {bool isError = false}) {
  final overlayState = NavigationService.navigatorKey.currentState;

  if (overlayState == null) return;

  _overlayEntry?.remove();

  _overlayEntry = OverlayEntry(
    builder: (context) {
      final mediaQuery = MediaQuery.of(context);

      return Positioned(
        left: 20,
        right: 20,
        bottom: mediaQuery.viewInsets.bottom + 30,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isError ? Colors.red.shade600 : Colors.black87,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    },
  );

  overlayState.overlay?.insert(_overlayEntry!);

  Future.delayed(const Duration(seconds: 3), () {
    _overlayEntry?.remove();
    _overlayEntry = null;
  });
}


OverlayEntry? _loaderOverlay;

void showOverlayLoader() {
  final overlayState = NavigationService.navigatorKey.currentState;

  if (overlayState == null) return;

  if (_loaderOverlay != null) return; // prevent multiple loaders

  _loaderOverlay = OverlayEntry(
    builder: (context) {
      return Material(
        color: Colors.black.withAlpha(75),
        child: const Center(
          child: SizedBox(
            height: 30,
            width: 30,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: Colors.white,
            ),
          ),
        ),
      );
    },
  );

  overlayState.overlay?.insert(_loaderOverlay!);
}

void hideOverlayLoader() {
  _loaderOverlay?.remove();
  _loaderOverlay = null;
}