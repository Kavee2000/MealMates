// =============================================================================
// BOTTOM NAVIGATION - ROLE-BASED NAVIGATION WIDGET
// =============================================================================
// This widget provides bottom navigation for both donor and recipient roles
// with different menu items based on user type.
//
// KEY FEATURES:
// - Role-based navigation items
// - Responsive design for different screen sizes
// - Icon and label customization
// - Navigation state management
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Navigation items: Lines 38-77 (add/remove navigation items)
// - Icons: Lines 41, 45, 49, etc. (change Icons.home to Icons.dashboard, etc.)
// - Labels: Lines 42, 46, 50, etc. (change 'Home' to 'Dashboard', etc.)
// - Default tab: Line 6 (change currentIndex default value)
// - Tab order: Reorder items in the lists
// =============================================================================

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../config/enhanced_theme.dart';
import 'responsive_wrapper.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String userRole;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Get responsive dimensions
    final responsiveHeight = ResponsiveWrapper.isOnePlusNordCE2(context)
        ? 85.0 // Slightly taller for OnePlus Nord CE 2
        : ResponsiveWrapper.isTablet(context)
        ? 80.0
        : 75.0;

    final responsiveIconSize = EnhancedTheme.getResponsiveIconSize(
      context,
      24.0,
    );
    final responsiveFontSize = EnhancedTheme.getResponsiveFontSize(
      context,
      12.0,
    );

    final List<BottomNavigationBarItem> items = userRole == 'donor'
        ? [
            BottomNavigationBarItem(
              icon: Icon(
                Icons.home,
                size: responsiveIconSize,
              ), // VIVA TIP: CHANGE THIS - Icon (can change to Icons.dashboard, Icons.home_outlined, etc.)
              label: l10n
                  .home, // VIVA TIP: CHANGE THIS - Label (can change to 'Dashboard', 'Main', etc.)
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.favorite,
                size: responsiveIconSize,
              ), // VIVA TIP: CHANGE THIS - Icon (can change to Icons.heart, Icons.favorite_border, etc.)
              label: l10n
                  .matches, // VIVA TIP: CHANGE THIS - Label (can change to 'Matches', 'Connections', etc.)
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.history,
                size: responsiveIconSize,
              ), // VIVA TIP: CHANGE THIS - Icon (can change to Icons.list, Icons.assignment, etc.)
              label: l10n
                  .myDonations, // VIVA TIP: CHANGE THIS - Label (can change to 'My Posts', 'My Food', etc.)
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person, size: responsiveIconSize),
              label: l10n.profile,
            ),
          ]
        : [
            BottomNavigationBarItem(
              icon: Icon(Icons.home, size: responsiveIconSize),
              label: l10n.home,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite, size: responsiveIconSize),
              label: l10n.myRequests,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search, size: responsiveIconSize),
              label: l10n.findFood,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person, size: responsiveIconSize),
              label: l10n.profile,
            ),
          ];

    // Ensure currentIndex is within valid range
    final safeCurrentIndex = currentIndex.clamp(0, items.length - 1);
    if (safeCurrentIndex != currentIndex) {}

    return Container(
      height: responsiveHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ClipRect(
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: safeCurrentIndex,
          onTap: (index) {
            if (index >= 0 && index < items.length) {
              try {
                onTap(index);
              } catch (e) {}
            } else {}
          },
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(
            context,
          ).colorScheme.onSurface.withOpacity(0.6),
          backgroundColor: Colors.white,
          elevation: 0,
          items: items,
          enableFeedback: true,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          iconSize: responsiveIconSize,
          selectedLabelStyle: TextStyle(
            fontSize: responsiveFontSize,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: responsiveFontSize,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
