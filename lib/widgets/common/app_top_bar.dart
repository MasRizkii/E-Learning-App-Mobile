import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_logo.dart';
import 'notification_bell_button.dart';

/// Unified TopBar component based on the Home (Beranda) header style.
/// Used across screens so every page shares a consistent UNWAHAS top bar.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final String backTooltip;
  final VoidCallback? onChatbotTap;
  final VoidCallback? onNotificationTap;
  final bool showAiButton;
  final bool showNotificationButton;
  final List<Widget>? trailingActions;
  final bool showBottomBorder;
  final bool useSafeArea;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;

  const AppTopBar({
    super.key,
    this.title = 'E-Learning Kampus',
    this.subtitle = 'Universitas Wahid Hasyim',
    this.showBack = false,
    this.onBack,
    this.backTooltip = 'Kembali',
    this.onChatbotTap,
    this.onNotificationTap,
    this.showAiButton = true,
    this.showNotificationButton = true,
    this.trailingActions,
    this.showBottomBorder = true,
    this.useSafeArea = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.backgroundColor = AppColors.surface,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final hasBack = showBack || onBack != null;

    Widget row = Row(
      children: [
        if (hasBack) ...[
          IconButton(
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 18,
            ),
            tooltip: backTooltip,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
          ),
          const SizedBox(width: 6),
        ],
        const AppLogo(size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTypography.labelLg.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  letterSpacing: -0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailingActions != null) ...[
          const SizedBox(width: 8),
          ...trailingActions!,
        ] else ...[
          if (showAiButton)
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: AppColors.primary.withAlpha(80),
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed:
                    onChatbotTap ??
                    () => Navigator.of(context).pushNamed(AppRoutes.chatbot),
                tooltip: 'Tanya Asisten AI UNWAHAS',
                icon: const Icon(
                  Icons.smart_toy_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
            ),
          if (showAiButton && showNotificationButton)
            const SizedBox(width: 8),
          if (showNotificationButton)
            NotificationBellButton(
              boxed: true,
              onTap: onNotificationTap,
            ),
        ],
      ],
    );

    Widget container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(color: AppColors.border, width: 1),
              )
            : null,
      ),
      child: row,
    );

    if (useSafeArea) {
      return Container(
        color: backgroundColor,
        child: SafeArea(
          bottom: false,
          child: container,
        ),
      );
    }

    return container;
  }
}
