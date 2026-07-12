import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Core/Constant/links.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/StudentInGroupModel.dart';
import '../../main.dart';

class StudentsInGroupPage extends StatefulWidget {
  final int groupId;
  final String groupName;

  const StudentsInGroupPage({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<StudentsInGroupPage> createState() => _StudentsInGroupPageState();
}

class _StudentsInGroupPageState extends State<StudentsInGroupPage> {
  late Future<List<StudentInGroupModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchStudents();
  }

  Future<List<StudentInGroupModel>> _fetchStudents() async {
    final dio = Dio();
    final token = prefs?.getString('token') ?? '';
    final response = await dio.get(
      '$baseurl/student/studentsInGroup',
      queryParameters: {'app_group_id': widget.groupId},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final data = response.data;
    if (data['success'] == true) {
      final List students = data['students'];
      return students.map((e) => StudentInGroupModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              'طلاب المجموعة',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              widget.groupName,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontXs,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<StudentInGroupModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _StudentsLoading();
          }
          if (snapshot.hasError) {
            return _StudentsError(
              onRetry: () => setState(() => _future = _fetchStudents()),
            );
          }
          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return _StudentsEmpty();
          }
          return _StudentsList(
            students: students,
            isDark: isDark,
            groupId: widget.groupId,
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _StudentsList extends StatelessWidget {
  const _StudentsList({
    required this.students,
    required this.isDark,
    required this.groupId,
  });
  final List<StudentInGroupModel> students;
  final bool isDark;
  final int groupId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CountBanner(count: students.length, isDark: isDark),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.md,
              AppSizes.sm,
              AppSizes.md,
              AppSizes.xl,
            ),
            itemCount: students.length,
            itemBuilder: (_, i) => _StudentCard(
              student: students[i],
              index: i + 1,
              isDark: isDark,
              groupId: groupId,
            ),
          ),
        ),
      ],
    );
  }
}

class _CountBanner extends StatelessWidget {
  const _CountBanner({required this.count, required this.isDark});
  final int count;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xl,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primary.withOpacity(0.15),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'إجمالي الطلاب: $count طالب',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          const Icon(Icons.groups_rounded, color: AppColors.primary, size: 20),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _StudentCard extends StatefulWidget {
  const _StudentCard({
    required this.student,
    required this.index,
    required this.isDark,
    required this.groupId,
  });
  final StudentInGroupModel student;
  final int index;
  final bool isDark;
  final int groupId;

  @override
  State<_StudentCard> createState() => _StudentCardState();
}

class _StudentCardState extends State<_StudentCard> {
  late bool _enablePost;
  late bool _enableComment;
  bool _isUpdating = false;
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    _enablePost = widget.student.enablePost;
    _enableComment = widget.student.enableComment;
  }

  bool get _hasRestriction => !_enablePost || !_enableComment;
  bool get _isBusy => _isUpdating || _isFetching;

  Future<void> _updateStatus(bool enablePost, bool enableComment) async {
    setState(() => _isUpdating = true);
    try {
      final dio = Dio();
      final token = prefs?.getString('token') ?? '';
      final response = await dio.get(
        '$baseurl/student/updateStudentGroupStatus',
        data: {
          'app_group_id': widget.groupId,
          'st_id': widget.student.stId,
          'enable_post': enablePost ? 1 : 0,
          'enable_comment': enableComment ? 1 : 0,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      if (response.data['success'] == true) {
        setState(() {
          _enablePost = enablePost;
          _enableComment = enableComment;
        });
        if (mounted) {
          _showSnackBar(
            message: response.data['msg'] ?? 'تم التحديث بنجاح',
            isSuccess: true,
          );
        }
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(message: 'حدث خطأ، حاول مرة أخرى', isSuccess: false);
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  void _showSnackBar({required String message, required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.cairo(color: Colors.white),
          textDirection: TextDirection.rtl,
        ),
        backgroundColor:
            isSuccess ? const Color(0xFF388E3C) : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  Future<void> _openPermissionsSheet() async {
    setState(() => _isFetching = true);
    try {
      final dio = Dio();
      final token = prefs?.getString('token') ?? '';
      final response = await dio.get(
        '$baseurl/student/getStudentGroupStatus',
        data: {
          'app_group_id': widget.groupId,
          'st_id': widget.student.stId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      if (response.data['success'] == true) {
        final group = response.data['app_group'];
        _enablePost = (group['enable_post'] ?? 1) == 1;
        _enableComment = (group['enable_comment'] ?? 1) == 1;
      }
    } catch (_) {
      // fallback to current local state silently
    } finally {
      if (mounted) setState(() => _isFetching = false);
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PermissionsSheet(
        studentName: widget.student.stName,
        enablePost: _enablePost,
        enableComment: _enableComment,
        onSave: (post, comment) {
          Navigator.pop(context);
          _updateStatus(post, comment);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = (widget.student.groupDays ?? '')
        .split(',')
        .where((d) => d.trim().isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: _hasRestriction
              ? AppColors.error.withOpacity(0.4)
              : (widget.isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(widget.isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            // ── Avatar ──────────────────────────────────────────────────────
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Center(
                child: Text(
                  '${widget.index}',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontMd,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.md),

            // ── Info ────────────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    widget.student.stName,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontMd,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (widget.student.groupName != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          widget.student.groupName!,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.school_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Restriction badges (shown only when there's a ban)
                  if (_hasRestriction) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!_enablePost)
                          _RestrictionBadge(
                            label: 'محظور من البوستات',
                            icon: Icons.article_outlined,
                          ),
                        if (!_enablePost && !_enableComment)
                          const SizedBox(width: 6),
                        if (!_enableComment)
                          _RestrictionBadge(
                            label: 'محظور من التعليقات',
                            icon: Icons.comment_outlined,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],

                  if (days.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ...days.map((d) => _DayChip(day: d)),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color:
                              theme.colorScheme.onSurface.withOpacity(0.45),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),

            // ── Permissions button ───────────────────────────────────────────
            _isBusy
                ? const SizedBox(
                    width: 36,
                    height: 36,
                    child: Padding(
                      padding: EdgeInsets.all(6),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : Tooltip(
                    message: 'صلاحيات الطالب',
                    child: InkWell(
                      onTap: _openPermissionsSheet,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusMd),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _hasRestriction
                              ? AppColors.error.withOpacity(0.1)
                              : AppColors.primary.withOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 20,
                          color: _hasRestriction
                              ? AppColors.error
                              : AppColors.primary,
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

// ──────────────────────────────────────────────────────────────────────────────

class _RestrictionBadge extends StatelessWidget {
  const _RestrictionBadge({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.error,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, size: 11, color: AppColors.error),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day});
  final String day;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
      ),
      child: Text(
        day.trim(),
        style: GoogleFonts.cairo(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _PermissionsSheet extends StatefulWidget {
  const _PermissionsSheet({
    required this.studentName,
    required this.enablePost,
    required this.enableComment,
    required this.onSave,
  });
  final String studentName;
  final bool enablePost;
  final bool enableComment;
  final void Function(bool enablePost, bool enableComment) onSave;

  @override
  State<_PermissionsSheet> createState() => _PermissionsSheetState();
}

class _PermissionsSheetState extends State<_PermissionsSheet> {
  late bool _enablePost;
  late bool _enableComment;

  @override
  void initState() {
    super.initState();
    _enablePost = widget.enablePost;
    _enableComment = widget.enableComment;
  }

  bool get _hasChanges =>
      _enablePost != widget.enablePost ||
      _enableComment != widget.enableComment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 8,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'صلاحيات الطالب',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.studentName,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              color: theme.colorScheme.onSurface.withOpacity(0.55),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: theme.colorScheme.onSurface.withOpacity(0.1)),
          const SizedBox(height: 12),

          // Post permission tile
          _PermissionTile(
            icon: Icons.article_rounded,
            label: 'السماح بنشر البوستات',
            activeLabel: 'مسموح بالنشر',
            inactiveLabel: 'محظور من النشر',
            value: _enablePost,
            onChanged: (v) => setState(() => _enablePost = v),
          ),
          const SizedBox(height: 10),

          // Comment permission tile
          _PermissionTile(
            icon: Icons.comment_rounded,
            label: 'السماح بالتعليقات',
            activeLabel: 'مسموح بالتعليق',
            inactiveLabel: 'محظور من التعليق',
            value: _enableComment,
            onChanged: (v) => setState(() => _enableComment = v),
          ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _hasChanges
                  ? () => widget.onSave(_enablePost, _enableComment)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withOpacity(0.3),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                elevation: 0,
              ),
              child: Text(
                'حفظ التغييرات',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.label,
    required this.activeLabel,
    required this.inactiveLabel,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final String activeLabel;
  final String inactiveLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  static const _green = Color(0xFF388E3C);

  @override
  Widget build(BuildContext context) {
    final color = value ? _green : AppColors.error;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: SwitchListTile.adaptive(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        secondary: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        title: Text(
          label,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          value ? activeLabel : inactiveLabel,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: _green,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _StudentsLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.md),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.sm),
        child: AppShimmerCard(height: 80, borderRadius: AppSizes.radiusLg),
      ),
    );
  }
}

class _StudentsError extends StatelessWidget {
  const _StudentsError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.error),
          const SizedBox(height: AppSizes.md),
          Text(
            'تعذّر تحميل بيانات الطلاب',
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentsEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_off_rounded,
              size: 64, color: AppColors.primary.withOpacity(0.3)),
          const SizedBox(height: AppSizes.md),
          Text(
            'لا يوجد طلاب في هذه المجموعة',
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}
