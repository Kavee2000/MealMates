// ============================================================================
// IMPACT SQUARES WIDGET - REUSABLE IMPACT METRICS COMPONENT
// ============================================================================
// This widget provides a consistent, professional way to display impact
// statistics across the app. It supports different styles and layouts
// while maintaining a cohesive design language.
//
// KEY FEATURES:
// - Single row layout (maximum 2 rows for larger screens)
// - Multiple design styles (modern, gradient, glassmorphism, etc.)
// - Responsive design for all screen sizes
// - Consistent spacing and typography
// - Support for different color schemes
// - Animated counters and progress indicators
// ============================================================================

import 'package:flutter/material.dart';

enum ImpactSquareStyle {
  modern,
  gradient,
  glassmorphism,
  minimal,
  card,
  elevated,
}

class ImpactSquares extends StatelessWidget {
  final List<ImpactMetric> metrics;
  final ImpactSquareStyle style;
  final int maxItemsPerRow;
  final double spacing;
  final EdgeInsets padding;
  final String? title;
  final TextStyle? titleStyle;
  final bool showAnimation;
  final Duration animationDuration;

  const ImpactSquares({
    super.key,
    required this.metrics,
    this.style = ImpactSquareStyle.modern,
    this.maxItemsPerRow = 3,
    this.spacing = 12.0,
    this.padding = const EdgeInsets.all(16.0),
    this.title,
    this.titleStyle,
    this.showAnimation = true,
    this.animationDuration = const Duration(milliseconds: 800),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style:
                  titleStyle ??
                  const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 16),
          ],
          _buildMetricsGrid(),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    // Calculate rows needed
    final rows = (metrics.length / maxItemsPerRow).ceil();

    return Column(
      children: List.generate(rows, (rowIndex) {
        final startIndex = rowIndex * maxItemsPerRow;
        final endIndex = (startIndex + maxItemsPerRow).clamp(0, metrics.length);
        final rowMetrics = metrics.sublist(startIndex, endIndex);

        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex < rows - 1 ? spacing : 0),
          child: Row(
            children: rowMetrics.map((metric) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: rowMetrics.indexOf(metric) < rowMetrics.length - 1
                        ? spacing / 2
                        : 0,
                  ),
                  child: _buildImpactSquare(metric),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  Widget _buildImpactSquare(ImpactMetric metric) {
    switch (style) {
      case ImpactSquareStyle.modern:
        return _buildModernSquare(metric);
      case ImpactSquareStyle.gradient:
        return _buildGradientSquare(metric);
      case ImpactSquareStyle.glassmorphism:
        return _buildGlassmorphismSquare(metric);
      case ImpactSquareStyle.minimal:
        return _buildMinimalSquare(metric);
      case ImpactSquareStyle.card:
        return _buildCardSquare(metric);
      case ImpactSquareStyle.elevated:
        return _buildElevatedSquare(metric);
    }
  }

  Widget _buildModernSquare(ImpactMetric metric) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: metric.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: metric.color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(metric.icon, color: metric.color, size: 20),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientSquare(ImpactMetric metric) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            metric.color.withValues(alpha: 0.8),
            metric.color.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: metric.color.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(metric.icon, color: Colors.white, size: 20),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassmorphismSquare(ImpactMetric metric) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: metric.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(metric.icon, color: metric.color, size: 16),
            ),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 9,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMinimalSquare(ImpactMetric metric) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(metric.icon, color: metric.color, size: 18),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 9,
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSquare(ImpactMetric metric) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 100),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(metric.icon, color: metric.color, size: 20),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 9,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildElevatedSquare(ImpactMetric metric) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: metric.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(metric.icon, color: metric.color, size: 16),
            ),
            const SizedBox(height: 6),
            AnimatedCounter(
              value: metric.value,
              duration: animationDuration,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              metric.label,
              style: const TextStyle(
                fontSize: 8,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class ImpactMetric {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const ImpactMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    this.subtitle,
  });
}

class AnimatedCounter extends StatefulWidget {
  final String value;
  final Duration duration;
  final TextStyle style;

  const AnimatedCounter({
    super.key,
    required this.value,
    required this.duration,
    required this.style,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String _displayValue = '0';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(
      begin: 0,
      end: double.tryParse(widget.value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _animation.addListener(() {
      setState(() {
        if (widget.value.contains('%')) {
          _displayValue = '${_animation.value.round()}%';
        } else if (widget.value.contains('Rs.')) {
          _displayValue = 'Rs.${_animation.value.round()}';
        } else if (widget.value.contains('days')) {
          _displayValue = '${_animation.value.round()} days';
        } else {
          _displayValue = _animation.value.round().toString();
        }
      });
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(_displayValue, style: widget.style);
  }
}
