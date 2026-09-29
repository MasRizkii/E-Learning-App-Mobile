import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _activeFilterIndex = 0; // 0: Semua, 1: Belum Dibaca

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Tugas Telah Dinilai',
      message: 'Tugas Fisika Lanjut & Komputasi Minggu 1 telah dinilai oleh Prof. Ir. Hendra Prasetyo (Nilai: 95/100).',
      time: '15 menit lalu',
      icon: Icons.grade_rounded,
      iconBg: AppColors.primarySubtle,
      iconColor: AppColors.primaryDark,
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'Materi Baru Tersedia',
      message: 'Modul Minggu 2: "Akar Persamaan Non-Linear" telah diunggah di Metode Numerik.',
      time: '2 jam lalu',
      icon: Icons.menu_book_rounded,
      iconBg: AppColors.surfaceSunken,
      iconColor: AppColors.textPrimary,
      isRead: false,
    ),
    NotificationItem(
      id: '3',
      title: 'Pengingat Tenggat Tugas',
      message: 'Batas akhir pengumpulan evaluasi mandiri Kecerdasan Buatan tersisa 24 jam lagi.',
      time: '5 jam lalu',
      icon: Icons.timer_outlined,
      iconBg: AppColors.warningBg,
      iconColor: AppColors.warningText,
      isRead: false,
    ),
    NotificationItem(
      id: '4',
      title: 'KRS Disetujui Dosen Wali',
      message: 'Rencana studi Semester Ganjil 2026/2027 Anda telah diverifikasi dan disetujui.',
      time: 'Kemarin',
      icon: Icons.verified_outlined,
      iconBg: AppColors.successBg,
      iconColor: AppColors.successText,
      isRead: true,
    ),
    NotificationItem(
      id: '5',
      title: 'Pengumuman Akademik',
      message: 'Pekan Ujian Tengah Semester (UTS) akan diselenggarakan mulai 26 Oktober 2026.',
      time: '3 hari lalu',
      icon: Icons.campaign_outlined,
      iconBg: AppColors.surfaceSunken,
      iconColor: AppColors.textSecondary,
      isRead: true,
    ),
  ];

  List<NotificationItem> get _filteredList {
    if (_activeFilterIndex == 1) {
      return _notifications.where((n) => !n.isRead).toList();
    }
    return _notifications;
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n.isRead = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi telah ditandai sebagai dibaca.'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Notifikasi', style: AppTypography.h2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Tandai Dibaca',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(index: 0, label: 'Semua (${_notifications.length})'),
                const SizedBox(width: 8),
                _buildFilterChip(index: 1, label: 'Belum Dibaca ($unreadCount)'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Notification List
          Expanded(
            child: _filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications_off_outlined, size: 48, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text('Tidak ada notifikasi', style: AppTypography.h2.copyWith(fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('Semua informasi akademik Anda sudah terbaca.', style: AppTypography.bodySm),
                      ],
                    ),
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin, vertical: 8),
                    itemCount: _filteredList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _filteredList[index];

                      return Container(
                        decoration: BoxDecoration(
                          color: item.isRead ? AppColors.surface : AppColors.surface,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(
                            color: item.isRead ? AppColors.border : AppColors.primary.withAlpha(80),
                            width: item.isRead ? 1.0 : 1.5,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: AppDimensions.roundedMd,
                            onTap: () {
                              setState(() {
                                item.isRead = true;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(AppDimensions.spaceMd),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Icon Badge
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: item.iconBg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(item.icon, size: 20, color: item.iconColor),
                                  ),
                                  const SizedBox(width: 12),

                                  // Content
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: AppTypography.labelMd.copyWith(
                                                  fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              item.time,
                                              style: AppTypography.bodySm.copyWith(
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.message,
                                          style: AppTypography.bodySm.copyWith(
                                            color: item.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                            height: 1.45,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Unread Visual Indicator (Mint Green Dot)
                                  if (!item.isRead) ...[
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({required int index, required String label}) {
    final isSelected = _activeFilterIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeFilterIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: AppDimensions.roundedFull,
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
