import 'package:flutter/material.dart';

import '../../../core/models/workshop.dart';
import '../../../core/services/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class WorkshopCard extends StatelessWidget {
  const WorkshopCard({
    super.key,
    required this.workshop,
    this.onTap,
    this.isPreviousWorkshop = false,
    this.onRatePressed,
  });

  final Workshop workshop;
  final VoidCallback? onTap;
  final bool isPreviousWorkshop;
  final VoidCallback? onRatePressed;

  @override
  Widget build(BuildContext context) {
    final isFavorite = AppSessionManager.instance.isFavorite(workshop.id);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.md),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(
                          bottom: AppDimensions.sm,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.sm,
                          vertical: AppDimensions.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          workshop.category,
                          style: AppTextStyles.smallText.copyWith(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        workshop.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: AppDimensions.sm),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(width: AppDimensions.xs),
                          Expanded(
                            child: Text(
                              workshop.location,
                              style: AppTextStyles.smallText,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.xs),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(width: AppDimensions.xs),
                          Text(
                            workshop.time,
                            style: AppTextStyles.smallText,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.md),
                      Text(
                        workshop.price,
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.md),
                InkWell(
                  onTap: () {
                    AppSessionManager.instance.toggleFavorite(workshop.id);
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isFavorite
                          ? AppColors.primaryOrange
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite
                          ? AppColors.white
                          : AppColors.primaryOrange,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            if (isPreviousWorkshop) ...[
              const SizedBox(height: AppDimensions.md),
              _ActionButton(
                icon: Icons.star_rate_rounded,
                title: 'تقييم',
                onPressed: onRatePressed ?? () {},
                color: AppColors.primaryOrange,
                filled: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.title,
    required this.onPressed,
    required this.color,
    this.filled = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onPressed;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.sm,
          horizontal: AppDimensions.sm,
        ),
        decoration: BoxDecoration(
          color: filled ? color.withValues(alpha: 0.12) : AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppDimensions.xs),
            Text(
              title,
              style: AppTextStyles.smallText.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkshopCardList extends StatelessWidget {
  const WorkshopCardList({
    super.key,
    required this.workshops,
    this.onWorkshopTap,
    this.showPastActions = false,
    this.onRatePressed,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<Workshop> workshops;
  final ValueChanged<Workshop>? onWorkshopTap;
  final bool showPastActions;
  final ValueChanged<Workshop>? onRatePressed;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppDimensions.lg),
      itemCount: workshops.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppDimensions.md),
      itemBuilder: (context, index) {
        final workshop = workshops[index];
        return WorkshopCard(
          workshop: workshop,
          onTap: onWorkshopTap != null
              ? () => onWorkshopTap!(workshop)
              : null,
          isPreviousWorkshop: showPastActions,
          onRatePressed: onRatePressed != null
              ? () => onRatePressed!(workshop)
              : null,
        );
      },
    );
  }
}