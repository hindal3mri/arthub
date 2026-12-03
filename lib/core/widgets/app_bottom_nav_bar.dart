import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final items = [
      _BottomNavItemData(icon: Icons.home_rounded, label: 'الرئيسية'),
      _BottomNavItemData(icon: Icons.shopping_bag_rounded, label: 'طلباتي'),
      _BottomNavItemData(icon: Icons.favorite_rounded, label: 'المفضلة'),
      _BottomNavItemData(icon: Icons.person_rounded, label: 'حسابي'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryText.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.md,
            vertical: AppDimensions.sm,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppDimensions.xs),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: AppDimensions.iconSizeMedium,
                          color: isSelected ? AppColors.primaryOrange : AppColors.secondaryText,
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          item.label,
                          style: AppTextStyles.smallText.copyWith(
                            color: isSelected ? AppColors.primaryOrange : AppColors.secondaryText,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItemData {
  const _BottomNavItemData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
