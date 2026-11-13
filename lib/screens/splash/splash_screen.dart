import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/common/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _glowAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 2-second delay before navigating to Login
    _navigationTimer = Timer(const Duration(seconds: 2), () async {
      dynamic profile;
      try {
        profile = await AuthService.instance.currentProfile();
        if (profile != null) {
          await DatabaseService.instance.reloadForCurrentUser();
        }
      } catch (_) {}
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        profile == null
            ? AppRoutes.login
            : (profile.isDosen ? AppRoutes.dosenHome : AppRoutes.mainNavigation),
        (route) => false,
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenMargin,
            vertical: AppDimensions.space2Xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Minimalist Bar Indicator
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Center Brand Identity
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated Glow Anchor with Logo
                  AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 112 * _glowAnimation.value,
                            height: 112 * _glowAnimation.value,
                            decoration: BoxDecoration(
                              color: AppColors.primarySubtle.withAlpha(160),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const AppLogo(size: 88),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: AppDimensions.space2Xl),

                  // Brand Text Hierarchy
                  Text(
                    'E-Learning Kampus',
                    style: AppTypography.headlineLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Universitas Wahid Hasyim • Semarang',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              // Bottom Status & Bouncing Dots Preloader
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 3 Animated Dots
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final delay = index * 0.25;
                          final value = ((_pulseController.value + delay) % 1.0);
                          final scale = 0.6 + (0.5 * (1.0 - (value - 0.5).abs() * 2));

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: 8 * scale,
                            height: 8 * scale,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Memuat sistem...',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 0.3,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'v1.0.0',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.textTertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Universitas Wahid Hasyim (UNWAHAS)',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
