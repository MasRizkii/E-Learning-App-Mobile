import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';

class NotificationBellButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool boxed;

  const NotificationBellButton({
    super.key,
    this.onTap,
    this.boxed = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: DatabaseService.instance.unreadNotificationCountNotifier,
      builder: (context, unreadCount, _) {
        final hasUnread = unreadCount > 0;
        final iconWidget = Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              hasUnread ? Icons.notifications_active_outlined : Icons.notifications_none_rounded,
              size: boxed ? 20 : 22,
              color: hasUnread ? AppColors.primaryDark : AppColors.textPrimary,
            ),
            if (hasUnread)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        );

        final button = IconButton(
          tooltip: hasUnread ? '$unreadCount notifikasi belum dibaca' : 'Notifikasi',
          icon: iconWidget,
          onPressed: onTap ?? () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        );

        if (!boxed) return button;

        return Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: hasUnread ? AppColors.primarySubtle : AppColors.surface,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: hasUnread ? AppColors.primary.withAlpha(120) : AppColors.border,
            ),
          ),
          child: button,
        );
      },
    );
  }
}
