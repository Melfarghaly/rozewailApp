import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/OnBordingModel.dart';

/// Single onboarding page card with animated image and text
class OnboardingPageItem extends StatelessWidget {
  const OnboardingPageItem({
    super.key,
    required this.item,
  });

  final Items item;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _OnboardingImage(imageAsset: item.img, size: size),
          const SizedBox(height: AppSizes.xl),
          if (item.title.isNotEmpty) _OnboardingTitle(title: item.title),
          if (item.title.isNotEmpty) const SizedBox(height: AppSizes.md),
          _OnboardingSubTitle(subtitle: item.subTitle),
        ],
      ),
    );
  }
}

class _OnboardingImage extends StatelessWidget {
  const _OnboardingImage({required this.imageAsset, required this.size});
  final String imageAsset;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width * 0.65,
      height: size.width * 0.65,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipOval(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Image.asset(imageAsset, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _OnboardingTitle extends StatelessWidget {
  const _OnboardingTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.cairo(
        fontSize: AppSizes.fontXl,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.4,
      ),
    );
  }
}

class _OnboardingSubTitle extends StatelessWidget {
  const _OnboardingSubTitle({required this.subtitle});
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle.trim(),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.cairo(
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        height: 1.7,
      ),
    );
  }
}
