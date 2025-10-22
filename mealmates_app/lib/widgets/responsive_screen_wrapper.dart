import 'package:flutter/material.dart';
import '../utils/enhanced_responsive.dart';

/// Comprehensive responsive screen wrapper
/// Provides consistent responsive behavior across all screens
class ResponsiveScreenWrapper extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final bool useSafeArea;
  final bool scrollable;
  final ScrollController? scrollController;
  final String? backgroundImage;
  final Color? backgroundColor;
  final Gradient? gradient;
  final bool showAppBar;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool resizeToAvoidBottomInset;

  const ResponsiveScreenWrapper({
    super.key,
    required this.child,
    this.padding,
    this.useSafeArea = true,
    this.scrollable = false,
    this.scrollController,
    this.backgroundImage,
    this.backgroundColor,
    this.gradient,
    this.showAppBar = false,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showAppBar ? appBar : null,
      body: Container(
        decoration: BoxDecoration(
          image: backgroundImage != null
              ? DecorationImage(
                  image: AssetImage(backgroundImage!),
                  fit: BoxFit.cover,
                )
              : null,
          gradient: gradient,
        ),
        child: useSafeArea
            ? SafeArea(child: _buildContent(context))
            : _buildContent(context),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }

  Widget _buildContent(BuildContext context) {
    final responsivePadding =
        padding ??
        EnhancedResponsive.getPadding(
          context,
          base: const EdgeInsets.all(16.0),
          xs: const EdgeInsets.all(12.0),
          sm: const EdgeInsets.all(14.0),
          md: const EdgeInsets.all(20.0),
          lg: const EdgeInsets.all(24.0),
          onePlusNordCE2: const EdgeInsets.all(18.0),
        );

    if (scrollable) {
      return SingleChildScrollView(
        controller: scrollController,
        padding: responsivePadding,
        child: child,
      );
    }

    return Padding(padding: responsivePadding, child: child);
  }
}

/// Responsive container with consistent spacing and sizing
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final Color? color;
  final Decoration? decoration;
  final BoxConstraints? constraints;
  final Alignment? alignment;
  final Clip? clipBehavior;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.color,
    this.decoration,
    this.constraints,
    this.alignment,
    this.clipBehavior,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width != null
          ? EnhancedResponsive.getWidth(
              context,
              base: width!,
              xs: width! * 0.8,
              sm: width! * 0.9,
              md: width! * 1.1,
              lg: width! * 1.2,
              onePlusNordCE2: width! * 1.05,
            )
          : null,
      height: height != null
          ? EnhancedResponsive.getHeight(
              context,
              base: height!,
              xs: height! * 0.8,
              sm: height! * 0.9,
              md: height! * 1.1,
              lg: height! * 1.2,
              onePlusNordCE2: height! * 1.05,
            )
          : null,
      padding: padding != null
          ? EnhancedResponsive.getPadding(
              context,
              base: padding!,
              xs: EdgeInsets.only(
                left: padding!.left * 0.8,
                top: padding!.top * 0.8,
                right: padding!.right * 0.8,
                bottom: padding!.bottom * 0.8,
              ),
              sm: EdgeInsets.only(
                left: padding!.left * 0.9,
                top: padding!.top * 0.9,
                right: padding!.right * 0.9,
                bottom: padding!.bottom * 0.9,
              ),
              md: EdgeInsets.only(
                left: padding!.left * 1.1,
                top: padding!.top * 1.1,
                right: padding!.right * 1.1,
                bottom: padding!.bottom * 1.1,
              ),
              lg: EdgeInsets.only(
                left: padding!.left * 1.2,
                top: padding!.top * 1.2,
                right: padding!.right * 1.2,
                bottom: padding!.bottom * 1.2,
              ),
              onePlusNordCE2: EdgeInsets.only(
                left: padding!.left * 1.05,
                top: padding!.top * 1.05,
                right: padding!.right * 1.05,
                bottom: padding!.bottom * 1.05,
              ),
            )
          : null,
      margin: margin != null
          ? EnhancedResponsive.getMargin(
              context,
              base: margin!,
              xs: EdgeInsets.only(
                left: margin!.left * 0.8,
                top: margin!.top * 0.8,
                right: margin!.right * 0.8,
                bottom: margin!.bottom * 0.8,
              ),
              sm: EdgeInsets.only(
                left: margin!.left * 0.9,
                top: margin!.top * 0.9,
                right: margin!.right * 0.9,
                bottom: margin!.bottom * 0.9,
              ),
              md: EdgeInsets.only(
                left: margin!.left * 1.1,
                top: margin!.top * 1.1,
                right: margin!.right * 1.1,
                bottom: margin!.bottom * 1.1,
              ),
              lg: EdgeInsets.only(
                left: margin!.left * 1.2,
                top: margin!.top * 1.2,
                right: margin!.right * 1.2,
                bottom: margin!.bottom * 1.2,
              ),
              onePlusNordCE2: EdgeInsets.only(
                left: margin!.left * 1.05,
                top: margin!.top * 1.05,
                right: margin!.right * 1.05,
                bottom: margin!.bottom * 1.05,
              ),
            )
          : null,
      color: color,
      decoration: decoration,
      constraints: constraints,
      alignment: alignment,
      clipBehavior: clipBehavior ?? Clip.none,
      child: child,
    );
  }
}

/// Responsive text widget with automatic font sizing
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? textScaleFactor;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textScaleFactor,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? const TextStyle();
    final responsiveFontSize = baseStyle.fontSize != null
        ? EnhancedResponsive.getFontSize(
            context,
            base: baseStyle.fontSize!,
            xs: baseStyle.fontSize! * 0.9,
            sm: baseStyle.fontSize! * 0.95,
            md: baseStyle.fontSize! * 1.05,
            lg: baseStyle.fontSize! * 1.1,
            onePlusNordCE2: baseStyle.fontSize! * 1.02,
          )
        : null;

    return Text(
      text,
      style: baseStyle.copyWith(fontSize: responsiveFontSize),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textScaleFactor: textScaleFactor,
    );
  }
}

/// Responsive button with automatic sizing
class ResponsiveButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final bool autofocus;
  final Clip clipBehavior;

  const ResponsiveButton({
    super.key,
    required this.child,
    this.onPressed,
    this.style,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight = EnhancedResponsive.getButtonHeight(context);
    final borderRadius = EnhancedResponsive.getBorderRadius(
      context,
      base: 8.0,
      xs: 6.0,
      sm: 7.0,
      md: 10.0,
      lg: 12.0,
      onePlusNordCE2: 9.0,
    );

    return SizedBox(
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style:
            style?.copyWith(
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
            ) ??
            ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
        autofocus: autofocus,
        clipBehavior: clipBehavior,
        child: child,
      ),
    );
  }
}

/// Responsive spacing widget
class ResponsiveSpacing extends StatelessWidget {
  final double base;
  final Axis direction;
  final Widget? child;

  const ResponsiveSpacing({
    super.key,
    required this.base,
    this.direction = Axis.vertical,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = EnhancedResponsive.getSpacing(
      context,
      base: base,
      xs: base * 0.8,
      sm: base * 0.9,
      md: base * 1.1,
      lg: base * 1.2,
      onePlusNordCE2: base * 1.05,
    );

    if (child != null) {
      return direction == Axis.vertical
          ? Column(
              children: [
                SizedBox(height: spacing),
                child!,
              ],
            )
          : Row(
              children: [
                SizedBox(width: spacing),
                child!,
              ],
            );
    }

    return direction == Axis.vertical
        ? SizedBox(height: spacing)
        : SizedBox(width: spacing);
  }
}

/// Responsive grid view
class ResponsiveGridView extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final EdgeInsets? padding;
  final ScrollController? controller;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const ResponsiveGridView({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.padding,
    this.controller,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    final columnCount = EnhancedResponsive.getColumnCount(context);
    final responsiveSpacing = EnhancedResponsive.getSpacing(
      context,
      base: spacing,
      xs: spacing * 0.8,
      sm: spacing * 0.9,
      md: spacing * 1.1,
      lg: spacing * 1.2,
      onePlusNordCE2: spacing * 1.05,
    );
    final responsiveRunSpacing = EnhancedResponsive.getSpacing(
      context,
      base: runSpacing,
      xs: runSpacing * 0.8,
      sm: runSpacing * 0.9,
      md: runSpacing * 1.1,
      lg: runSpacing * 1.2,
      onePlusNordCE2: runSpacing * 1.05,
    );

    return GridView.builder(
      controller: controller,
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        crossAxisSpacing: responsiveSpacing,
        mainAxisSpacing: responsiveRunSpacing,
        childAspectRatio: 1.0,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// Responsive list view
class ResponsiveListView extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final EdgeInsets? padding;
  final ScrollController? controller;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final Axis scrollDirection;

  const ResponsiveListView({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.padding,
    this.controller,
    this.shrinkWrap = false,
    this.physics,
    this.scrollDirection = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveSpacing = EnhancedResponsive.getSpacing(
      context,
      base: spacing,
      xs: spacing * 0.8,
      sm: spacing * 0.9,
      md: spacing * 1.1,
      lg: spacing * 1.2,
      onePlusNordCE2: spacing * 1.05,
    );

    final spacedChildren = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);
      if (i < children.length - 1) {
        spacedChildren.add(
          scrollDirection == Axis.vertical
              ? SizedBox(height: responsiveSpacing)
              : SizedBox(width: responsiveSpacing),
        );
      }
    }

    return ListView(
      controller: controller,
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      scrollDirection: scrollDirection,
      children: spacedChildren,
    );
  }
}
