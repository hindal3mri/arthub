import 'package:flutter/material.dart';

import '../../../core/models/workshop.dart';
import '../../../core/services/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';

class WorkshopDetailsPage extends StatefulWidget {
  const WorkshopDetailsPage({
    super.key,
    required this.workshop,
  });

  final Workshop workshop;

  @override
  State<WorkshopDetailsPage> createState() => _WorkshopDetailsPageState();
}

class _WorkshopDetailsPageState extends State<WorkshopDetailsPage> {
  late Workshop _workshop;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _workshop = widget.workshop;
  }

  Future<void> _reloadWorkshop() async {
    setState(() => _isLoading = false);
  }

  Future<void> _toggleFavorite() async {
    try {
      await AppSessionManager.instance.toggleFavorite(_workshop.id);

      if (!mounted) return;

      setState(() {});
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppSessionManager.instance.errorMessage ??
                'تعذر تحديث المفضلة.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite =
        AppSessionManager.instance.isFavorite(_workshop.id);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('تفاصيل الورشة'),
          backgroundColor: AppColors.background,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            IconButton(
              onPressed: _reloadWorkshop,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryOrange,
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.sm,
                              vertical: AppDimensions.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _workshop.category,
                              style: AppTextStyles.smallText.copyWith(
                                color: AppColors.primaryOrange,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: _toggleFavorite,
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.md),

                      Text(
                        _workshop.title,
                        style: AppTextStyles.pageTitle.copyWith(
                          fontSize: 26,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.sm),

                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        text: _workshop.location,
                      ),

                      const SizedBox(height: AppDimensions.sm),

                      _InfoRow(
                        icon: Icons.access_time_rounded,
                        text: _workshop.time,
                      ),

                      const SizedBox(height: AppDimensions.sm),

                      _InfoRow(
                        icon: Icons.people_rounded,
                        text: '${_workshop.seatsLeft} مقعد متبقي',
                      ),

                      const SizedBox(height: AppDimensions.md),

                      Text(
                        'عن هذه الورشة',
                        style: AppTextStyles.sectionTitle,
                      ),

                      const SizedBox(height: AppDimensions.sm),

                      Text(
                        _workshop.description,
                        style: AppTextStyles.bodyText.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.md),

                      Wrap(
                        spacing: AppDimensions.sm,
                        runSpacing: AppDimensions.sm,
                        children: _workshop.tags
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.sm,
                                  vertical: AppDimensions.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius:
                                      BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: AppTextStyles.smallText.copyWith(
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: AppDimensions.xl),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.bookingConfirmation,
                              arguments: _workshop,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.primaryOrange,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppDimensions.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                          ),
                          child: Text(
                            'احجز الآن • ${_workshop.price}',
                            style: AppTextStyles.buttonText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.secondaryText,
        ),
        const SizedBox(width: AppDimensions.sm),
        Text(
          text,
          style: AppTextStyles.bodyText.copyWith(
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}