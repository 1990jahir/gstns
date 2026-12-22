import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/profile_actions.dart';
import '../widgets/profile_field_tile.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_section_card.dart';
import '../widgets/profile_support_box.dart';

/// Enhanced Fintech Profile Details Page with hero card, quick wallet/plan summary strip,
/// copyable identity/business tiles, interactive settings links, and single-tap logout.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final contextAsync = ref.watch(companyContextProvider);
    final ctx = contextAsync.valueOrNull;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 62,
        titleSpacing: 0,
        leading: AppBackButton.appBarLeading(context),
        title: Text(
          StringManager.profileDetailsTitle,
          style: getBoldStyle(
            fontSize: FontManager.s18,
            color: isDark ? ColorManager.darkTextPrimary : ColorManager.lightTextPrimary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRouter.profileSettings),
            icon: Icon(
              Icons.settings_outlined,
              color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF334155),
            ),
            tooltip: 'Settings',
          ),
        ],
        backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: contextAsync.isLoading && ctx == null
            ? const ListingSkeletonView(itemCount: 3, includeSummary: true)
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ProfileHeaderCard(),
                        const SizedBox(height: 14),

                        // 2-Column Quick Summary Strip (API Wallet Balance + Active Plan)
                        Row(
                          children: [
                            Expanded(
                              child: _QuickStatCard(
                                icon: Icons.account_balance_wallet_outlined,
                                label: StringManager.profileWalletLabel,
                                value: ctx != null
                                    ? '${ctx.apiCreditsLeft} Credits'
                                    : '₹ ${StringManager.profileWalletValue}',
                                actionText: 'API Credits',
                                accentColor: ColorManager.dashboardGreen,
                                isDark: isDark,
                                onTap: () => context.showSnackBar(
                                  ctx != null
                                      ? 'API Wallet Credits: ${ctx.apiCreditsLeft}'
                                      : 'API Wallet Balance: ₹ 0',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _QuickStatCard(
                                icon: Icons.workspace_premium_outlined,
                                label: 'Active Plan',
                                value: ctx?.plan.name ?? 'Enterprise',
                                actionText: 'Upgrade ->',
                                accentColor: const Color(0xFFD97706),
                                isDark: isDark,
                          onTap: () => context.push(AppRouter.subscription),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  const ProfileSupportBox(),
                  const SizedBox(height: 14),

                  ProfileSectionCard(
                    title: 'Personal Information',
                    headerIcon: Icons.person_outline_rounded,
                    children: const [
                      ProfileFieldTile(
                        icon: Icons.person_outline_rounded,
                        label: StringManager.profileNameLabel,
                        value: StringManager.profileNameValue,
                        color: Colors.blue,
                      ),
                      ProfileFieldTile(
                        icon: Icons.badge_outlined,
                        label: StringManager.profileIdLabel,
                        value: StringManager.profileIdValue,
                        color: Colors.purple,
                        copyable: true,
                      ),
                      ProfileFieldTile(
                        icon: Icons.email_outlined,
                        label: StringManager.profileEmailLabel,
                        value: StringManager.profileEmailValue,
                        color: Colors.teal,
                        copyable: true,
                      ),
                      ProfileFieldTile(
                        icon: Icons.phone_outlined,
                        label: StringManager.profileContactLabel,
                        value: StringManager.profileContactValue,
                        color: ColorManager.dashboardGreen,
                        copyable: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  ProfileSectionCard(
                    title: 'Business & Tax Details',
                    headerIcon: Icons.business_rounded,
                    children: const [
                      ProfileFieldTile(
                        icon: Icons.business_rounded,
                        label: StringManager.profileCompanyLabel,
                        value: StringManager.profileCompanyValue,
                        color: Colors.orange,
                      ),
                      ProfileFieldTile(
                        icon: Icons.receipt_long_outlined,
                        label: StringManager.profileGstinLabel,
                        value: StringManager.profileGstinValue,
                        color: Colors.indigo,
                        copyable: true,
                      ),
                      ProfileFieldTile(
                        icon: Icons.credit_card_rounded,
                        label: StringManager.profilePanLabel,
                        value: StringManager.profilePanValue,
                        color: Colors.red,
                        copyable: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  ProfileSectionCard(
                    title: 'Settings & Configurations',
                    headerIcon: Icons.tune_rounded,
                    children: [
                      _buildSettingsTile(
                        context,
                        icon: Icons.person_outline_rounded,
                        title: StringManager.accountSettingsTab,
                        subtitle: StringManager.accountSettingsSubtitle,
                        color: Colors.blue,
                        isDark: isDark,
                        onTap: () => context.push(AppRouter.profileSettings),
                      ),
                      const Divider(height: 1, indent: 48),
                      _buildSettingsTile(
                        context,
                        icon: Icons.business_rounded,
                        title: StringManager.companySettingsTab,
                        subtitle: StringManager.companySettingsSubtitle,
                        color: Colors.orange,
                        isDark: isDark,
                        onTap: () => context.push(AppRouter.companySettings),
                      ),
                      const Divider(height: 1, indent: 48),
                      _buildSettingsTile(
                        context,
                        icon: Icons.description_outlined,
                        title: StringManager.invoiceSettingsTab,
                        subtitle: StringManager.invoiceSettingsSubtitle,
                        color: ColorManager.dashboardGreen,
                        isDark: isDark,
                        onTap: () => context.push(AppRouter.invoiceSettings),
                      ),
                      const Divider(height: 1, indent: 48),
                      _buildSettingsTile(
                        context,
                        icon: Icons.credit_card_rounded,
                        title: StringManager.planBillingTab,
                        subtitle: StringManager.planBillingSubtitle,
                        color: Colors.pink,
                        isDark: isDark,
                        onTap: () => context.push(AppRouter.subscription),
                      ),
                      const Divider(height: 1, indent: 48),
                      _buildSettingsTile(
                        context,
                        icon: Icons.history_rounded,
                        title: StringManager.apiCallHistoryTab,
                        subtitle: StringManager.apiCallHistorySubtitle,
                        color: Colors.indigo,
                        isDark: isDark,
                        onTap: () => context.showSnackBar('Opening API Call History...'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const ProfileActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
      title: Text(
        title,
        style: getBoldStyle(
          fontSize: FontManager.s14,
          color: isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: getRegularStyle(
          fontSize: 11.5,
          color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: Color(0xFF94A3B8),
      ),
      onTap: onTap,
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String actionText;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.actionText,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? ColorManager.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 17, color: accentColor),
                  ),
                  Text(
                    actionText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: getBoldStyle(
                  fontSize: FontManager.s16,
                  color: isDark
                      ? ColorManager.darkTextPrimary
                      : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark
                      ? ColorManager.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
