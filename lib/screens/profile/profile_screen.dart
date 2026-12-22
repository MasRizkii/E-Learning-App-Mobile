import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_enrollment_model.dart';
import '../../core/models/submission_model.dart';
import '../../core/models/user_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/logout_dialog.dart';
import '../../widgets/profile/profile_menu_item.dart';
import '../../widgets/profile/profile_stat_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _avatarUrl;
  UserModel? _profile;
  int? _activeCourseCount;
  int? _totalSks;
  int? _completedTaskCount;
  bool _isLoading = SupabaseConfig.client != null && AuthService.instance.cachedProfile == null;
  StreamSubscription<List<CourseEnrollmentModel>>? _enrollmentsSubscription;
  StreamSubscription<List<SubmissionModel>>? _submissionsSubscription;

  @override
  void initState() {
    super.initState();
    _profile = AuthService.instance.cachedProfile;
    _avatarUrl = AuthService.instance.resolveAvatarUrl(_profile?.avatarUrl);
    AuthService.instance.profileNotifier.addListener(_onProfileChanged);
    _enrollmentsSubscription = DatabaseService.instance.enrollmentsStream.listen((enrollments) {
      _loadStatsOnly(enrollmentsOverride: enrollments);
    });
    _submissionsSubscription = DatabaseService.instance.submissionsStream.listen((_) {
      _loadStatsOnly();
    });
    _loadProfileData();
  }

  void _onProfileChanged() {
    if (!mounted) return;
    final updated = AuthService.instance.profileNotifier.value;
    final resolvedAvatar = AuthService.instance.resolveAvatarUrl(updated?.avatarUrl);
    setState(() {
      _profile = updated;
      if (resolvedAvatar != null) {
        _avatarUrl = resolvedAvatar;
      }
    });
  }

  @override
  void dispose() {
    AuthService.instance.profileNotifier.removeListener(_onProfileChanged);
    _enrollmentsSubscription?.cancel();
    _submissionsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadStatsOnly({
    List<CourseEnrollmentModel>? enrollmentsOverride,
  }) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    try {
      final enrolledCourses = await DatabaseService.instance.resolveEnrolledCourses(
        enrollmentsOverride ?? DatabaseService.instance.currentEnrollments,
      );
      final totalSks = enrolledCourses.fold<int>(0, (sum, c) => sum + c.sksValue);
      final mySubs = DatabaseService.instance.currentSubmissions.where((s) => s.isOwnedBy(user.id)).length;
      if (mounted) {
        setState(() {
          _activeCourseCount = enrolledCourses.length;
          _totalSks = totalSks;
          _completedTaskCount = mySubs;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadProfileData({bool forceRefreshProfile = false}) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    try {
      final profile = await AuthService.instance.currentProfile(forceRefresh: forceRefreshProfile);
      final enrolledCourses = await DatabaseService.instance.fetchMyEnrolledCourses();
      final totalSks = enrolledCourses.fold<int>(0, (sum, c) => sum + c.sksValue);
      final mySubs = DatabaseService.instance.currentSubmissions.where((s) => s.isOwnedBy(user.id)).length;
      final resolvedAvatar = AuthService.instance.resolveAvatarUrl(profile?.avatarUrl);
      if (mounted) {
        setState(() {
          _profile = profile;
          _activeCourseCount = enrolledCourses.length;
          _totalSks = totalSks;
          _completedTaskCount = mySubs;
          _isLoading = false;
          if (resolvedAvatar != null) _avatarUrl = resolvedAvatar;
        });
      }
    } catch (_) {
      // Fallback defaults remain available when storage or profile query fails.
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showLogoutConfirmationDialog(
      context: context,
      title: 'Keluar dari Akun',
      message: 'Apakah Anda yakin ingin keluar dari akun Anda?',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _profile == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppTopBar(
          title: 'Profil Mahasiswa',
          subtitle: 'Universitas Wahid Hasyim',
        ),
        body: ProfileSkeleton(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppTopBar(
        title: 'Profil Mahasiswa',
        subtitle: 'Universitas Wahid Hasyim',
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
                        child: ClipOval(
                          child: AppNetworkImage(
                            imageUrl: _avatarUrl ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400&auto=format&fit=crop&q=80',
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
                  Text(
                    (_profile?.namaLengkap.isNotEmpty ?? false)
                        ? _profile!.namaLengkap
                        : (SupabaseConfig.client == null ? 'Jordan Pratama' : 'Mahasiswa UNWAHAS'),
                    style: AppTypography.h1.copyWith(fontSize: 22),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Builder(builder: (context) {
                    final authEmail = SupabaseConfig.client?.auth.currentUser?.email?.trim();
                    final effectiveEmail = (authEmail != null && authEmail.isNotEmpty)
                        ? authEmail
                        : ((_profile?.email.isNotEmpty ?? false)
                            ? _profile!.email
                            : (SupabaseConfig.client == null ? 'jordan@universitas.ac.id' : '-'));
                    final effectiveNim = (_profile?.identifierId.isNotEmpty ?? false)
                        ? _profile!.identifierId
                        : (SupabaseConfig.client == null ? 'TIK2023001' : '-');
                    return Column(
                      children: [
                        Text(
                          'NIM: $effectiveNim',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          effectiveEmail,
                          style: AppTypography.bodySm,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  }),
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
                          (_profile?.programStudi.isNotEmpty ?? false)
                              ? _profile!.programStudi
                              : 'Teknik Informatika',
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
                    badgeText: (_activeCourseCount != null && _activeCourseCount! > 0)
                        ? '${_activeCourseCount!} Matkul'
                        : 'KRS Aktif',
                    badgeBg: AppColors.primarySubtle,
                    badgeFg: AppColors.primaryDark,
                    statValue: '${_totalSks ?? (SupabaseConfig.client == null ? 6 : 0)}',
                    statLabel: 'Total KRS',
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceMd),
                Expanded(
                  child: ProfileStatCard(
                    icon: Icons.task_alt_rounded,
                    iconColor: AppColors.success,
                    badgeText: (_completedTaskCount ?? 0) > 0 ? 'Terkumpul' : 'Aktif',
                    badgeBg: AppColors.successBg,
                    badgeFg: AppColors.successText,
                    statValue: '${_completedTaskCount ?? (SupabaseConfig.client == null ? 14 : 0)}',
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
                    onTap: () async {
                      final changed = await Navigator.of(context).pushNamed(AppRoutes.editProfile);
                      if (changed == true) _loadProfileData(forceRefreshProfile: true);
                    },
                  ),
                  const Divider(indent: 52, endIndent: 16),
                  ProfileMenuItem(
                    icon: Icons.notifications_none_rounded,
                    iconBg: AppColors.surfaceSunken,
                    iconColor: AppColors.textPrimary,
                    title: 'Notifikasi',
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.notifications);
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
