import 'package:flutter/material.dart';

import 'AppTextStyles.dart';
import 'common_image_loader.dart';


Widget primaryButton(
    Function() onTap, {
      String label = 'Continue',
      bool isLoading = false,
      bool showIcon = true,
      String icon = "",
    }) {
  return SizedBox(
    width: double.infinity,
    height: 54,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD95D28),
        disabledBackgroundColor: const Color(0xFFD95D28).withOpacity(0.7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: isLoading ? null : onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: isLoading
            ? SizedBox(
          key: const ValueKey('loader'),
          height: 22,
          width: 22,
          child: const CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Row(
          key: const ValueKey('text'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            if(showIcon) icon.isNotEmpty
                ? CommonImageLoader(imageSource: icon)
                : const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    ),
  );
}

