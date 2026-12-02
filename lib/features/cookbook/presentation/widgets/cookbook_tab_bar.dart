import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typography.dart';

/// Cookbook's reference tab bar while only the Cookbook destination exists.
class CookbookTabBar extends StatelessWidget {
  const CookbookTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(34)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: AppDimensions.bottomNavigationHeight,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.elevatedSurface.withValues(alpha: 0.78),
            borderRadius: const BorderRadius.all(Radius.circular(34)),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.47)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x334A342B),
                offset: Offset(0, 8),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            children: [
              _buildDestination(
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book,
                label: 'Cookbook',
                selected: true,
              ),
              _buildDestination(
                icon: Icons.grid_view_outlined,
                selectedIcon: Icons.grid_view,
                label: 'Collections',
              ),
              _buildDestination(
                icon: Icons.shopping_cart_outlined,
                selectedIcon: Icons.shopping_cart,
                label: 'Shopping',
              ),
              _buildDestination(
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestination({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    bool selected = false,
  }) {
    final foreground = selected ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: Semantics(
        button: !selected,
        enabled: selected ? null : false,
        selected: selected,
        label: label,
        hint: selected ? null : 'This destination is not available yet.',
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.divider : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(28)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? selectedIcon : icon,
                size: AppDimensions.iconLarge,
                color: foreground,
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: AppTypography.label.copyWith(
                  color: foreground,
                  fontWeight: selected
                      ? AppTypography.semibold
                      : AppTypography.regular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
