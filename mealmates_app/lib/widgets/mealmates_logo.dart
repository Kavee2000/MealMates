import 'package:flutter/material.dart';

/// MealMates logo widget
/// A custom logo component that can be used throughout the app
class MealMatesLogo extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;
  final bool showText;
  final TextStyle? textStyle;

  const MealMatesLogo({
    super.key,
    this.size = 100.0,
    this.primaryColor,
    this.secondaryColor,
    this.showText = true,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final primary = primaryColor ?? const Color(0xFF2E7D32); // Dark Green
    final secondary = secondaryColor ?? const Color(0xFF4CAF50); // Light Green

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo Icon
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primary, secondary],
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Plate/Circle background
              Container(
                width: size * 0.8,
                height: size * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              // Food items
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top food item (rice/grains)
                  Container(
                    width: size * 0.3,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Middle food item (vegetables)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: size * 0.1,
                        height: size * 0.08,
                        decoration: BoxDecoration(
                          color: secondary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Container(
                        width: size * 0.1,
                        height: size * 0.08,
                        decoration: BoxDecoration(
                          color: secondary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Bottom food item (protein)
                  Container(
                    width: size * 0.25,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              // Heart icon overlay
              Positioned(
                top: size * 0.15,
                right: size * 0.15,
                child: Icon(
                  Icons.favorite,
                  color: secondary,
                  size: size * 0.15,
                ),
              ),
            ],
          ),
        ),

        if (showText) ...[
          const SizedBox(height: 12),
          // App Name
          Text(
            'MealMates',
            style:
                textStyle ??
                TextStyle(
                  fontSize: size * 0.25,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  letterSpacing: 1.2,
                ),
          ),
          // Tagline
          Text(
            'Share Food, Share Love',
            style: TextStyle(
              fontSize: size * 0.12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact version of the logo for smaller spaces
class MealMatesLogoCompact extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;

  const MealMatesLogoCompact({
    super.key,
    this.size = 40.0,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final primary = primaryColor ?? const Color(0xFF2E7D32); // Dark Green
    final secondary = secondaryColor ?? const Color(0xFF4CAF50); // Light Green

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Plate background
          Container(
            width: size * 0.8,
            height: size * 0.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          // Food items
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: size * 0.3,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: size * 0.1,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: secondary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  const SizedBox(width: 1),
                  Container(
                    width: size * 0.1,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: secondary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Container(
                width: size * 0.25,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          // Heart icon
          Positioned(
            top: size * 0.15,
            right: size * 0.15,
            child: Icon(Icons.favorite, color: secondary, size: size * 0.15),
          ),
        ],
      ),
    );
  }
}
