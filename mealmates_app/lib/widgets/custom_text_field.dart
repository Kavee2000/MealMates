import 'package:flutter/material.dart';
import '../config/enhanced_theme.dart';
import 'responsive_wrapper.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final VoidCallback? onSuffixIconPressed;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool isResponsive;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onSuffixIconPressed,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.isResponsive = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    // Get responsive dimensions
    final responsiveFontSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveFontSize(context, 16.0)
        : 16.0;

    final responsiveLabelFontSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveFontSize(context, 16.0)
        : 16.0;

    final responsiveHintFontSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveFontSize(context, 14.0)
        : 14.0;

    final responsiveBorderRadius = widget.isResponsive
        ? EnhancedTheme.getResponsiveBorderRadius(context, 12.0)
        : 12.0;

    final responsiveIconSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveIconSize(context, 24.0)
        : 24.0;

    final responsivePadding = widget.isResponsive
        ? ResponsiveWrapper.getResponsiveSpacing(context, baseSpacing: 16.0)
        : 16.0;

    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      style: TextStyle(fontSize: responsiveFontSize, color: Colors.black87),
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: Colors.grey[600],
                size: responsiveIconSize,
              )
            : null,
        suffixIcon: _buildSuffixIcon(responsiveIconSize),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: widget.enabled ? Colors.white : Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsivePadding,
          vertical: responsivePadding,
        ),
        labelStyle: TextStyle(
          color: Colors.grey[600],
          fontSize: responsiveLabelFontSize,
        ),
        hintStyle: TextStyle(
          color: Colors.grey[400],
          fontSize: responsiveHintFontSize,
        ),
        // Ensure proper touch target size
        isDense: false,
      ),
    );
  }

  Widget? _buildSuffixIcon(double iconSize) {
    if (widget.obscureText) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility : Icons.visibility_off,
          color: Colors.grey[600],
          size: iconSize,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }

    if (widget.suffixIcon != null) {
      return IconButton(
        icon: Icon(widget.suffixIcon, color: Colors.grey[600], size: iconSize),
        onPressed: widget.onSuffixIconPressed,
      );
    }

    return null;
  }
}
