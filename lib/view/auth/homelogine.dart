import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Core/Function/AlertExit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import 'welcome.dart';
import 'widgets/role_card.dart';

class loginhome extends StatelessWidget {
  const loginhome({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => showExitConfirmationDialog(context),
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= AppSizes.tabletMin;
              return isTablet
                  ? _TabletLayout(constraints: constraints)
                  : _MobileLayout(constraints: constraints);
            },
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Mobile Layout
// ──────────────────────────────────────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.constraints});
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Column(
          children: [
            _HeroHeader(width: constraints.maxWidth),
            const SizedBox(height: AppSizes.xl),
            _WelcomeTitle(),
            const SizedBox(height: AppSizes.sm),
            _WelcomeSubtitle(),
            const SizedBox(height: AppSizes.xxl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
              child: Column(
                children: [
                  RoleCard(
                    icon: Icons.school_rounded,
                    title: 'طالب',
                    subtitle: 'دخول عبر حساب الطالب',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Welcome()),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  RoleCard(
                    icon: Icons.person_rounded,
                    title: 'مدرس',
                    subtitle: 'دخول عبر حساب المدرس',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A5F), Color(0xFF1565C0)],
                    ),
                    onTap: () =>
                        Navigator.pushNamed(context, 'LoginTeacher'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xxl),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Tablet Layout
// ──────────────────────────────────────────────────────────────────────────────
class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.constraints});
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left: hero image
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.xxl),
                child: Image.asset('assets/login.png', fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        // Right: content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _WelcomeTitle(),
                const SizedBox(height: AppSizes.sm),
                _WelcomeSubtitle(),
                const SizedBox(height: AppSizes.xxl),
                RoleCard(
                  icon: Icons.school_rounded,
                  title: 'طالب',
                  subtitle: 'دخول عبر حساب الطالب',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Welcome()),
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                RoleCard(
                  icon: Icons.person_rounded,
                  title: 'مدرس',
                  subtitle: 'دخول عبر حساب المدرس',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A5F), Color(0xFF1565C0)],
                  ),
                  onTap: () => Navigator.pushNamed(context, 'LoginTeacher'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Shared Widgets
// ──────────────────────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppSizes.radiusXl),
          bottomRight: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative circles
          Positioned(
            top: -30,
            right: -30,
            child: _DecorativeCircle(size: 120, opacity: 0.08),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: _DecorativeCircle(size: 90, opacity: 0.06),
          ),
          // Logo / image
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: AppSizes.lg),
              Image.asset('assets/login.png', height: 150, fit: BoxFit.contain),
              const SizedBox(height: AppSizes.sm),
              Text(
                'Rozewail',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontXxl,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}

class _WelcomeTitle extends StatelessWidget {
  const _WelcomeTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'مرحبًا بك',
      textAlign: TextAlign.center,
      style: GoogleFonts.cairo(
        fontSize: AppSizes.fontXxl,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

class _WelcomeSubtitle extends StatelessWidget {
  const _WelcomeSubtitle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Text(
        'اختر طريقة الدخول للمنصة',
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontMd,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
        ),
      ),
    );
  }
}
