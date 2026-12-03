import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = true,
  });

  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primaryText,
      elevation: 0,
      centerTitle: centerTitle,
      titleSpacing: AppDimensions.md,
      title: title != null
          ? Text(
              title!,
              style: AppTextStyles.pageTitle,
            )
          : null,
      leading: leading,
      actions: actions,
      iconTheme: const IconThemeData(
        color: AppColors.primaryOrange,
        size: AppDimensions.iconSizeMedium,
      ),
    );
  }
}
