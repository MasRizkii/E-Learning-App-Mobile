import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_top_bar.dart';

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
  final bool enableAnimation;

  const NotificationsScreen({
    super.key,
    this.enableAnimation = true,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  int _activeFilterIndex = 0; // 0: Semua, 1: Belum Dibaca
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  late List<NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();

    _notifications = SupabaseConfig.client == null
        ? [
            NotificationItem(
              id: 'notif_001',
              title: 'Tugas Telah Dinilai',
              message: 'Tugas Fisika Lanjut & Komputasi Minggu 1 telah dinilai oleh Prof. Ir. Hendra Prasetyo (Nilai: 95/100).',
              time: '15 menit lalu',
              icon: Icons.grade_rounded,
              iconBg: AppColors.primarySubtle,
              iconColor: AppColors.primaryDark,
              isRead: false,
            ),
            NotificationItem(
              id: 'notif_002',
              title: 'Materi Baru Tersedia',
              message: 'Modul Minggu 2: "Akar Persamaan Non-Linear" telah diunggah di Metode Numerik.',
              time: '2 jam lalu',
              icon: Icons.menu_book_rounded,
              iconBg: AppColors.surfaceSunken,
              iconColor: AppColors.textPrimary,
              isRead: false,
            ),
            NotificationItem(
              id: 'notif_003',
              title: 'Pengingat Tenggat Tugas',
              message: 'Batas akhir pengumpulan evaluasi mandiri Kecerdasan Buatan tersisa 24 jam lagi.',
              time: '5 jam lalu',
              icon: Icons.timer_outlined,
              iconBg: AppColors.warningBg,
              iconColor: AppColors.warningText,
              isRead: false,
            ),
            NotificationItem(
              id: 'notif_004',
              title: 'KRS Disetujui Dosen Wali',
              message: 'Rencana studi Semester Ganjil 2026/2027 Anda telah diverifikasi dan disetujui.',
              time: 'Kemarin',
              icon: Icons.verified_outlined,
              iconBg: AppColors.successBg,
              iconColor: AppColors.successText,
              isRead: true,
            ),
            NotificationItem(
              id: 'notif_005',
              title: 'Pengumuman Akademik',
              message: 'Pekan Ujian Tengah Semester (UTS) akan diselenggarakan mulai 26 Oktober 2026.',
              time: '3 hari lalu',
              icon: Icons.campaign_outlined,
              iconBg: AppColors.surfaceSunken,
              iconColor: AppColors.textSecondary,
              isRead: true,
            ),
          ]
        : _buildSubmissionNotifications();

    // 1. Synchronize read status from persistent DatabaseService
    for (var n in _notifications) {
      if (DatabaseService.instance.isNotificationRead(n.id)) {
        n.isRead = true;
      }
    }
    DatabaseService.instance.syncUnreadNotificationIds(_notifications.map((n) => n.id));
    _loadAcademicNotifications();

    // 2. Setup glowing pulsating animation for unread notification cards
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    if (widget.enableAnimation) {
      _glowController.repeat(reverse: true);
    }

    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    );
  }

  List<NotificationItem> _buildSubmissionNotifications() {
    final uid = SupabaseConfig.client?.auth.currentUser?.id;
    final isDosen = AuthService.instance.cachedProfile?.isDosen ?? false;
    final items = <NotificationItem>[];
    for (final s in DatabaseService.instance.currentSubmissions) {
      if (isDosen) {
        if (s.isGraded) continue;
        final id = 'sub_in_${s.id}';
        items.add(
          NotificationItem(
            id: id,
            title: 'Pengumpulan Tugas Baru',
            message: '${s.studentName} telah mengumpulkan tugas pada ${s.courseTitle} (${s.weekLabel}).',
            time: 'Terbaru',
            icon: Icons.assignment_turned_in_rounded,
            iconBg: AppColors.warningBg,
            iconColor: AppColors.warningText,
            isRead: DatabaseService.instance.isNotificationRead(id),
          ),
        );
        continue;
      }
      if (uid != null && !s.isOwnedBy(uid)) continue;
      if (!s.isGraded) continue;
      final id = 'grade_${s.id}';
      items.add(
        NotificationItem(
          id: id,
          title: 'Tugas Telah Dinilai',
          message: 'Tugas ${s.courseTitle} (${s.weekLabel}) memperoleh nilai ${s.gradeDisplay}.',
          time: 'Terbaru',
          icon: Icons.grade_rounded,
          iconBg: AppColors.primarySubtle,
          iconColor: AppColors.primaryDark,
          isRead: DatabaseService.instance.isNotificationRead(id),
        ),
      );
    }
    return items;
  }

  Future<void> _loadAcademicNotifications() async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      final rows = await client
          .from('course_materials')
          .select('id, course_code, course_title, title, is_assignment, deadline, created_at')
          .order('created_at', ascending: false)
          .limit(20);
      if (!mounted) return;

      setState(() {
        final ids = _notifications.map((item) => item.id).toSet();
        for (final row in rows) {
          final id = 'material_${row['id']}';
          if (ids.contains(id)) continue;
          final isAssignment = row['is_assignment'] == true;
          final cleanTitle = (row['title']?.toString() ?? '').replaceAll(' (Ada Tugas)', '').trim();
          _notifications.insert(
            0,
            NotificationItem(
              id: id,
              title: isAssignment ? 'Tugas Baru' : 'Materi Baru Tersedia',
              message: isAssignment
                  ? 'Tugas "$cleanTitle" telah dipublikasikan pada ${row['course_title'] ?? row['course_code']}. ${row['deadline'] != null ? 'Tenggat: ${row['deadline']}.' : ''}'
                  : 'Materi "$cleanTitle" telah diunggah pada ${row['course_title'] ?? row['course_code']}.',
              time: 'Baru saja',
              icon: isAssignment ? Icons.assignment_rounded : Icons.menu_book_rounded,
              iconBg: isAssignment ? AppColors.warningBg : AppColors.primarySubtle,
              iconColor: isAssignment ? AppColors.warningText : AppColors.primaryDark,
              isRead: DatabaseService.instance.isNotificationRead(id),
            ),
          );
        }
        DatabaseService.instance.syncUnreadNotificationIds(_notifications.map((n) => n.id));
      });
    } catch (_) {
      // Static development notifications remain available offline.
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  List<NotificationItem> get _filteredList {
    if (_activeFilterIndex == 1) {
      return _notifications.where((n) => !n.isRead).toList();
    }
    return _notifications;
  }

  void _markAsRead(NotificationItem item) {
    if (item.isRead) return;
    setState(() {
      item.isRead = true;
    });
    // Persist to SharedPreferences via DatabaseService
    DatabaseService.instance.markNotificationAsRead(item.id);
    DatabaseService.instance.syncUnreadNotificationIds(
      _notifications.map((n) => n.id),
    );
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n.isRead = true;
      }
    });
    DatabaseService.instance.markAllNotificationsAsRead(
      _notifications.map((n) => n.id).toList(),
    );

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
      appBar: AppTopBar(
        title: 'Notifikasi',
        subtitle: 'Universitas Wahid Hasyim',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
        trailingActions: [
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

          if (unreadCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenMargin,
                4,
                AppDimensions.screenMargin,
                4,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.primary.withAlpha(80)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ada $unreadCount pesan baru yang belum dibaca. Ketuk pesan untuk menandai sudah dibaca.',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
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
                : AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (context, _) {
                      final glowVal = _glowAnimation.value;

                      return ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.screenMargin,
                          vertical: 8,
                        ),
                        itemCount: _filteredList.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = _filteredList[index];
                          final isUnread = !item.isRead;

                          return Container(
                            decoration: BoxDecoration(
                              color: isUnread ? Colors.white : AppColors.surface,
                              borderRadius: AppDimensions.roundedMd,
                              border: Border.all(
                                color: isUnread
                                    ? AppColors.primary.withAlpha((120 + 130 * glowVal).toInt())
                                    : AppColors.border,
                                width: isUnread ? 1.8 : 1.0,
                              ),
                              boxShadow: isUnread
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withAlpha((35 + 55 * glowVal).toInt()),
                                        blurRadius: 10 + 6 * glowVal,
                                        spreadRadius: 1.0 + 1.2 * glowVal,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: AppDimensions.roundedMd,
                                onTap: () => _markAsRead(item),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: item.iconBg,
                                              borderRadius: AppDimensions.roundedSm,
                                            ),
                                            child: Icon(item.icon, color: item.iconColor, size: 20),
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
                                                          fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                                                          color: AppColors.textPrimary,
                                                        ),
                                                      ),
                                                    ),
                                                    if (isUnread) ...[
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                        decoration: BoxDecoration(
                                                          color: AppColors.error,
                                                          borderRadius: AppDimensions.roundedFull,
                                                        ),
                                                        child: Text(
                                                          'BARU',
                                                          style: AppTypography.labelSm.copyWith(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight.w800,
                                                            fontSize: 9,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                    ],
                                                    Text(
                                                      item.time,
                                                      style: AppTypography.bodySm.copyWith(
                                                        fontSize: 11,
                                                        color: isUnread ? AppColors.primaryDark : AppColors.textSecondary,
                                                        fontWeight: isUnread ? FontWeight.w700 : FontWeight.normal,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  item.message,
                                                  style: AppTypography.bodySm.copyWith(
                                                    color: isUnread ? AppColors.textPrimary : AppColors.textSecondary,
                                                    fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                                                    height: 1.45,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Glowing Pulse Dot
                                          if (isUnread) ...[
                                            const SizedBox(width: 8),
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Container(
                                                width: 9,
                                                height: 9,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors.primary.withAlpha((120 * glowVal).toInt()),
                                                      blurRadius: 6,
                                                      spreadRadius: 2 * glowVal,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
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
