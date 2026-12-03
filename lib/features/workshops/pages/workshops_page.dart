import 'package:flutter/material.dart';

import '../../../core/models/workshop.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/workshop_card.dart';

class WorkshopsPage extends StatefulWidget {
  const WorkshopsPage({super.key});

  @override
  State<WorkshopsPage> createState() => _WorkshopsPageState();
}

class _WorkshopsPageState extends State<WorkshopsPage> {
  List<Workshop> _workshops = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkshops();
  }

  Future<void> _loadWorkshops() async {
    setState(() => _isLoading = true);
    if (!mounted) return;
    setState(() {
      _workshops = const [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final workshops = List<Workshop>.from(_workshops)
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    final upcomingWorkshops = workshops.take(2).toList();
    final previousWorkshops = workshops.skip(2).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('طلباتي'),
          backgroundColor: AppColors.background,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.md,
              AppDimensions.md,
              AppDimensions.md,
              0,
            ),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: AppDimensions.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeader(title: 'القادمة'),
                              const SizedBox(height: AppDimensions.sm),
                              WorkshopCardList(
                                workshops: upcomingWorkshops,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                onWorkshopTap: (workshop) {
                                  Navigator.pushNamed(
                                    context,
                                    '/workshop-details',
                                    arguments: workshop,
                                  );
                                },
                              ),
                              const SizedBox(height: AppDimensions.xl),
                              _SectionHeader(title: 'السابقة'),
                              const SizedBox(height: AppDimensions.sm),
                              WorkshopCardList(
                                workshops: previousWorkshops,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                showPastActions: true,
                                onWorkshopTap: (workshop) {
                                  Navigator.pushNamed(
                                    context,
                                    '/workshop-details',
                                    arguments: workshop,
                                  );
                                },
                                onRatePressed: (workshop) {
                                  _showRatingDialog(context, workshop);
                                },
                              ),
                            ],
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

  void _showRatingDialog(BuildContext context, Workshop workshop) {
    int selectedStars = 5;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: const EdgeInsets.all(AppDimensions.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'تقييم الورشة',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Text(
                      workshop.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final isSelected = index < selectedStars;
                        return IconButton(
                          onPressed: () => setState(() => selectedStars = index + 1),
                          icon: Icon(
                            Icons.star_rounded,
                            color: isSelected ? const Color(0xFFF5B942) : AppColors.border,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppDimensions.sm),
                    TextField(
                      controller: controller,
                      maxLines: 4,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        hintText: 'اكتب ملاحظاتك عن الورشة',
                        hintStyle: AppTextStyles.smallText.copyWith(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.all(AppDimensions.md),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          borderSide: const BorderSide(color: AppColors.primaryOrange),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                'تم التقييم',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.sectionTitle,
                              ),
                              content: Text(
                                'تم إرسال تقييمك لورشة ${workshop.title} بنجاح.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyText,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    'موافق',
                                    style: AppTextStyles.smallText.copyWith(
                                      color: AppColors.primaryOrange,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: AppDimensions.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          ),
                        ),
                        child: Text('إرسال التقييم', style: AppTextStyles.buttonText),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.sectionTitle,
    );
  }
}
