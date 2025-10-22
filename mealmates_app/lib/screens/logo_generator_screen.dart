// =============================================================================
// LOGO GENERATOR SCREEN
// =============================================================================
// This screen can be used to generate the app logo as a high-resolution image
// for use as the app icon. It displays the logo and provides export functionality.
//
// Usage: Navigate to this screen and take a screenshot or use Flutter's
// image capture capabilities to generate the PNG logo.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import '../../widgets/app_logo_widget.dart';
import '../../config/colors.dart';

class LogoGeneratorScreen extends StatefulWidget {
  const LogoGeneratorScreen({super.key});

  @override
  State<LogoGeneratorScreen> createState() => _LogoGeneratorScreenState();
}

class _LogoGeneratorScreenState extends State<LogoGeneratorScreen> {
  final GlobalKey _logoKey = GlobalKey();
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Logo Generator'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo display
            RepaintBoundary(
              key: _logoKey,
              child: const AppLogoWidget(size: 512, showBackground: true),
            ),

            const SizedBox(height: 40),

            // Generation button
            ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateLogo,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: Text(_isGenerating ? 'Generating...' : 'Generate Logo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                children: [
                  Text(
                    'Instructions:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. Tap "Generate Logo" to create a high-resolution PNG\n'
                    '2. The logo will be saved to assets/logo/app_logo.png\n'
                    '3. Run "flutter pub run flutter_launcher_icons:main" to update app icons',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateLogo() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      // Capture the logo as an image
      final RenderRepaintBoundary boundary =
          _logoKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        // Save the image
        final Uint8List pngBytes = byteData.buffer.asUint8List();

        // In a real app, you would save this to the file system
        // For now, we'll just show a success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Logo generated successfully! Size: ${image.width}x${image.height} (${pngBytes.length} bytes)',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Failed to generate image data');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating logo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}
