import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/PostsModel.dart';
import '../componentPosts/fullscreen.dart';

/// Premium post card widget — displays a single post.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onTapComment,
    required this.onTapMore,
    this.showMoreButton = false,
    this.isPending = false,
    this.showPendingBanner = false,
    this.isProcessing = false,
    this.onApprove,
    this.onReject,
    this.onRevoke,
  });

  final PostsModel post;
  final VoidCallback onTapComment;
  final VoidCallback onTapMore;
  final bool showMoreButton;
  final bool isPending;
  final bool showPendingBanner;
  final bool isProcessing;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Opacity(
      opacity: isPending ? 0.82 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: isPending
              ? Border.all(
                  color: const Color(0xFFF07020).withOpacity(0.45), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Pending banner (student view of own post) ────────
            if (showPendingBanner) const _PendingBanner(),

            // ── Header: avatar + name + time + more button ───────
            _PostHeader(
              name: post.ownerName,
              avatar: post.avatar,
              timeAgo: post.timeago,
              isTeacher: post.isteacher == 1,
              teacherReply: post.teachreply,
              onTapMore: onTapMore,
              showMoreButton: showMoreButton,
            ),

            // ── Book info chips ──────────────────────────────────
            if (post.bookName?.name != null ||
                post.bookpage != null ||
                post.qnum != null)
              _BookInfoChips(
                bookName: post.bookName?.name,
                page: post.bookpage?.toString(),
                questionNum: post.qnum,
              ),

            // ── Content text ─────────────────────────────────────
            if (post.content != null && post.content!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.sm,
                ),
                child: Text(
                  post.content!,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontMd,
                    color: theme.colorScheme.onSurface,
                    height: 1.6,
                  ),
                ),
              ),

            // ── Image ────────────────────────────────────────────
            if (post.image != null && post.image!.isNotEmpty)
              _PostImage(imageUrl: post.image!),

            // ── Footer: comment count + comment button ───────────
            _PostFooter(
              commentCount: post.comments?.length ?? 0,
              onTapComment: onTapComment,
            ),

            // ── Approval bar (teacher view of pending post) ──────
            if (onApprove != null || onReject != null)
              _ApprovalBar(
                isProcessing: isProcessing,
                onApprove: onApprove,
                onReject: onReject,
              ),

            // ── Approved bar (teacher can revoke) ────────────────
            if (onRevoke != null)
              _ApprovedBar(
                isProcessing: isProcessing,
                onRevoke: onRevoke!,
              ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Post Header
// ──────────────────────────────────────────────────────────────────────────────
class _PostHeader extends StatelessWidget {
  const _PostHeader({
    required this.name,
    required this.avatar,
    required this.timeAgo,
    required this.isTeacher,
    required this.teacherReply,
    required this.onTapMore,
    required this.showMoreButton,
  });

  final String? name;
  final String? avatar;
  final String? timeAgo;
  final bool isTeacher;
  final bool? teacherReply;
  final VoidCallback onTapMore;
  final bool showMoreButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.sm, AppSizes.md, AppSizes.md, AppSizes.xs,
      ),
      child: Row(
        children: [
          // More button (left side)
          if (showMoreButton)
            IconButton(
              icon: Icon(
                Icons.more_vert_rounded,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
                size: AppSizes.iconMd,
              ),
              onPressed: onTapMore,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          if (showMoreButton) const SizedBox(width: AppSizes.xs),

          const Spacer(),

          // Name + time (right side, RTL)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isTeacher)
                    Container(
                      margin: const EdgeInsets.only(left: AppSizes.xs),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusXs),
                      ),
                      child: Text(
                        'مدرس',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  Text(
                    name ?? 'مستخدم',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontMd,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Teacher reply indicator
                  if (teacherReply == true) ...[
                    Icon(
                      Icons.check_circle_rounded,
                      size:15,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'تم الرد',
                      style: GoogleFonts.cairo(
                        fontSize: AppSizes.fontXs,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                  ],
                  Text(
                    timeAgo ?? '',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontXs,
                      color: theme.colorScheme.onSurface.withOpacity(0.45),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: AppSizes.sm),

          // Avatar
          AppAvatar(
            imageUrl: avatar,
            name: name,
            radius: AppSizes.avatarSm / 2,
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Book Info Chips
// ──────────────────────────────────────────────────────────────────────────────
class _BookInfoChips extends StatelessWidget {
  const _BookInfoChips({this.bookName, this.page, this.questionNum});

  final String? bookName;
  final String? page;
  final String? questionNum;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.xs,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Wrap(
          spacing: AppSizes.sm,
          runSpacing: AppSizes.xs,
          children: [
            if (bookName != null && bookName!.isNotEmpty)
              _InfoChip(
                icon: Icons.menu_book_rounded,
                label: bookName!,
              ),
            if (page != null && page!.isNotEmpty)
              _InfoChip(
                icon: Icons.bookmark_rounded,
                label: 'صفحة $page',
              ),
            if (questionNum != null && questionNum!.isNotEmpty)
              _InfoChip(
                icon: Icons.help_outline_rounded,
                label: 'سؤال $questionNum',
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontXs,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Post Image
// ──────────────────────────────────────────────────────────────────────────────
class _PostImage extends StatelessWidget {
  const _PostImage({required this.imageUrl});
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FullScreenImagePage(imageUrl: imageUrl),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              height: 200,
              color: AppColors.primary.withOpacity(0.05),
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (_, __, ___) => Container(
              height: 100,
              color: AppColors.error.withOpacity(0.05),
              child: const Center(
                child: Icon(Icons.broken_image_rounded, color: AppColors.error),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Post Footer
// ──────────────────────────────────────────────────────────────────────────────
class _PostFooter extends StatelessWidget {
  const _PostFooter({
    required this.commentCount,
    required this.onTapComment,
  });

  final int commentCount;
  final VoidCallback onTapComment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.md, AppSizes.xs, AppSizes.md, AppSizes.md,
      ),
      child: Row(
        children: [
          // Comment button
          InkWell(
            onTap: onTapComment,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: AppSizes.iconSm,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Text(
                    commentCount > 0 ? '$commentCount تعليق' : 'تعليق',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontSm,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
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
}
// ──────────────────────────────────────────────────────────────────────────────
// Pending Banner — shown on student's own pending post
// ──────────────────────────────────────────────────────────────────────────────
class _PendingBanner extends StatelessWidget {
  const _PendingBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: AppSizes.sm),
      decoration: BoxDecoration(
        color: const Color(0xFFF07020).withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg),
        ),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.hourglass_top_rounded,
              size: 15, color: Color(0xFFF07020)),
          const SizedBox(width: 6),
          Text(
            'في انتظار موافقة المدرس',
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontXs,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF07020),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Approval Bar — shown on pending posts for teacher
// ──────────────────────────────────────────────────────────────────────────────
class _ApprovalBar extends StatelessWidget {
  const _ApprovalBar({
    required this.isProcessing,
    required this.onApprove,
    required this.onReject,
  });

  final bool isProcessing;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF07020).withOpacity(0.06),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppSizes.radiusLg),
        ),
        border: Border(
          top: BorderSide(
              color: const Color(0xFFF07020).withOpacity(0.2), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: AppSizes.sm),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // Label
          Expanded(
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                const Icon(Icons.pending_actions_rounded,
                    size: 15, color: Color(0xFFF07020)),
                const SizedBox(width: 5),
                Text(
                  'بانتظار المراجعة',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontXs,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFF07020),
                  ),
                ),
              ],
            ),
          ),
          if (isProcessing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary),
            )
          else ...[
            // Reject button
            _ApprovalBtn(
              label: 'رفض',
              icon: Icons.close_rounded,
              color: AppColors.error,
              onTap: onReject,
            ),
            const SizedBox(width: AppSizes.sm),
            // Approve button
            _ApprovalBtn(
              label: 'قبول',
              icon: Icons.check_rounded,
              color: AppColors.success,
              onTap: onApprove,
            ),
          ],
        ],
      ),
    );
  }
}

class _ApprovalBtn extends StatelessWidget {
  const _ApprovalBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontXs,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ──────────────────────────────────────────────────────────────────────────────
// Approved Bar — shown on approved posts so teacher can revoke
// ──────────────────────────────────────────────────────────────────────────────
class _ApprovedBar extends StatelessWidget {
  const _ApprovedBar({
    required this.isProcessing,
    required this.onRevoke,
  });

  final bool isProcessing;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.06),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppSizes.radiusLg),
        ),
        border: Border(
          top: BorderSide(
              color: AppColors.success.withOpacity(0.18), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: 8),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // Status label
          Expanded(
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 15, color: AppColors.success),
                const SizedBox(width: 5),
                Text(
                  'تمت الموافقة',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontXs,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),

          // Revoke button
          if (isProcessing)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.error),
            )
          else
            GestureDetector(
              onTap: onRevoke,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.08),
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusRound),
                  border: Border.all(
                      color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_reset_rounded,
                        size: 13, color: AppColors.error),
                    const SizedBox(width: 4),
                    Text(
                      'تعليق',
                      style: GoogleFonts.cairo(
                        fontSize: AppSizes.fontXs,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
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
}
