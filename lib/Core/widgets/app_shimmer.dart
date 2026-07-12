import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// Shimmer loading card for skeleton screens.
class AppShimmerCard extends StatefulWidget {
  const AppShimmerCard({
    super.key,
    this.height = 120,
    this.width = double.infinity,
    this.borderRadius = AppSizes.radiusLg,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<AppShimmerCard> createState() => _AppShimmerCardState();
}

class _AppShimmerCardState extends State<AppShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? AppColors.darkCard : const Color(0xFFE8ECF0);
    final highlightColor =
        isDark ? const Color(0xFF2C3547) : const Color(0xFFF5F7FA);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                (_animation.value - 1).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 1).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Post card skeleton loader
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppShimmerCard(
                height: AppSizes.avatarMd,
                width: AppSizes.avatarMd,
                borderRadius: AppSizes.radiusRound,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    AppShimmerCard(height: 14, width: 120),
                    SizedBox(height: 6),
                    AppShimmerCard(height: 12, width: 80),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          const AppShimmerCard(height: 14, width: double.infinity),
          const SizedBox(height: 6),
          const AppShimmerCard(height: 14, width: 200),
          const SizedBox(height: AppSizes.md),
          const AppShimmerCard(height: 160),
        ],
      ),
    );
  }
}
