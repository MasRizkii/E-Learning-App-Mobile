import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/models/course_model.dart';
import '../../core/models/user_model.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_top_bar.dart';
import '../../widgets/common/home_skeleton.dart';
import '../../widgets/common/logout_dialog.dart';
import '../../widgets/common/status_popup.dart';

class DosenProfileScreen extends StatefulWidget {
  final List<CourseModel> courses;
  const DosenProfileScreen({super.key, this.courses = const []});

  @override
  State<DosenProfileScreen> createState() => _DosenProfileScreenState();
}

class _DosenProfileScreenState extends State<DosenProfileScreen> {
  String? _avatarUrl;
  UserModel? _profile;
  bool _isLoading = SupabaseConfig.client != null && AuthService.instance.cachedProfile == null;

  @override
  void initState() {
    super.initState();
    _profile = AuthService.instance.cachedProfile;
    _avatarUrl = AuthService.instance.resolveAvatarUrl(_profile?.avatarUrl);
    _loadProfile();
  }

  Future<void> _loadProfile({bool forceRefresh = false}) async {
    final client = SupabaseConfig.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final profile = await AuthService.instance.currentProfile(forceRefresh: forceRefresh);
      final resolvedAvatar = AuthService.instance.resolveAvatarUrl(profile?.avatarUrl);
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
          if (resolvedAvatar != null) _avatarUrl = resolvedAvatar;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showLogoutConfirmationDialog(
      context: context,
      title: 'Keluar dari Akun Dosen',
      message: 'Apakah Anda yakin ingin keluar dari akun ini?',
    );
  }

  static const _topBar = AppTopBar(
    title: 'Profil Pengajar',
    subtitle: 'Universitas Wahid Hasyim',
    useSafeArea: false,
  );

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _profile == null) {
      return Container(
        color: AppColors.background,
        width: double.infinity,
        height: double.infinity,
        child: const Column(
          children: [
            _topBar,
            Expanded(child: ProfileSkeleton(isDosen: true)),
          ],
        ),
      );
    }

    return Container(
      color: AppColors.background,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _topBar,
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppDimensions.spaceMd),

              // Profile Avatar Spotlight with Verified Badge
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
                        Icons.verified_rounded,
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
                    : 'Dr. Budi Utomo, S.T., M.Kom.',
                style: AppTypography.h1.copyWith(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Builder(builder: (context) {
                final authEmail = SupabaseConfig.client?.auth.currentUser?.email?.trim();
                final effectiveEmail = (authEmail != null && authEmail.isNotEmpty)
                    ? authEmail
                    : ((_profile?.email.isNotEmpty ?? false)
                        ? _profile!.email
                        : 'budi.utomo@universitas.ac.id');
                final effectiveNidn = (_profile?.identifierId.isNotEmpty ?? false)
                    ? _profile!.identifierId
                    : '0012345678';
                return Column(
                  children: [
                    Text(
                      'NIDN: $effectiveNidn',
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: AppDimensions.roundedFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      (_profile?.programStudi.isNotEmpty ?? false)
                          ? 'Dosen ${_profile!.programStudi}'
                          : 'Dosen Teknik Informatika',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Stats Bento Grid
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle,
                                  borderRadius: AppDimensions.roundedSm,
                                ),
                                child: const Icon(Icons.menu_book_rounded, size: 18, color: AppColors.primaryDark),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Text(
                                  'Ganjil 26/27',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text('${widget.courses.length}', style: AppTypography.h1.copyWith(fontSize: 26)),
                          const SizedBox(height: 2),
                          Text('Kelas Aktif', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceLg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle,
                                  borderRadius: AppDimensions.roundedSm,
                                ),
                                child: const Icon(Icons.groups_rounded, size: 18, color: AppColors.primaryDark),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.successBg,
                                  borderRadius: AppDimensions.roundedFull,
                                ),
                                child: Text(
                                  'Aktif',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.successText,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${widget.courses.fold<int>(0, (sum, c) => sum + c.studentCount)}',
                            style: AppTypography.h1.copyWith(fontSize: 26),
                          ),
                          const SizedBox(height: 2),
                          Text('Total Mahasiswa', style: AppTypography.bodySm.copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.space2Xl),

              // Menu Group
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PENGATURAN AKADEMIK & KELAS',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSm),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.person_outline_rounded,
                      title: 'Edit Data Pengajar',
                      onTap: () async {
                        final changed = await Navigator.of(context).pushNamed(AppRoutes.editProfile);
                        if (changed == true) _loadProfile(forceRefresh: true);
                      },
                    ),
                    const Divider(indent: 52, endIndent: 16),
                    _buildMenuItem(
                      icon: Icons.notifications_none_rounded,
                      title: 'Pusat Pemberitahuan',
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.notifications);
                      },
                    ),
                    const Divider(indent: 52, endIndent: 16),
                    _buildMenuItem(
                      icon: Icons.import_contacts_rounded,
                      title: 'Panduan Kurikulum & Silabus',
                      onTap: () {
                        showAppStatusPopup(
                          context: context,
                          title: 'Panduan Kurikulum & Silabus',
                          message: 'Dokumen panduan kurikulum & penyusunan silabus UNWAHAS tersedia di portal akademik kampus.',
                          type: AppStatusPopupType.info,
                        );
                      },
                    ),
                    const Divider(indent: 52, endIndent: 16),
                    _buildMenuItem(
                      icon: Icons.help_outline_rounded,
                      title: 'Layanan Bantuan Dosen',
                      onTap: () {
                        showAppStatusPopup(
                          context: context,
                          title: 'Layanan Bantuan Dosen',
                          message: 'Helpdesk TI Kampus: support@universitas.ac.id',
                          type: AppStatusPopupType.info,
                        );
                      },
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
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: Text(
                  'Keluar dari Akun Dosen',
                  style: AppTypography.labelMd.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.errorText,
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Text(
                'Portal Dosen v1.0.0 • Universitas Digital System',
                style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 11),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    ],
  ),
);
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: AppColors.primaryDark),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
