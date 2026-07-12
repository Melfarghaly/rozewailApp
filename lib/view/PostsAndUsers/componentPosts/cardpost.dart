import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import 'fullscreen.dart';

class CardPost extends StatelessWidget {
  const CardPost({
    super.key,
    this.isteacher,
    required this.content,
    this.image,
    this.ontapcomment,
    required this.studenName,
    required this.timeago,
    this.numcomments,
    this.ontapIconcomment,
    this.bookname,
    this.bookpage,
    this.qnum,
    this.avatar,
    this.teacherreplay,
    this.onPressed,
  });

  final String? content;
  final String? image;
  final int? isteacher;
  final VoidCallback? ontapcomment;
  final VoidCallback? ontapIconcomment;
  final String? studenName;
  final String? timeago;
  final int? numcomments;
  final String? bookname;
  final String? avatar;
  final int? bookpage;
  final String? qnum;
  final bool? teacherreplay;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withOpacity(0.6);

    final hasImage = image != null && image!.isNotEmpty && image != "-";

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Card(
            elevation: 0,
            color: cardBgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              side: BorderSide(color: borderColor, width: 1.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header: Avatar + User Info + Actions ──────────
                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      // Avatar
                      avatar == null || avatar!.isEmpty
                          ? CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              child: Icon(Icons.person_rounded, size: 22, color: AppColors.primary),
                            )
                          : CircleAvatar(
                              radius: 22,
                              backgroundImage: NetworkImage(avatar!),
                            ),
                      const SizedBox(width: AppSizes.sm),
                      
                      // Name & Timeago
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          textDirection: TextDirection.rtl,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              textDirection: TextDirection.rtl,
                              children: [
                                Text(
                                  studenName ?? 'مستخدم',
                                  textDirection: TextDirection.rtl,
                                  style: GoogleFonts.cairo(
                                    fontSize: AppSizes.fontMd,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                    height: 1.25,
                                  ),
                                ),
                                if (isteacher == 1) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.primary,
                                    size: 16,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              timeago ?? '',
                              style: GoogleFonts.cairo(
                                fontSize: AppSizes.fontXs,
                                color: subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Menu Actions Button
                      if (onPressed != null)
                        IconButton(
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: subTextColor,
                          ),
                          onPressed: onPressed,
                        ),
                    ],
                  ),
                  const Divider(height: 24),

                  // ── Content Text ──────────
                  if (content != null && content!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.md),
                      child: SelectableText(
                        content!,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.cairo(
                          fontSize: AppSizes.fontSm + 1.0,
                          color: textColor.withOpacity(0.9),
                          height: 1.5,
                        ),
                      ),
                    ),

                  // ── Metadata Chips ──────────
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      spacing: AppSizes.sm,
                      runSpacing: AppSizes.xs,
                      children: [
                        if (bookname != null && bookname!.isNotEmpty)
                          _buildChip(
                            icon: Icons.menu_book_rounded,
                            label: bookname!,
                          ),
                        if (bookpage != null)
                          _buildChip(
                            icon: Icons.bookmark_rounded,
                            label: 'صفحة ${bookpage.toString()}',
                          ),
                        if (qnum != null && qnum!.isNotEmpty)
                          _buildChip(
                            icon: Icons.help_outline_rounded,
                            label: 'سؤال $qnum',
                          ),
                      ],
                    ),
                  ),

                  // ── Image Attachment ──────────
                  if (hasImage) ...[
                    const SizedBox(height: AppSizes.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      child: CachedNetworkImage(
                        imageUrl: image!,
                        placeholder: (_, __) => Container(
                          height: 180,
                          color: isDark ? AppColors.darkSurface : Colors.grey[100],
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 100,
                          color: AppColors.error.withOpacity(0.05),
                          child: const Center(
                            child: Icon(Icons.broken_image_rounded, color: AppColors.error),
                          ),
                        ),
                        imageBuilder: (context, imageProvider) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FullScreenImagePage(
                                    imageUrl: image!,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              height: 200,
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
                  const SizedBox(height: AppSizes.md),

                  // ── Action Footer ──────────
                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      // Comment Button
                      InkWell(
                        onTap: ontapIconcomment,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            textDirection: TextDirection.rtl,
                            children: [
                              const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 18.0,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                numcomments != null ? '${numcomments.toString()} تعليق' : '0 تعليق',
                                style: GoogleFonts.cairo(
                                  fontSize: AppSizes.fontSm,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),

                      // Write Comment quick shortcut area
                      if (ontapcomment != null)
                        InkWell(
                          onTap: ontapcomment,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 8.0),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurface : const Color(0xFFF1F3F5),
                              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                              border: Border.all(
                                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              ),
                            ),
                            child: Text(
                              "اكتب تعليقاً...",
                              style: GoogleFonts.cairo(
                                fontSize: AppSizes.fontSm,
                                color: subTextColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // "Answered" Ribbon Indicator (top right angle)
          if (teacherreplay == true)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: 2.0),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusXs),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      "تمت الإجابة",
                      style: GoogleFonts.cairo(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontXs + 0.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
