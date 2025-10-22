import 'package:flutter/material.dart';

/// Reusable profile picture widget component
///
/// This widget displays a user's profile picture with proper loading,
/// error handling, and fallback to default avatar.
class ProfilePictureWidget extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool showBorder;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final Widget? overlayWidget;
  final IconData fallbackIcon;
  final double? fallbackIconSize;

  const ProfilePictureWidget({
    super.key,
    this.imageUrl,
    this.radius = 25.0,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2.0,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  });

  /// Small profile picture (radius: 20)
  const ProfilePictureWidget.small({
    super.key,
    this.imageUrl,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 1.5,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  }) : radius = 20.0;

  /// Medium profile picture (radius: 30)
  const ProfilePictureWidget.medium({
    super.key,
    this.imageUrl,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2.0,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  }) : radius = 30.0;

  /// Large profile picture (radius: 50)
  const ProfilePictureWidget.large({
    super.key,
    this.imageUrl,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 3.0,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  }) : radius = 50.0;

  /// Extra large profile picture (radius: 75)
  const ProfilePictureWidget.extraLarge({
    super.key,
    this.imageUrl,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 4.0,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  }) : radius = 75.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.surface;
    final effectiveIconColor =
        iconColor ?? theme.colorScheme.onSurface.withOpacity(0.6);
    final effectiveBorderColor = borderColor ?? theme.colorScheme.primary;
    final effectiveFallbackIconSize = fallbackIconSize ?? radius * 0.8;

    Widget avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: effectiveBackgroundColor,
      backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
          ? NetworkImage(imageUrl!)
          : null,
      child: imageUrl == null || imageUrl!.isEmpty
          ? Icon(
              fallbackIcon,
              size: effectiveFallbackIconSize,
              color: effectiveIconColor,
            )
          : null,
      onBackgroundImageError: (exception, stackTrace) {
        // Handle image loading error
      },
    );

    // Add border if requested
    if (showBorder) {
      avatarWidget = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: effectiveBorderColor, width: borderWidth),
        ),
        child: avatarWidget,
      );
    }

    // Add overlay widget (e.g., edit icon, online indicator)
    if (overlayWidget != null) {
      avatarWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          avatarWidget,
          Positioned.fill(child: overlayWidget!),
        ],
      );
    }

    // Add tap functionality
    if (onTap != null) {
      avatarWidget = GestureDetector(onTap: onTap, child: avatarWidget);
    }

    return avatarWidget;
  }
}

/// Profile picture with loading indicator
class ProfilePictureWithLoading extends StatefulWidget {
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool showBorder;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final Widget? overlayWidget;
  final IconData fallbackIcon;
  final double? fallbackIconSize;

  const ProfilePictureWithLoading({
    super.key,
    this.imageUrl,
    this.radius = 25.0,
    this.backgroundColor,
    this.iconColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2.0,
    this.onTap,
    this.overlayWidget,
    this.fallbackIcon = Icons.person,
    this.fallbackIconSize,
  });

  @override
  State<ProfilePictureWithLoading> createState() =>
      _ProfilePictureWithLoadingState();
}

class _ProfilePictureWithLoadingState extends State<ProfilePictureWithLoading> {
  bool _isLoading = false;
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        widget.backgroundColor ?? theme.colorScheme.surface;
    final effectiveIconColor =
        widget.iconColor ?? theme.colorScheme.onSurface.withOpacity(0.6);
    final effectiveBorderColor =
        widget.borderColor ?? theme.colorScheme.primary;
    final effectiveFallbackIconSize =
        widget.fallbackIconSize ?? widget.radius * 0.8;

    Widget avatarWidget;

    if (widget.imageUrl == null || widget.imageUrl!.isEmpty || _hasError) {
      // Show fallback icon
      avatarWidget = CircleAvatar(
        radius: widget.radius,
        backgroundColor: effectiveBackgroundColor,
        child: Icon(
          _hasError ? Icons.error : widget.fallbackIcon,
          size: effectiveFallbackIconSize,
          color: _hasError ? Colors.red : effectiveIconColor,
        ),
      );
    } else {
      // Show image with loading state
      avatarWidget = CircleAvatar(
        radius: widget.radius,
        backgroundColor: effectiveBackgroundColor,
        child: _isLoading
            ? SizedBox(
                width: widget.radius * 0.8,
                height: widget.radius * 0.8,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.primary,
                  ),
                ),
              )
            : ClipOval(
                child: Image.network(
                  widget.imageUrl!,
                  width: widget.radius * 2,
                  height: widget.radius * 2,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && _isLoading) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      });
                      return child;
                    }

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && !_isLoading) {
                        setState(() {
                          _isLoading = true;
                        });
                      }
                    });

                    return SizedBox(
                      width: widget.radius * 0.8,
                      height: widget.radius * 0.8,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.primary,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _hasError = true;
                          _isLoading = false;
                        });
                      }
                    });

                    return Icon(
                      Icons.error,
                      size: effectiveFallbackIconSize,
                      color: Colors.red,
                    );
                  },
                ),
              ),
      );
    }

    // Add border if requested
    if (widget.showBorder) {
      avatarWidget = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: effectiveBorderColor,
            width: widget.borderWidth,
          ),
        ),
        child: avatarWidget,
      );
    }

    // Add overlay widget (e.g., edit icon, online indicator)
    if (widget.overlayWidget != null) {
      avatarWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          avatarWidget,
          Positioned.fill(child: widget.overlayWidget!),
        ],
      );
    }

    // Add tap functionality
    if (widget.onTap != null) {
      avatarWidget = GestureDetector(onTap: widget.onTap, child: avatarWidget);
    }

    return avatarWidget;
  }
}

/// Profile picture with edit overlay
class EditableProfilePicture extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final VoidCallback onEditTap;
  final bool showBorder;
  final Color? borderColor;
  final Color? editButtonColor;
  final IconData editIcon;

  const EditableProfilePicture({
    super.key,
    this.imageUrl,
    this.radius = 50.0,
    required this.onEditTap,
    this.showBorder = true,
    this.borderColor,
    this.editButtonColor,
    this.editIcon = Icons.camera_alt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderColor = borderColor ?? theme.colorScheme.primary;
    final effectiveEditButtonColor =
        editButtonColor ?? theme.colorScheme.primary;

    return ProfilePictureWidget(
      imageUrl: imageUrl,
      radius: radius,
      showBorder: showBorder,
      borderColor: effectiveBorderColor,
      overlayWidget: Positioned(
        bottom: 0,
        right: 0,
        child: GestureDetector(
          onTap: onEditTap,
          child: Container(
            padding: EdgeInsets.all(radius * 0.15),
            decoration: BoxDecoration(
              color: effectiveEditButtonColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(editIcon, color: Colors.white, size: radius * 0.3),
          ),
        ),
      ),
    );
  }
}

/// Profile picture with online indicator
class ProfilePictureWithStatus extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final bool isOnline;
  final Color onlineColor;
  final Color offlineColor;
  final bool showBorder;
  final Color? borderColor;

  const ProfilePictureWithStatus({
    super.key,
    this.imageUrl,
    this.radius = 25.0,
    this.isOnline = false,
    this.onlineColor = Colors.green,
    this.offlineColor = Colors.grey,
    this.showBorder = false,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isOnline ? onlineColor : offlineColor;

    return ProfilePictureWidget(
      imageUrl: imageUrl,
      radius: radius,
      showBorder: showBorder,
      borderColor: borderColor,
      overlayWidget: Positioned(
        bottom: 0,
        right: 0,
        child: Container(
          width: radius * 0.4,
          height: radius * 0.4,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    );
  }
}
