import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// SnackBar helper — replaces the old showSnackbar function globally
void showAppSnackBar(
  BuildContext context, {
  required String message,
  bool isError = true,
  bool isSuccess = false,
  Duration duration = const Duration(seconds: 3),
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  Color bgColor;
  Color textColor;
  IconData icon;

  if (isSuccess) {
    bgColor = isDark
        ? AppColors.success.withOpacity(0.15)
        : AppColors.success.withOpacity(0.1);
    textColor = AppColors.success;
    icon = Icons.check_circle_rounded;
  } else if (isError) {
    bgColor = isDark
        ? AppColors.error.withOpacity(0.15)
        : AppColors.error.withOpacity(0.1);
    textColor = AppColors.error;
    icon = Icons.error_rounded;
  } else {
    bgColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    textColor = isDark ? AppColors.darkText : AppColors.lightText;
    icon = Icons.info_rounded;
  }

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? AppColors.darkCard : AppColors.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(color: bgColor, width: 1.5),
        ),
        margin: const EdgeInsets.all(AppSizes.md),
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              Icon(icon, color: textColor, size: AppSizes.iconMd),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.cairo(
                    color: textColor,
                    fontSize: AppSizes.fontSm,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        showCloseIcon: true,
        closeIconColor: textColor,
      ),
    );
}

/// Circular avatar with cached network image and fallback initials
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.radius = AppSizes.avatarSm,
  });

  final String? imageUrl;
  final String? name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(imageUrl!),
        backgroundColor: AppColors.primaryLight.withOpacity(0.2),
        onBackgroundImageError: (_, __) {},
      );
    }
    // Fallback: initials avatar
    final initial =
        (name != null && name!.isNotEmpty) ? name![0].toUpperCase() : '؟';
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary.withOpacity(0.15),
      child: Text(
        initial,
        style: GoogleFonts.cairo(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Section header with optional trailing action
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.onActionTap,
    this.actionLabel,
  });

  final String title;
  final VoidCallback? onActionTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (onActionTap != null && actionLabel != null)
            TextButton(
              onPressed: onActionTap,
              child: Text(
                actionLabel!,
                style: GoogleFonts.cairo(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: AppSizes.fontSm,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Glass morphism container
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = AppSizes.radiusXl,
    this.padding,
    this.margin,
    this.blur = 10.0,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.glassDark : AppColors.glassLight,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
