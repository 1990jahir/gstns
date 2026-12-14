import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_tab_content.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/global_loader.dart';
import '../providers/profile_settings_provider.dart';
import '../widgets/company_settings_form.dart';
import '../widgets/invoice_settings_form.dart';
import '../widgets/profile_settings_form.dart';
import '../widgets/profile_settings_sidebar.dart';

/// AI-Era Revamped Profile & Settings Page utilizing clean decoupled widgets.
class ProfileSettingsPage extends ConsumerStatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  ConsumerState<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<ProfileSettingsPage> {
  final TextEditingController _firstNameController = TextEditingController(text: 'SB');
  final TextEditingController _lastNameController = TextEditingController(text: 'USER4');
  final TextEditingController _emailController = TextEditingController(text: 'sbuser4@gstsof.com');
  final TextEditingController _mobileController = TextEditingController(text: '9477317208');
  final TextEditingController _dobController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {'title': StringManager.accountSettingsTab, 'subtitle': StringManager.accountSettingsSubtitle, 'icon': Icons.person_outline_rounded},
    {'title': StringManager.companySettingsTab, 'subtitle': StringManager.companySettingsSubtitle, 'icon': Icons.business_rounded},
    {'title': StringManager.invoiceSettingsTab, 'subtitle': StringManager.invoiceSettingsSubtitle, 'icon': Icons.description_outlined},
    {'title': StringManager.irnEwbGstinTab, 'subtitle': StringManager.irnEwbGstinSubtitle, 'icon': Icons.qr_code_rounded},
    {'title': StringManager.invoiceTemplatesTab, 'subtitle': StringManager.invoiceTemplatesSubtitle, 'icon': Icons.article_outlined},
    {'title': StringManager.planBillingTab, 'subtitle': StringManager.planBillingSubtitle, 'icon': Icons.credit_card_rounded},
    {'title': StringManager.apiCallHistoryTab, 'subtitle': StringManager.apiCallHistorySubtitle, 'icon': Icons.history_rounded},
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _onSave() {
    GlobalLoader.show(context, message: 'Saving settings...');
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      GlobalLoader.hide(context);
      context.showSnackBar('Settings updated successfully!');
    });
  }

  Widget _buildActiveCategoryBody(int index, bool isDark) {
    switch (index) {
      case 1:
        return CompanySettingsForm(
          onSave: _onSave,
          onCancel: () => context.showSnackBar('Cancelled'),
          onUploadLogo: () => context.showSnackBar('Select logo image'),
          isDark: isDark,
        );
      case 2:
        return InvoiceSettingsForm(
          onSave: _onSave,
          onPreview: () => context.showSnackBar('Opening invoice template preview'),
          isDark: isDark,
        );
      case 3:
      case 4:
      case 5:
      case 6:
        final cat = _categories[index];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? ColorManager.darkBorder
                  : Colors.grey.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      cat['icon'] as IconData,
                      color: ColorManager.dashboardGreenDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat['title'] as String,
                          style: getBoldStyle(
                            fontSize: FontManager.s18,
                            color: isDark
                                ? ColorManager.darkTextPrimary
                                : ColorManager.lightTextPrimary,
                          ),
                        ),
                        Text(
                          cat['subtitle'] as String,
                          style: getRegularStyle(
                            fontSize: FontManager.s12,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : ColorManager.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                index == 5
                    ? 'Active Plan: GSTSOF Enterprise Annual • Valid until Nov 2027.'
                    : 'Manage ${cat['title']} configurations synced with your GSTIN.',
                style: getRegularStyle(
                  fontSize: FontManager.s13,
                  color: isDark
                      ? ColorManager.darkTextPrimary
                      : const Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 16),
              if (index == 5)
                ElevatedButton.icon(
                  onPressed: () => context.push(AppRouter.subscription),
                  icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                  label: const Text('Open Subscription & Billing'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.dashboardGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
            ],
          ),
        );
      case 0:
      default:
        return ProfileSettingsForm(
          firstNameController: _firstNameController,
          lastNameController: _lastNameController,
          emailController: _emailController,
          mobileController: _mobileController,
          dobController: _dobController,
          onSave: _onSave,
          onCancel: () => context.showSnackBar('Cancelled'),
          onUploadPhoto: () => context.showSnackBar('Upload photo clicked'),
          onChangeMobile: () => context.showSnackBar('Change mobile clicked'),
          isDark: isDark,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(profileSettingsNotifierProvider);
    final isDark = context.theme.brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF7F8FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 62,
        titleSpacing: 0,
        leading: AppBackButton.appBarLeading(context),
        title: Text(
          StringManager.settingsTitle,
          style: getBoldStyle(
            fontSize: FontManager.s20,
            color: isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary,
          ),
        ),
        backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 300,
                    child: ProfileSettingsSidebar(
                      categories: _categories,
                      selectedIndex: settingsState.selectedCategoryIndex,
                      onSelected: (index) => ref.read(profileSettingsNotifierProvider.notifier).setCategoryIndex(index),
                      isDark: isDark,
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: AnimatedTabContent(
                        tabIndex: settingsState.selectedCategoryIndex,
                        child: _buildActiveCategoryBody(
                            settingsState.selectedCategoryIndex, isDark),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = settingsState.selectedCategoryIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(cat['title'] as String),
                            selected: isSelected,
                            onSelected: (val) {
                              ref.read(profileSettingsNotifierProvider.notifier).setCategoryIndex(index);
                            },
                            selectedColor: ColorManager.primaryGreen.withValues(alpha: 0.2),
                            labelStyle: getBoldStyle(
                              fontSize: FontManager.s12,
                              color: isSelected ? ColorManager.primaryGreen : (isDark ? ColorManager.darkTextSecondary : ColorManager.lightTextSecondary),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: AnimatedTabContent(
                        tabIndex: settingsState.selectedCategoryIndex,
                        child: _buildActiveCategoryBody(
                            settingsState.selectedCategoryIndex, isDark),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
