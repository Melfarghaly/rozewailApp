import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../PostsAndUsers/componentPosts/fullscreen.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.message,
    required this.timeAgo,
    this.title,
    this.imageUrl,
    this.postId,
    this.onTap,
  });

  final String? message;
  final String? timeAgo;
  final String? title;
  final String? imageUrl;
  final int? postId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Soft card background & border colors for Light/Dark themes
    final cardBgColor = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTitleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final textBodyColor = isDark ? AppColors.darkText.withOpacity(0.85) : AppColors.lightText.withOpacity(0.8);
    final textMutedColor = isDark ? AppColors.darkSubText : AppColors.lightSubText;

    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      color: cardBgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        side: BorderSide(color: borderColor, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primary.withOpacity(0.08),
        highlightColor: AppColors.primary.withOpacity(0.04),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main content row (RTL)
              Row(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon indicator (RTL Leading - placed on the right side)
                  _buildNotificationIcon(context),
                  const SizedBox(width: AppSizes.md),

                  // Message details (RTL Middle - expanded space on the left)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      textDirection: TextDirection.rtl,
                      children: [
                        // Display title if available, else a default bold header
                        Text(
                          title != null && title!.isNotEmpty
                              ? title!
                              : (postId != null ? 'تفاعل جديد على منشور' : 'إشعار جديد'),
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontMd,
                            fontWeight: FontWeight.w700,
                            color: textTitleColor,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        
                        // Body message
                        if (message != null && message!.isNotEmpty)
                          Text(
                            message!,
                            textDirection: TextDirection.rtl,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontSm + 0.5,
                              fontWeight: FontWeight.w500,
                              color: textBodyColor,
                              height: 1.4,
                            ),
                          ),
                        
                        const SizedBox(height: 8.0),
                        
                        // Time ago & icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          textDirection: TextDirection.rtl,
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13.0,
                              color: textMutedColor,
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              timeAgo ?? '',
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.cairo(
                                fontSize: AppSizes.fontXs + 0.5,
                                fontWeight: FontWeight.bold,
                                color: textMutedColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Image attachment preview
              if (hasImage) ...[
                const SizedBox(height: AppSizes.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    placeholder: (context, url) => const AppShimmerCard(
                      height: 180,
                      borderRadius: AppSizes.radiusMd,
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 100,
                      color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                      child: Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          color: textMutedColor,
                          size: AppSizes.iconLg,
                        ),
                      ),
                    ),
                    imageBuilder: (context, imageProvider) {
                      return GestureDetector(
                        onDoubleTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullScreenImagePage(
                                imageUrl: imageUrl!,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(BuildContext context) {
    final isPostRelated = postId != null;
    final iconColor = isPostRelated ? AppColors.primary : AppColors.accent;
    final iconBgColor = iconColor.withOpacity(0.08);

    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: iconBgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isPostRelated ? Icons.chat_bubble_outline_rounded : Icons.notifications_active_rounded,
        color: iconColor,
        size: AppSizes.iconMd,
      ),
    );
  }
}
