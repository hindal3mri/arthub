import 'package:flutter/material.dart';

import '../../../core/services/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../app_shell.dart';

class InterestsPage extends StatefulWidget {
  const InterestsPage({super.key});

  @override
  State<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends State<InterestsPage> {
  final List<String> interests = [
    'الرسم',
    'الرسم اليدوي',
    'الفخار',
    'التصوير',
    'الحرف اليدوية',
    'الخط العربي',
    'النحت',
    'الفن النسيجي',
  ];

  final Set<String> selectedInterests = <String>{};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    selectedInterests.addAll(AppSessionManager.instance.selectedInterests);
  }

  Future<void> _saveInterests() async {
    if (selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار اهتمام واحد على الأقل.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AppSessionManager.instance.completeOnboarding(selectedInterests.toList());
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AppShell(),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppSessionManager.instance.errorMessage ?? 'حدث خطأ أثناء حفظ الاهتمامات.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.md,
              vertical: AppDimensions.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          color: AppColors.primaryText,
                        ),
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.lg,
                        vertical: AppDimensions.lg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                      child: Text(
                        'ما هي اهتماماتك؟',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: AppColors.primaryText,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.xl),
                    ...interests.map((interest) {
                      final selected = selectedInterests.contains(interest);

                      return Container(
                        margin: const EdgeInsets.only(bottom: AppDimensions.md),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          border: Border.all(
                            color: selected ? AppColors.primaryOrange : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                        ),
                        child: ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          title: Text(
                            interest,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyles.bodyText.copyWith(
                              color: AppColors.primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          leading: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedInterests.contains(interest)) {
                                  selectedInterests.remove(interest);
                                } else {
                                  selectedInterests.add(interest);
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primaryOrange : AppColors.background,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: selected ? AppColors.primaryOrange : AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: selected
                                  ? const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: AppColors.white,
                                    )
                                  : null,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.primaryOrange,
                            size: 26,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.md,
                            vertical: AppDimensions.xs,
                          ),
                          onTap: () {
                            setState(() {
                              if (selectedInterests.contains(interest)) {
                                selectedInterests.remove(interest);
                              } else {
                                selectedInterests.add(interest);
                              }
                            });
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: AppDimensions.xl),
                    AppButton(
                      label: 'متابعة',
                      isLoading: _isLoading,
                      onPressed: selectedInterests.isEmpty || _isLoading ? null : _saveInterests,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
