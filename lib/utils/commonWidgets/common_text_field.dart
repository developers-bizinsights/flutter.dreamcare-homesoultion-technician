import 'package:flutter/material.dart';
import '../AppTextStyles.dart';
import '../common_image_loader.dart';
import '../constants.dart';

class CommonTextField extends StatefulWidget {
  const CommonTextField({
    super.key,
    this.initialValue= "",
    this.label = "",
    required this.hint,
    this.maxLines = 1,
    this.minLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.isRequired = false,
    this.obscureText = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.validator,
    this.onChanged,
  });

  final String initialValue;
  final String label;
  final String hint;
  final int maxLines;
  final int minLines;
  final int? maxLength;
  final String? prefixIcon;
  final bool isRequired;
  final bool obscureText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool enabled;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;

  @override
  State<CommonTextField> createState() => _CommonTextFieldState();
}

class _CommonTextFieldState extends State<CommonTextField> {
  late bool _isObscure;

  @override
  void initState() {
    super.initState();
    _isObscure = widget.obscureText;
    if(widget.initialValue.isNotEmpty){
      widget.controller?.text = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Row(
            children: [
              Text(
                widget.label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              if (widget.isRequired)
                Text(
                  "*",
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 6),
        ],

        TextFormField(
          controller: widget.controller,
          maxLength: widget.maxLength,
          maxLines: widget.maxLines,
          obscureText: _isObscure,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          enabled: widget.enabled,
          autovalidateMode: AutovalidateMode.disabled,
          onChanged: widget.onChanged,

          style: AppTextStyles.bodyMedium.copyWith(
            color: Colors.black, // force text color
          ),

          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            counterText: "",
            hintText: widget.hint,
            hintStyle: AppTextStyles.bodySmall.copyWith(
              color: Colors.grey.shade600,
            ),
            prefixIcon:
                (widget.prefixIcon != null && widget.prefixIcon!.isNotEmpty)
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: CommonImageLoader(
                      imageSource: widget.prefixIcon!,
                      width: 16,
                      height: 16,
                      color: Colors.grey.shade500,
                    ),
                  )
                : null,

            ///  Password Toggle
            suffixIcon: widget.obscureText
                ? InkWell(
                    onTap: () {
                      setState(() {
                        _isObscure = !_isObscure;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12.0,
                        horizontal: 20.0,
                      ),
                      child: CommonImageLoader(
                        imageSource: _isObscure ?   icEyeOff:icEye,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : null,

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: borderColor, width: 1),
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: borderColor),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: enableBorderColor),
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
