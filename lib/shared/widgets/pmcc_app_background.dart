import 'package:flutter/material.dart';
import '../../core/theme/pmcc_colors.dart';

/// Reusable global background wrapper for PMCC Mobile Application.
///
/// In Light Mode: Displays a clean solid background color (#F5F3F7) inside a Material widget.
/// In Dark Mode: Displays the custom PMCC ministry background image with subtle aubergine gradient overlay.
class PMCCAppBackground extends StatelessWidget {
  final Widget child;
  final double overlayOpacity;
  final String imagePath;

  const PMCCAppBackground({
    super.key,
    required this.child,
    this.overlayOpacity = 0.60,
    this.imagePath = 'assets/images/branding/app_bg.jpg',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Light Mode: Solid background color #F5F3F7 with Material widget wrapper
    if (!isDark) {
      return Material(
        color: const Color(0xFFF5F3F7),
        child: child,
      );
    }

    // Dark Mode: Background image and gradient overlay
    final double computedOpacity = (overlayOpacity + 0.15).clamp(0.0, 0.95);

    return Stack(
      children: [
        // Fullscreen PMCC Ministry Background Image
        Positioned.fill(
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/images/app_bg.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          PMCCColors.deepAubergine,
                          Color(0xFF1B072D),
                          PMCCColors.darkBackground,
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Subtle Overlay Layer (Purple Gradient / Aubergine Opacity)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  PMCCColors.deepAubergine
                      .withValues(alpha: (computedOpacity * 0.75).clamp(0.0, 1.0)),
                  const Color(0xFF1B072D)
                      .withValues(alpha: computedOpacity),
                  PMCCColors.darkBackground
                      .withValues(alpha: (computedOpacity * 1.1).clamp(0.0, 1.0)),
                ],
              ),
            ),
          ),
        ),

        // Foreground Content
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}
