import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ShimmerEffect extends StatefulWidget {
  final Widget child;

  const ShimmerEffect({super.key, required this.child});

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect> with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.1, 0.5, 0.9],
            colors: [
              AppColors.surface,
              AppColors.surfaceSunken.withAlpha(240),
              AppColors.surface,
            ],
            transform: _SlidingGradientTransform(slidePercent: _shimmerController.value),
          ).createShader(bounds),
          child: widget.child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (slidePercent * 2 - 1), 0.0, 0.0);
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppDimensions.roundedSm,
    this.shape = BoxShape.rectangle,
  });

  const SkeletonBox.circle({
    super.key,
    required double size,
  })  : width = size,
        height = size,
        borderRadius = null,
        shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: shape == BoxShape.circle ? null : borderRadius,
        shape: shape,
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool bordered;
  final bool clip;

  const _SkeletonCard({
    required this.child,
    this.padding,
    this.bordered = false,
    this.clip = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: bordered ? Border.all(color: AppColors.border) : null,
      ),
      child: child,
    );
  }
}

class _SkeletonList extends StatelessWidget {
  final int itemCount;
  final double gap;
  final IndexedWidgetBuilder itemBuilder;

  const _SkeletonList({
    required this.itemCount,
    required this.gap,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: ListView.separated(
        padding: const EdgeInsets.all(AppDimensions.screenMargin),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: gap),
        itemBuilder: itemBuilder,
      ),
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenMargin,
          vertical: AppDimensions.spaceMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 110, height: 14),
                    SizedBox(height: 6),
                    SkeletonBox(width: 160, height: 22),
                  ],
                ),
                Row(
                  children: [
                    SkeletonBox.circle(size: 38),
                    SizedBox(width: 8),
                    SkeletonBox.circle(size: 38),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceLg),
            const SkeletonBox(width: double.infinity, height: 48),
            const SizedBox(height: AppDimensions.spaceXl),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 130, height: 18),
                SkeletonBox(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 2,
                separatorBuilder: (_, _) => const SizedBox(width: AppDimensions.spaceMd),
                itemBuilder: (_, _) => const SizedBox(
                  width: 230,
                  child: _SkeletonCard(
                    padding: EdgeInsets.all(AppDimensions.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBox(width: 100, height: 16),
                        SkeletonBox(width: 170, height: 16),
                        SkeletonBox(width: 130, height: 12),
                        SkeletonBox(width: 80, height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.space2Xl),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 120, height: 20),
                SkeletonBox(width: 50, height: 18),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(height: AppDimensions.spaceMd),
              itemBuilder: (_, _) => const _SkeletonCard(
                clip: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: double.infinity, height: 120, borderRadius: BorderRadius.zero),
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 60, height: 12),
                          SizedBox(height: 6),
                          SkeletonBox(width: 180, height: 16),
                          SizedBox(height: 6),
                          SkeletonBox(width: 120, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for course list views (e.g. Explore Courses, Dosen Courses).
class CourseListSkeleton extends StatelessWidget {
  final int itemCount;
  const CourseListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return _SkeletonList(
      itemCount: itemCount,
      gap: 16,
      itemBuilder: (_, _) => const _SkeletonCard(
        bordered: true,
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: double.infinity, height: 132, borderRadius: BorderRadius.zero),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 55, height: 20),
                      SizedBox(width: 8),
                      SkeletonBox(width: 110, height: 20),
                      SizedBox(width: 8),
                      SkeletonBox(width: 80, height: 20),
                    ],
                  ),
                  SizedBox(height: 12),
                  SkeletonBox(width: 220, height: 18),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      SkeletonBox.circle(size: 26),
                      SizedBox(width: 8),
                      SkeletonBox(width: 140, height: 14),
                    ],
                  ),
                  SizedBox(height: 12),
                  SkeletonBox(width: double.infinity, height: 48),
                  SizedBox(height: 14),
                  SkeletonBox(width: double.infinity, height: 44),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for course detail screens (banner, metadata, and weekly syllabus).
class CourseDetailSkeleton extends StatelessWidget {
  const CourseDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: double.infinity, height: 220, borderRadius: BorderRadius.zero),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.screenMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 90, height: 22),
                  const SizedBox(height: 10),
                  const SkeletonBox(width: 260, height: 24),
                  const SizedBox(height: 8),
                  const SkeletonBox(width: 180, height: 14),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      SkeletonBox.circle(size: 40),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 130, height: 14),
                          SizedBox(height: 6),
                          SkeletonBox(width: 90, height: 12),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SkeletonBox(width: double.infinity, height: 70),
                  const SizedBox(height: 24),
                  const SkeletonBox(width: 140, height: 18),
                  const SizedBox(height: 14),
                  for (int i = 0; i < 3; i++)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: _SkeletonCard(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SkeletonBox(width: 80, height: 14),
                                SkeletonBox(width: 60, height: 14),
                              ],
                            ),
                            SizedBox(height: 10),
                            SkeletonBox(width: 200, height: 16),
                            SizedBox(height: 6),
                            SkeletonBox(width: double.infinity, height: 12),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for Profile screens (Mahasiswa and Dosen).
class ProfileSkeleton extends StatelessWidget {
  final bool isDosen;
  const ProfileSkeleton({super.key, this.isDosen = false});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.screenMargin),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Center(child: SkeletonBox.circle(size: 90)),
            const SizedBox(height: 16),
            const Center(child: SkeletonBox(width: 170, height: 20)),
            const SizedBox(height: 8),
            const Center(child: SkeletonBox(width: 220, height: 14)),
            const SizedBox(height: 12),
            const Center(child: SkeletonBox(width: 130, height: 24)),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: SkeletonBox(height: 90)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 90)),
              ],
            ),
            const SizedBox(height: 28),
            _SkeletonCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: List.generate(
                  4,
                  (_) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        SkeletonBox.circle(size: 32),
                        SizedBox(width: 14),
                        SkeletonBox(width: 140, height: 16),
                        Spacer(),
                        SkeletonBox(width: 16, height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for student lists or assignment submission cards.
class StudentListSkeleton extends StatelessWidget {
  final int itemCount;
  const StudentListSkeleton({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return _SkeletonList(
      itemCount: itemCount,
      gap: 10,
      itemBuilder: (_, _) => const _SkeletonCard(
        bordered: true,
        padding: EdgeInsets.all(AppDimensions.spaceMd),
        child: Row(
          children: [
            SkeletonBox.circle(size: 42),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 150, height: 16),
                  SizedBox(height: 6),
                  SkeletonBox(width: 180, height: 12),
                ],
              ),
            ),
            SkeletonBox(width: 70, height: 24),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for day/schedule lists.
class ScheduleListSkeleton extends StatelessWidget {
  final int itemCount;
  const ScheduleListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.spaceMd),
            Row(
              children: List.generate(
                6,
                (i) => Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 5 ? 6 : 0),
                    child: const SkeletonBox(height: 38),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < itemCount; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _SkeletonCard(
                  bordered: true,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SkeletonBox(width: 120, height: 14),
                          SkeletonBox(width: 60, height: 14),
                        ],
                      ),
                      SizedBox(height: 10),
                      SkeletonBox(width: 200, height: 18),
                      SizedBox(height: 6),
                      SkeletonBox(width: 160, height: 12),
                      SizedBox(height: 6),
                      SkeletonBox(width: 110, height: 12),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for Dosen Dashboard view.
class DosenDashboardSkeleton extends StatelessWidget {
  const DosenDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SkeletonBox.circle(size: 46),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 160, height: 18),
                    SizedBox(height: 6),
                    SkeletonBox(width: 100, height: 12),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Expanded(child: SkeletonBox(height: 80)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 80)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 80)),
              ],
            ),
            const SizedBox(height: 24),
            const SkeletonBox(width: 130, height: 18),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 110),
            const SizedBox(height: 24),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 150, height: 18),
                SkeletonBox(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < 2; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: SkeletonBox(
                  width: double.infinity,
                  height: 110,
                  borderRadius: AppDimensions.roundedMd,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton typing indicator for Chatbot.
class ChatbotTypingSkeleton extends StatelessWidget {
  final String statusText;

  const ChatbotTypingSkeleton({
    super.key,
    this.statusText = 'Asisten AI sedang berpikir...',
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox.circle(size: 32),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(maxWidth: 260),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    statusText,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SkeletonBox(width: 180, height: 10),
                  const SizedBox(height: 6),
                  const SkeletonBox(width: 120, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
