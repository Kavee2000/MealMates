// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../config/colors.dart';

class ImageWidgets {
  /// Profile Image Widget
  static Widget profileImage({
    required String imageUrl,
    double radius = 50,
    bool showBorder = true,
    Color? borderColor,
    Widget? placeholder,
    Widget? errorWidget,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: showBorder
            ? BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (borderColor ?? AppColors.primaryColor) as Color,
                  width: 2,
                ),
              )
            : null,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: Colors.grey[200]!,
          backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
          child: imageUrl.isEmpty
              ? (placeholder ??
                    Icon(
                      Icons.person,
                      size: radius * 0.6,
                      color: Colors.grey[600]!,
                    ))
              : null,
        ),
      ),
    );
  }

  /// Editable Profile Image Widget
  static Widget editableProfileImage({
    required String imageUrl,
    double radius = 50,
    bool showBorder = true,
    Color? borderColor,
    Widget? placeholder,
    VoidCallback? onEditTap,
    VoidCallback? onViewTap,
  }) {
    return Stack(
      children: [
        profileImage(
          imageUrl: imageUrl,
          radius: radius,
          showBorder: showBorder,
          borderColor: borderColor,
          placeholder: placeholder,
          onTap: onViewTap,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: onEditTap,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                Icons.camera_alt,
                size: radius * 0.3,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Donation Image Widget
  static Widget donationImage({
    required String imageUrl,
    double width = 200,
    double height = 150,
    double borderRadius = 12,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  width: width,
                  height: height,
                  fit: fit,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: width,
                      height: height,
                      color: Colors.grey[200]!,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return errorWidget ??
                        Container(
                          width: width,
                          height: height,
                          color: Colors.grey[200]!,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.grey[600]!,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Failed to load image',
                                style: TextStyle(
                                  color: Colors.grey[600]!,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                  },
                )
              : (placeholder ??
                    Container(
                      width: width,
                      height: height,
                      color: Colors.grey[200]!,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fastfood,
                            color: Colors.grey[600]!,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No image',
                            style: TextStyle(
                              color: Colors.grey[600]!,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )),
        ),
      ),
    );
  }

  /// Advertisement Image Widget
  static Widget advertisementImage({
    required String imageUrl,
    double width = 300,
    double height = 200,
    double borderRadius = 16,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  width: width,
                  height: height,
                  fit: fit,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: width,
                      height: height,
                      color: Colors.grey[200]!,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 3,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return errorWidget ??
                        Container(
                          width: width,
                          height: height,
                          color: Colors.grey[200]!,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.campaign,
                                color: Colors.grey[600]!,
                                size: 40,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ad image unavailable',
                                style: TextStyle(
                                  color: Colors.grey[600]!,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                  },
                )
              : (placeholder ??
                    Container(
                      width: width,
                      height: height,
                      color: Colors.grey[200]!,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.campaign,
                            color: Colors.grey[600]!,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No ad image',
                            style: TextStyle(
                              color: Colors.grey[600]!,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )),
        ),
      ),
    );
  }

  /// Image Picker Button
  static Widget imagePickerButton({
    required VoidCallback onTap,
    String? currentImageUrl,
    double size = 100,
    String title = 'Add Image',
    IconData icon = Icons.add_a_photo,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.grey[200]!,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[300]!,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: currentImageUrl != null && currentImageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  currentImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPickerContent(icon, title);
                  },
                ),
              )
            : _buildPickerContent(icon, title),
      ),
    );
  }

  static Widget _buildPickerContent(IconData icon, String title) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 32, color: Colors.grey[600]!),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey[600]!,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Image Gallery Widget
  static Widget imageGallery({
    required List<String> imageUrls,
    double height = 200,
    double borderRadius = 12,
    Function(int)? onImageTap,
    VoidCallback? onAddImage,
    bool showAddButton = false,
  }) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: imageUrls.length + (showAddButton ? 1 : 0),
        itemBuilder: (context, index) {
          if (showAddButton && index == imageUrls.length) {
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: imagePickerButton(
                onTap: onAddImage ?? () {},
                size: height,
                title: 'Add',
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                if (onImageTap != null) {
                  onImageTap(index);
                } else {
                  // ignore: non_constant_identifier_names
                  var ImageUtils;
                  ImageUtils.showImageViewer(
                    context,
                    imageUrls[index],
                    title: 'Image ${index + 1}',
                  );
                }
              },
              child: Container(
                width: height * 1.2,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius),
                  child: Image.network(
                    imageUrls[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200]!,
                        child: Icon(
                          Icons.error_outline,
                          color: Colors.grey[600]!,
                          size: 32,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Image Upload Progress Widget
  static Widget imageUploadProgress({
    required double progress,
    String message = 'Uploading image...',
  }) {
    var primaryColor = AppColors.primaryColor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor!),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).toInt()}%',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]!),
          ),
        ],
      ),
    );
  }

  /// Image Error Widget
  static Widget imageError({required String message, VoidCallback? onRetry}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50]!,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Colors.red[600]!, size: 32),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: Colors.red[700]!,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600]!,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Image Preview Widget
  static Widget imagePreview({
    required File imageFile,
    String? imagePath, // For web compatibility
    double width = 200,
    double height = 150,
    double borderRadius = 12,
    VoidCallback? onRemove,
  }) {
    return Stack(
      children: [
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: kIsWeb && imagePath != null
                ? Image.network(
                    imagePath,
                    width: width,
                    height: height,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: width,
                        height: height,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, color: Colors.grey),
                      );
                    },
                  )
                : Image.file(
                    imageFile,
                    width: width,
                    height: height,
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red[600]!,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
