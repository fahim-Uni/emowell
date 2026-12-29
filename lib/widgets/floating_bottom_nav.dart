import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tabs available inside the left floating pill.
enum NavTab { home, insight }

/// Custom floating bottom navigation bar.
///
/// Layout: a Row with two floating elements —
///  * Left: wide white pill holding [NavTab.home] and [NavTab.insight] icons
///  * Right: circular white button (Settings / Chat action)
///
/// Must be placed inside a `Stack` since it renders as a `Positioned`.
class FloatingBottomNav extends StatelessWidget {
  final NavTab selectedTab;
  final ValueChanged<NavTab> onTabChanged;
  final VoidCallback? onSettingsTap;
  final bool isSettingsSelected;

  const FloatingBottomNav({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    this.onSettingsTap,
    this.isSettingsSelected = false,
  });

  static const Color _pillBackground = Colors.white;
  static const Color _activeBackground = AppColors.title;
  static const Color _inactiveColor = Color(0xFF8B7355);

  static const double _badgeSize = 36;
  static const double _circleButtonSize = 56;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 24,
      right: 24,
      bottom: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 50),
              decoration: BoxDecoration(
                color: _pillBackground,
                borderRadius: BorderRadius.circular(999),
                boxShadow: _softShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavigationIcon(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    isActive:
                        !isSettingsSelected && selectedTab == NavTab.home,
                    onTap: () => onTabChanged(NavTab.home),
                  ),
                  _NavigationIcon(
                    icon: Icons.insights_outlined,
                    activeIcon: Icons.insights,
                    isActive:
                        !isSettingsSelected && selectedTab == NavTab.insight,
                    onTap: () => onTabChanged(NavTab.insight),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          _CircleButton(
            size: _circleButtonSize,
            isActive: isSettingsSelected,
            onTap: onSettingsTap,
            child: Icon(
              isSettingsSelected ? Icons.settings : Icons.settings_outlined,
              size: 22,
              color: isSettingsSelected ? Colors.white : _inactiveColor,
            ),
          ),
        ],
      ),
    );
  }

  static const List<BoxShadow> _softShadow = [
    BoxShadow(
      color: Color(0x14000000), // Colors.black.withOpacity(0.08)
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

/// Icon slot inside the pill. The active one gets an orange circular badge.
class _NavigationIcon extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavigationIcon({
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: FloatingBottomNav._badgeSize,
        height: FloatingBottomNav._badgeSize,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isActive
                ? FloatingBottomNav._activeBackground
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              isActive ? activeIcon : icon,
              size: 22,
              color: isActive ? Colors.white : FloatingBottomNav._inactiveColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular floating button on the right side of the nav bar.
class _CircleButton extends StatelessWidget {
  final double size;
  final bool isActive;
  final VoidCallback? onTap;
  final Widget child;

  const _CircleButton({
    required this.size,
    required this.child,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isActive
              ? FloatingBottomNav._activeBackground
              : FloatingBottomNav._pillBackground,
          shape: BoxShape.circle,
          boxShadow: FloatingBottomNav._softShadow,
        ),
        child: Center(child: child),
      ),
    );
  }
}
