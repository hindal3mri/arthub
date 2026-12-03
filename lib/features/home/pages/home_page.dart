import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/models/workshop.dart';
import '../../../core/services/app_session.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../workshops/widgets/workshop_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCity = 'المدينة المنورة';
  String _selectedCategory = 'الكل';

  List<Workshop> _workshops = const [];
  bool _isLoading = true;
  String? _errorMessage;

  static const List<String> categories = [
    'الكل',
    'رسم',
    'فخار',
    'تصوير',
    'خط عربي',
    'أشغال يدوية',
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkshops();
  }

  Future<void> _loadWorkshops() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final workshops = await FirestoreService.instance.getWorkshops();

      if (!mounted) return;

      setState(() {
        _workshops = workshops;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _workshops = const [];
        _isLoading = false;
        _errorMessage = 'تعذر تحميل الورش. حاول مرة أخرى.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Workshop> _getFilteredWorkshops() {
    final query = _searchController.text.trim();

    List<Workshop> workshops = List<Workshop>.from(_workshops)
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    if (_selectedCategory != 'الكل') {
      workshops = workshops
          .where((workshop) => workshop.category == _selectedCategory)
          .toList();
    }

    if (query.isNotEmpty) {
      workshops = workshops
          .where(
            (workshop) =>
                workshop.title.contains(query) ||
                workshop.category.contains(query) ||
                workshop.location.contains(query),
          )
          .toList();
    }

    return workshops;
  }

  void _showLocationSheet() {
    final cities = ['المدينة المنورة', 'الرياض', 'جدة', 'الدمام'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر المدينة',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppDimensions.md),
                ...cities.map(
                  (city) => ListTile(
                    onTap: () {
                      setState(() {
                        _selectedCity = city;
                      });

                      Navigator.pop(context);
                    },
                    title: Text(
                      city,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.bodyText,
                    ),
                    trailing: city == _selectedCity
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.primaryOrange,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName =
        AppSessionManager.instance.currentUser?.name ?? 'مستخدم ArtHub';

    final filteredWorkshops = _getFilteredWorkshops();

    final recommended = filteredWorkshops.length > 3
        ? filteredWorkshops.take(3).toList()
        : filteredWorkshops;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.md,
              AppDimensions.md,
              AppDimensions.md,
              AppDimensions.sm,
            ),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryOrange,
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'أهلاً بعودتك',
                                    style: AppTextStyles.smallText.copyWith(
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppDimensions.xs,
                                  ),
                                  Text(
                                    userName,
                                    style: AppTextStyles.sectionTitle,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppDimensions.sm,
                              ),
                              child: Image.asset(
                                AppAssets.logo,
                                width: 80,
                                height: 80,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppDimensions.md),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.md,
                            vertical: AppDimensions.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusLarge,
                            ),
                          ),
                          child: Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 18,
                                color: AppColors.primaryOrange,
                              ),
                              const SizedBox(width: AppDimensions.xs),
                              Expanded(
                                child: Text(
                                  _selectedCity,
                                  style: AppTextStyles.bodyText.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _showLocationSheet,
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      AppColors.primaryOrange,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'تغيير',
                                  style: AppTextStyles.smallText.copyWith(
                                    color: AppColors.primaryOrange,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppDimensions.lg),

                        TextField(
                          controller: _searchController,
                          textDirection: TextDirection.rtl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'ابحث عن ورشة أو نشاط',
                            hintStyle: AppTextStyles.bodyText.copyWith(
                              color: AppColors.secondaryText,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.primaryOrange,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLarge,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLarge,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLarge,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.primaryOrange,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: AppDimensions.lg),

                        Text(
                          'التصنيفات',
                          style: AppTextStyles.sectionTitle,
                        ),

                        const SizedBox(height: AppDimensions.md),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final chipWidth =
                                (constraints.maxWidth -
                                        (AppDimensions.sm * 2) * 2) /
                                    3;

                            return Wrap(
                              textDirection: TextDirection.rtl,
                              alignment: WrapAlignment.spaceBetween,
                              runAlignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment:
                                  WrapCrossAlignment.center,
                              spacing: AppDimensions.sm,
                              runSpacing: AppDimensions.sm,
                              children: categories.map((category) {
                                final selected =
                                    _selectedCategory == category;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedCategory = category;
                                    });
                                  },
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth:
                                          chipWidth.clamp(90.0, 160.0),
                                      maxWidth:
                                          chipWidth.clamp(90.0, 160.0),
                                    ),
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimensions.md,
                                        vertical: AppDimensions.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.primaryOrange
                                            : AppColors.surface,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: selected
                                              ? AppColors.primaryOrange
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        category,
                                        textAlign: TextAlign.center,
                                        style:
                                            AppTextStyles.smallText.copyWith(
                                          color: selected
                                              ? AppColors.white
                                              : AppColors.primaryText,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),

                        const SizedBox(height: AppDimensions.xl),

                        Text(
                          'ورش تناسب اهتماماتك',
                          style: AppTextStyles.sectionTitle,
                        ),

                        const SizedBox(height: AppDimensions.md),

                        SizedBox(
                          height: 210,
                          child: recommended.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(
                                    AppDimensions.md,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusMedium,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _errorMessage ??
                                              'لا توجد ورش متوافقة مع بحثك حاليًا.',
                                          textAlign: TextAlign.center,
                                          style:
                                              AppTextStyles.bodyText.copyWith(
                                            color: AppColors.secondaryText,
                                          ),
                                        ),
                                        if (_errorMessage != null) ...[
                                          const SizedBox(
                                            height: AppDimensions.sm,
                                          ),
                                          TextButton(
                                            onPressed: _loadWorkshops,
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  AppColors.primaryOrange,
                                            ),
                                            child: Text(
                                              'إعادة المحاولة',
                                              style: AppTextStyles.smallText
                                                  .copyWith(
                                                color:
                                                    AppColors.primaryOrange,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: recommended.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(
                                    width: AppDimensions.md,
                                  ),
                                  itemBuilder: (context, index) {
                                    final workshop = recommended[index];

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/workshop-details',
                                          arguments: workshop,
                                        );
                                      },
                                      child: Container(
                                        width: 220,
                                        padding: const EdgeInsets.all(
                                          AppDimensions.md,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(
                                            AppDimensions.radiusLarge,
                                          ),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              workshop.category,
                                              style: AppTextStyles.smallText
                                                  .copyWith(
                                                color:
                                                    AppColors.primaryOrange,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: AppDimensions.xs,
                                            ),

                                            Text(
                                              workshop.title,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style:
                                                  AppTextStyles.cardTitle,
                                            ),

                                            const Spacer(),

                                            Text(
                                              workshop.price,
                                              style: AppTextStyles
                                                  .sectionTitle
                                                  .copyWith(
                                                color:
                                                    AppColors.primaryOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),

                        const SizedBox(height: AppDimensions.xl),

                        Text(
                          'ورش قريبة منك',
                          style: AppTextStyles.sectionTitle,
                        ),

                        const SizedBox(height: AppDimensions.md),

                        ...filteredWorkshops.map(
                          (workshop) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppDimensions.md,
                            ),
                            child: WorkshopCard(
                              workshop: workshop,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/workshop-details',
                                  arguments: workshop,
                                );
                              },
                            ),
                          ),
                        ),

                        if (filteredWorkshops.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(
                              AppDimensions.md,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _errorMessage ??
                                      'لا توجد ورش متاحة ضمن المعايير الحالية.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyText.copyWith(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                if (_errorMessage != null) ...[
                                  const SizedBox(
                                    height: AppDimensions.sm,
                                  ),
                                  TextButton(
                                    onPressed: _loadWorkshops,
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          AppColors.primaryOrange,
                                    ),
                                    child: Text(
                                      'إعادة المحاولة',
                                      style: AppTextStyles.smallText.copyWith(
                                        color: AppColors.primaryOrange,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}