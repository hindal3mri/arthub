import 'package:flutter/material.dart';

import '../../../core/models/workshop.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../workshops/widgets/workshop_card.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Workshop> _favorites = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    if (!mounted) return;
    setState(() {
      _favorites = const [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favorites;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('المفضلة'),
          backgroundColor: AppColors.background,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange))
                : favorites.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.favorite_border_rounded,
                              size: 52,
                              color: AppColors.secondaryText,
                            ),
                            const SizedBox(height: AppDimensions.md),
                            Text(
                              'لا توجد مفضلات بعد',
                              style: AppTextStyles.sectionTitle,
                            ),
                            const SizedBox(height: AppDimensions.sm),
                            Text(
                              'احفظ الورش التي تعجبك لتعود إليها لاحقًا.',
                              style: AppTextStyles.bodyText.copyWith(
                                color: AppColors.secondaryText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : WorkshopCardList(
                        workshops: favorites,
                        onWorkshopTap: (workshop) {
                          Navigator.pushNamed(
                            context,
                            '/workshop-details',
                            arguments: workshop,
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }
}
