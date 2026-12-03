import 'package:flutter/material.dart';

import '../../../core/services/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  final List<String> _genderOptions = ['انثى', 'ذكر', 'غير محدد'];
  String _selectedGender = 'غير محدد';
  String _selectedBirthDate = '1998-01-01';
  Set<String> _selectedInterests = <String>{};
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _syncProfileFields();
  }

  void _syncProfileFields() {
    final user = AppSessionManager.instance.currentUser;
    _nameController.text = user?.name ?? 'ArtHub User';
    _emailController.text = user?.email ?? 'user@arthub.com';
    _phoneController.text = user?.phoneNumber ?? '0500000000';
    _locationController.text = user?.location ?? 'المدينة المنورة';
    _selectedGender = user?.gender ?? 'غير محدد';
    _selectedBirthDate = user?.birthDate ?? '1998-01-01';
    _selectedInterests = (user?.interests ?? const []).toSet();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_selectedBirthDate) ?? DateTime(1998, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year, now.month, now.day),
      locale: const Locale('ar'),
    );

    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked.toIso8601String().split('T').first;
      });
    }
  }

  Widget _buildDetailField({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    TextInputType? keyboardType,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.xs, bottom: AppDimensions.xs),
          child: Text(
            label,
            style: AppTextStyles.smallText.copyWith(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryText.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppTextField(
            controller: controller,
            hintText: label,
            keyboardType: keyboardType,
            enabled: enabled,
            prefixIcon: icon == null
                ? null
                : Icon(
                    icon,
                    color: AppColors.primaryOrange,
                    size: AppDimensions.iconSizeMedium,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionRow({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    bool hasAction = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.xs, bottom: AppDimensions.xs),
          child: Text(
            label,
            style: AppTextStyles.smallText.copyWith(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkWell(
          onTap: hasAction ? onTap : null,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.md,
              vertical: AppDimensions.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primaryOrange, size: AppDimensions.iconSizeMedium),
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.bodyText.copyWith(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (hasAction)
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.secondaryText,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLarge)),
      ),
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: AppDimensions.md),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_reset_rounded, color: AppColors.primaryOrange),
                    title: Text(
                      'تغيير كلمة المرور',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.bodyText.copyWith(fontWeight: FontWeight.w700),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showChangePasswordDialog();
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                    title: Text(
                      'خروج',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.bodyText.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await AppSessionManager.instance.logout();
                      if (!mounted) return;
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              'تغيير كلمة المرور',
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle,
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: currentPasswordController,
                    hintText: 'كلمة المرور القديمة',
                    obscureText: true,
                  ),
                  const SizedBox(height: AppDimensions.md),
                  AppTextField(
                    controller: newPasswordController,
                    hintText: 'كلمة المرور الجديدة',
                    obscureText: true,
                  ),
                  const SizedBox(height: AppDimensions.md),
                  AppTextField(
                    controller: confirmPasswordController,
                    hintText: 'تأكيد كلمة المرور الجديدة',
                    obscureText: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'إلغاء',
                  style: AppTextStyles.smallText.copyWith(color: AppColors.secondaryText),
                ),
              ),
              TextButton(
                onPressed: () {
                  final result = AppSessionManager.instance.changePassword(
                    currentPassword: currentPasswordController.text,
                    newPassword: newPasswordController.text,
                    confirmPassword: confirmPasswordController.text,
                  );

                  if (result) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تغيير كلمة المرور بنجاح'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('كلمة المرور القديمة غير صحيحة أو تأكيدها غير متطابق'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Text(
                  'حفظ',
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('الملف الشخصي'),
          backgroundColor: AppColors.background,
          actions: [
            IconButton(
              onPressed: _showSettingsSheet,
              icon: const Icon(Icons.settings_rounded),
              tooltip: 'الإعدادات',
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.md,
              AppDimensions.md,
              AppDimensions.md,
              AppDimensions.xl,
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimensions.lg),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.md),
                      Text(
                        _nameController.text,
                        style: AppTextStyles.pageTitle,
                      ),
                      const SizedBox(height: AppDimensions.xs),
                      Text(
                        _emailController.text,
                        style: AppTextStyles.smallText.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.lg),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.md),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'معلومات الحساب',
                            style: AppTextStyles.sectionTitle,
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isEditing = !_isEditing;
                              });
                            },
                            child: Text(
                              _isEditing ? 'إلغاء' : 'تعديل',
                              style: AppTextStyles.smallText.copyWith(
                                color: AppColors.primaryOrange,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.md),
                      _buildDetailField(
                        label: 'الاسم الكامل',
                        controller: _nameController,
                        enabled: _isEditing,
                        icon: Icons.badge_rounded,
                      ),
                      const SizedBox(height: AppDimensions.md),
                      _buildDetailField(
                        label: 'البريد الإلكتروني',
                        controller: _emailController,
                        enabled: _isEditing,
                        keyboardType: TextInputType.emailAddress,
                        icon: Icons.email_rounded,
                      ),
                      const SizedBox(height: AppDimensions.md),
                      _buildDetailField(
                        label: 'رقم الهاتف',
                        controller: _phoneController,
                        enabled: _isEditing,
                        keyboardType: TextInputType.phone,
                        icon: Icons.phone_rounded,
                      ),
                      const SizedBox(height: AppDimensions.md),
                      _buildDetailField(
                        label: 'الموقع',
                        controller: _locationController,
                        enabled: _isEditing,
                        keyboardType: TextInputType.text,
                        icon: Icons.location_on_rounded,
                      ),
                      const SizedBox(height: AppDimensions.md),
                      if (_isEditing)
                        _buildSelectionRow(
                          label: 'تاريخ الميلاد',
                          value: _selectedBirthDate,
                          icon: Icons.calendar_month_rounded,
                          onTap: _pickBirthDate,
                        )
                      else
                        _buildSelectionRow(
                          label: 'تاريخ الميلاد',
                          value: _selectedBirthDate,
                          icon: Icons.calendar_month_rounded,
                          onTap: _pickBirthDate,
                          hasAction: false,
                        ),
                      const SizedBox(height: AppDimensions.md),
                      if (_isEditing)
                        _buildSelectionRow(
                          label: 'الجنس',
                          value: _selectedGender,
                          icon: Icons.person_outline_rounded,
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: AppColors.background,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              builder: (context) => SafeArea(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppDimensions.md),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: _genderOptions.map((option) {
                                      final selected = option == _selectedGender;
                                      return ListTile(
                                        title: Text(
                                          option,
                                          textAlign: TextAlign.right,
                                          style: AppTextStyles.bodyText.copyWith(
                                            color: selected ? AppColors.primaryOrange : AppColors.primaryText,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        trailing: selected
                                            ? const Icon(
                                                Icons.check_rounded,
                                                color: AppColors.primaryOrange,
                                              )
                                            : null,
                                        onTap: () {
                                          setState(() {
                                            _selectedGender = option;
                                          });
                                          Navigator.pop(context);
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      else
                        _buildSelectionRow(
                          label: 'الجنس',
                          value: _selectedGender,
                          icon: Icons.person_outline_rounded,
                          onTap: () {},
                          hasAction: false,
                        ),
                      const SizedBox(height: AppDimensions.md),
                      if (_isEditing)
                        AppButton(
                          label: 'حفظ التغييرات',
                          isLoading: _isLoading,
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.maybeOf(context);
                            setState(() => _isLoading = true);
                            try {
                              await AppSessionManager.instance.updateProfile(
                                name: _nameController.text.trim(),
                                email: _emailController.text.trim(),
                                phoneNumber: _phoneController.text.trim(),
                                birthDate: _selectedBirthDate,
                                gender: _selectedGender,
                                location: _locationController.text.trim(),
                                interests: _selectedInterests.toList(),
                              );
                              if (!mounted) return;
                              _syncProfileFields();
                              setState(() {
                                _isEditing = false;
                              });
                            } catch (_) {
                              if (!mounted) return;
                              messenger?.showSnackBar(
                                SnackBar(
                                  content: Text(AppSessionManager.instance.errorMessage ?? 'تعذر حفظ الملف الشخصي.'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } finally {
                              if (mounted) setState(() => _isLoading = false);
                            }
                          },
                        ),
                    ],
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
