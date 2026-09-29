import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/profile/profile_menu_item.dart';
import '../../widgets/profile/profile_stat_card.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.roundedLg,
          ),
          title: Text('Keluar dari Akun', style: AppTypography.h2),
          content: Text(
            'Apakah Anda yakin ingin keluar dari akun Anda?',
            style: AppTypography.bodyMd,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Batal',
                style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                minimumSize: const Size(90, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(
                'Keluar',
                style: AppTypography.labelMd.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profil Mahasiswa', style: AppTypography.h2),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.spaceMd),

            // Profile Header & Avatar Spotlight
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surface, width: 3),
                        ),
                        child: const ClipOval(
                          child: AppNetworkImage(
                            imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400&auto=format&fit=crop&q=80',
                            fit: BoxFit.cover,
                            placeholderIcon: Icons.person_rounded,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Jordan Pratama', style: AppTypography.h1.copyWith(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text('NIM: TIK2023001 • jordan@universitas.ac.id', style: AppTypography.bodySm),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.school_rounded, size: 15, color: AppColors.primaryDark),
                        const SizedBox(width: 6),
                        Text(
                          'Teknik Informatika',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Stat Bento Grid (2 Columns)
            Row(
              children: [
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.auto_stories_rounded,
                    badgeText: 'KRS Aktif',
                    badgeBg: AppColors.primarySubtle,
                    badgeFg: AppColors.primaryDark,
                    statValue: '6',
                    statLabel: 'Mata Kuliah Aktif',
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceMd),
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.task_alt_rounded,
                    iconColor: AppColors.success,
                    badgeText: '94% Selesai',
                    badgeBg: AppColors.successBg,
                    badgeFg: AppColors.successText,
                    statValue: '14',
                    statLabel: 'Tugas Selesai',
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Section 1: Pengaturan Pribadi
            _buildSectionHeader('PENGATURAN PRIBADI'),
            const SizedBox(height: AppDimensions.spaceSm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedMd,
              ),
              child: Column(
                children: [
                  ProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    iconBg: AppColors.primarySubtle,
                    iconColor: AppColors.primaryDark,
                    title: 'Edit Profil',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      );
                    },
                  ),
                  const Divider(indent: 52, endIndent: 16),
                  ProfileMenuItem(
                    icon: Icons.notifications_none_rounded,
                    iconBg: AppColors.surfaceSunken,
                    iconColor: AppColors.textPrimary,
                    title: 'Notifikasi',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Text(
                        '3 Baru',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.errorText,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      );
                    },
                  ),
                  const Divider(indent: 52, endIndent: 16),
                  ProfileMenuItem(
                    icon: Icons.tune_rounded,
                    iconBg: AppColors.surfaceSunken,
                    iconColor: AppColors.textSecondary,
                    title: 'Pengaturan Akun',
                    onTap: () {},
                  ),
                  const Divider(indent: 52, endIndent: 16),
                  ProfileMenuItem(
                    icon: Icons.help_outline_rounded,
                    iconBg: AppColors.surfaceSunken,
                    iconColor: AppColors.textSecondary,
                    title: 'Bantuan & Dukungan',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Section 2: Akademik & Aplikasi
            _buildSectionHeader('AKADEMIK & APLIKASI'),
            const SizedBox(height: AppDimensions.spaceSm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.roundedMd,
              ),
              child: Column(
                children: [
                  ProfileMenuItem(
                    icon: Icons.history_edu_rounded,
                    iconBg: AppColors.primarySubtle,
                    iconColor: AppColors.primaryDark,
                    title: 'Transkrip & KHS Akademik',
                    onTap: () {},
                  ),
                  const Divider(indent: 52, endIndent: 16),
                  ProfileMenuItem(
                    icon: Icons.language_rounded,
                    iconBg: AppColors.surfaceSunken,
                    iconColor: AppColors.textSecondary,
                    title: 'Bahasa Aplikasi',
                    trailing: Text('Bahasa Indonesia', style: AppTypography.bodySm),
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space2Xl),

            // Logout Button
            OutlinedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.errorBg,
                side: BorderSide.none,
                foregroundColor: AppColors.errorText,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppDimensions.roundedFull,
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(
                'Keluar dari Akun',
                style: AppTypography.labelMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorText,
                ),
              ),
            ),

            const SizedBox(height: 12),
            Text(
              'Versi 2.4.1 (Build 820) • Universitas Digital Portal',
              style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 11),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
