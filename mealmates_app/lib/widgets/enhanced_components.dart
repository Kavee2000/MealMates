// ============================================================================
// ENHANCED UI COMPONENTS - PROFESSIONAL WIDGETS
// ============================================================================
// This file contains enhanced UI components that provide a professional
// and attractive look throughout the app while maintaining the green theme.
//
// KEY FEATURES:
// - Enhanced cards with gradients and shadows
// - Beautiful buttons with animations
// - Professional input fields
// - Attractive list items
// - Modern loading states
// - Enhanced navigation elements
// ============================================================================

import 'package:flutter/material.dart';
import '../config/enhanced_theme.dart';
import 'responsive_wrapper.dart';

// ===== ENHANCED CARD WIDGET =====
class EnhancedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final bool elevated;
  final bool gradient;
  final bool isResponsive;

  const EnhancedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.elevated = false,
    this.gradient = false,
    this.isResponsive = true,
  });

  @override
  Widget build(BuildContext context) {
    // Get responsive dimensions
    final responsivePadding = isResponsive
        ? (padding ?? EnhancedTheme.getResponsiveCardPadding(context))
        : (padding ?? const EdgeInsets.all(EnhancedTheme.spacingM));

    final responsiveMargin = isResponsive
        ? (margin ??
              EdgeInsets.all(
                ResponsiveWrapper.getResponsiveSpacing(
                  context,
                  baseSpacing: EnhancedTheme.spacingS,
                ),
              ))
        : (margin ?? const EdgeInsets.all(EnhancedTheme.spacingS));

    final responsiveBorderRadius = isResponsive
        ? (elevated
              ? EnhancedTheme.getResponsiveBorderRadius(
                  context,
                  EnhancedTheme.radiusXL,
                )
              : EnhancedTheme.getResponsiveBorderRadius(
                  context,
                  EnhancedTheme.radiusL,
                ))
        : (elevated ? EnhancedTheme.radiusXL : EnhancedTheme.radiusL);

    return Container(
      margin: responsiveMargin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(responsiveBorderRadius),
          child: Container(
            padding: responsivePadding,
            decoration: elevated
                ? EnhancedTheme.elevatedCardDecoration.copyWith(
                    borderRadius: BorderRadius.circular(responsiveBorderRadius),
                  )
                : gradient
                ? EnhancedTheme.gradientCardDecoration.copyWith(
                    borderRadius: BorderRadius.circular(responsiveBorderRadius),
                  )
                : EnhancedTheme.cardDecoration.copyWith(
                    borderRadius: BorderRadius.circular(responsiveBorderRadius),
                  ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ===== ENHANCED BUTTON WIDGET =====
class EnhancedButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EnhancedButtonStyle style;
  final bool isLoading;
  final double? width;
  final bool isResponsive;

  const EnhancedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.style = EnhancedButtonStyle.primary,
    this.isLoading = false,
    this.width,
    this.isResponsive = true,
  });

  @override
  State<EnhancedButton> createState() => _EnhancedButtonState();
}

class _EnhancedButtonState extends State<EnhancedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: EnhancedTheme.fastAnimation,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get responsive dimensions
    final responsiveHeight = widget.isResponsive
        ? EnhancedTheme.getResponsiveButtonHeight(context)
        : 50.0;

    final responsiveBorderRadius = widget.isResponsive
        ? EnhancedTheme.getResponsiveBorderRadius(
            context,
            EnhancedTheme.radiusM,
          )
        : EnhancedTheme.radiusM;

    final responsiveIconSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveIconSize(context, 20.0)
        : 20.0;

    final responsiveFontSize = widget.isResponsive
        ? EnhancedTheme.getResponsiveFontSize(context, 16.0)
        : 16.0;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.width,
            height: responsiveHeight,
            child: widget.style == EnhancedButtonStyle.gradient
                ? Container(
                    decoration: BoxDecoration(
                      gradient: EnhancedTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(
                        responsiveBorderRadius,
                      ),
                      boxShadow: EnhancedTheme.greenShadow,
                    ),
                    child: ElevatedButton(
                      onPressed: widget.isLoading ? null : widget.onPressed,
                      style: EnhancedTheme.gradientButtonStyle.copyWith(
                        minimumSize: MaterialStateProperty.all(
                          Size(0, responsiveHeight),
                        ),
                      ),
                      child: _buildButtonContent(
                        responsiveIconSize,
                        responsiveFontSize,
                      ),
                    ),
                  )
                : ElevatedButton(
                    onPressed: widget.isLoading
                        ? null
                        : () {
                            _controller.forward().then((_) {
                              _controller.reverse();
                            });
                            widget.onPressed?.call();
                          },
                    style: _getButtonStyle().copyWith(
                      minimumSize: MaterialStateProperty.all(
                        Size(0, responsiveHeight),
                      ),
                    ),
                    child: _buildButtonContent(
                      responsiveIconSize,
                      responsiveFontSize,
                    ),
                  ),
          ),
        );
      },
    );
  }

  ButtonStyle _getButtonStyle() {
    switch (widget.style) {
      case EnhancedButtonStyle.primary:
        return EnhancedTheme.primaryButtonStyle;
      case EnhancedButtonStyle.outline:
        return EnhancedTheme.outlineButtonStyle;
      case EnhancedButtonStyle.soft:
        return EnhancedTheme.softButtonStyle;
      case EnhancedButtonStyle.gradient:
        return EnhancedTheme.gradientButtonStyle;
    }
  }

  Widget _buildButtonContent(double iconSize, double fontSize) {
    if (widget.isLoading) {
      return SizedBox(
        height: iconSize,
        width: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: iconSize),
          SizedBox(
            width: ResponsiveWrapper.getResponsiveSpacing(
              context,
              baseSpacing: EnhancedTheme.spacingS,
            ),
          ),
          Text(widget.text, style: TextStyle(fontSize: fontSize)),
        ],
      );
    }

    return Text(widget.text, style: TextStyle(fontSize: fontSize));
  }
}

enum EnhancedButtonStyle { primary, outline, soft, gradient }

// ===== ENHANCED INPUT FIELD WIDGET =====
class EnhancedTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextEditingController? controller;
  final int? maxLines;

  const EnhancedTextField({
    super.key,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.controller,
    this.maxLines = 1,
  });

  @override
  State<EnhancedTextField> createState() => _EnhancedTextFieldState();
}

class _EnhancedTextFieldState extends State<EnhancedTextField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: EnhancedTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: EnhancedTheme.darkGray,
            ),
          ),
          const SizedBox(height: EnhancedTheme.spacingS),
        ],
        Focus(
          onFocusChange: (hasFocus) {
            setState(() {
              _isFocused = hasFocus;
            });
          },
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            onChanged: widget.onChanged,
            maxLines: widget.maxLines,
            style: EnhancedTheme.bodyLarge,
            decoration: EnhancedTheme.inputDecoration.copyWith(
              hintText: widget.hint,
              hintStyle: EnhancedTheme.bodyMedium.copyWith(
                color: EnhancedTheme.mediumGray,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      color: _isFocused
                          ? EnhancedTheme.primaryGreen
                          : EnhancedTheme.mediumGray,
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? Icon(
                      widget.suffixIcon,
                      color: _isFocused
                          ? EnhancedTheme.primaryGreen
                          : EnhancedTheme.mediumGray,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

// ===== ENHANCED LIST ITEM WIDGET =====
class EnhancedListItem extends StatelessWidget {
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const EnhancedListItem({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(EnhancedTheme.radiusM),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: EnhancedTheme.spacingM,
                horizontal: EnhancedTheme.spacingM,
              ),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: EnhancedTheme.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        if (subtitle != null) ...[
                          const SizedBox(height: EnhancedTheme.spacingXS),
                          subtitle!,
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: EnhancedTheme.spacingM),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider) EnhancedTheme.getDivider(),
      ],
    );
  }
}

// ===== ENHANCED LOADING WIDGET =====
class EnhancedLoading extends StatelessWidget {
  final String? message;
  final Color? color;

  const EnhancedLoading({super.key, this.message, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EnhancedTheme.getLoadingIndicator(color: color),
          if (message != null) ...[
            const SizedBox(height: EnhancedTheme.spacingM),
            Text(
              message!,
              style: EnhancedTheme.bodyMedium.copyWith(
                color: EnhancedTheme.mediumGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ===== ENHANCED CHIP WIDGET =====
class EnhancedChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;
  final bool selected;

  const EnhancedChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? EnhancedTheme.primaryGreen;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: EnhancedTheme.spacingM,
            vertical: EnhancedTheme.spacingS,
          ),
          decoration: BoxDecoration(
            color: selected
                ? chipColor.withOpacity(0.2)
                : chipColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? chipColor : chipColor.withOpacity(0.3),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? chipColor : chipColor.withOpacity(0.7),
                ),
                const SizedBox(width: EnhancedTheme.spacingXS),
              ],
              Text(
                label,
                style: EnhancedTheme.bodySmall.copyWith(
                  color: selected ? chipColor : chipColor.withOpacity(0.8),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== ENHANCED BADGE WIDGET =====
class EnhancedBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final double? size;

  const EnhancedBadge({super.key, required this.text, this.color, this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size != null ? size! * 0.5 : EnhancedTheme.spacingS,
        vertical: size != null ? size! * 0.25 : EnhancedTheme.spacingXS,
      ),
      decoration: EnhancedTheme.badgeDecoration.copyWith(
        color: color ?? EnhancedTheme.primaryGreen,
      ),
      child: Text(
        text,
        style: EnhancedTheme.bodySmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: size != null ? size! * 0.6 : 10,
        ),
      ),
    );
  }
}

// ===== ENHANCED SECTION HEADER =====
class EnhancedSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final IconData? icon;

  const EnhancedSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EnhancedTheme.spacingM),
      child: Row(
        children: [
          if (icon != null) ...[
            EnhancedTheme.getIconContainer(icon!),
            const SizedBox(width: EnhancedTheme.spacingM),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EnhancedTheme.heading3),
                if (subtitle != null) ...[
                  const SizedBox(height: EnhancedTheme.spacingXS),
                  Text(
                    subtitle!,
                    style: EnhancedTheme.bodyMedium.copyWith(
                      color: EnhancedTheme.mediumGray,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
