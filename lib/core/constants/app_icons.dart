import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppIcons {
  AppIcons._();

  static const IconData back = Icons.arrow_back_ios_new_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData location = Icons.location_on_rounded;
  static const IconData favorite = Icons.favorite_rounded;
  static const IconData profile = Icons.person_rounded;
  static const IconData filter = Icons.tune_rounded;
  static const IconData calendar = Icons.calendar_today_rounded;
  static const IconData notification = Icons.notifications_rounded;
  static const IconData arrowRight = Icons.arrow_forward_rounded;
  static const IconData arrowLeft = Icons.arrow_back_rounded;

  static Icon icon(
    IconData iconData, {
    Color color = AppColors.primaryOrange,
    double size = AppDimensions.iconSizeMedium,
  }) {
    return Icon(
      iconData,
      color: color,
      size: size,
    );
  }
}
