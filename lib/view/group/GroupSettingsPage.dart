import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Core/Constant/links.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/GroupsTeacherModel.dart';
import '../../main.dart';

class GroupSettingsPage extends StatefulWidget {
  final GroupTeacherModel group;

  const GroupSettingsPage({super.key, required this.group});

  @override
  State<GroupSettingsPage> createState() => _GroupSettingsPageState();
}

class _GroupSettingsPageState extends State<GroupSettingsPage> {
  late bool _postAllowed;
  late bool _commentAllowed;
  late bool _needApprove;
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _postAllowed    = widget.group.postStatus    == 1;
    _commentAllowed = widget.group.commentStatus == 1;
    _needApprove    = widget.group.needApprove   == 1;
  }

  void _toggle(String field, bool value) {
    setState(() {
      if (field == 'post')        _postAllowed    = value;
      if (field == 'comment')     _commentAllowed = value;
      if (field == 'needApprove') _needApprove    = value;
      _hasChanges = true;
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final dio = Dio();
      final response = await dio.post(
        '$baseurl/student/updateAppGroup',
        data: {
          'app_group_id'  : widget.group.id,
          'post_status'   : _postAllowed    ? 1 : 0,
          'comment_status': _commentAllowed ? 1 : 0,
          'need_approve'  : _needApprove    ? 1 : 0,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      final data = response.data;
      if (mounted) {
        if (data['success'] == true) {
          final appGroup = data['app_group'];
          widget.group.postStatus    = appGroup['post_status']    ?? (_postAllowed    ? 1 : 0);
          widget.group.commentStatus = appGroup['comment_status'] ?? (_commentAllowed ? 1 : 0);
          widget.group.needApprove   = appGroup['need_approve']   ?? (_needApprove    ? 1 : 0);
          _updateCachedGroup();
          setState(() => _hasChanges = false);
          _showSnack(data['msg'] ?? 'تم التحديث بنجاح', success: true);
        } else {
          _showSnack('حدث خطأ، حاول مرة أخرى');
        }
      }
    } catch (_) {
      if (mounted) _showSnack('تعذّر الاتصال بالخادم');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _updateCachedGroup() {
    try {
      final raw = prefs?.getString('cached_groups') ?? '';
      if (raw.isEmpty) return;
      final List<dynamic> list = jsonDecode(raw);
      final idx = list.indexWhere((e) => e['id'] == widget.group.id);
      if (idx != -1) {
        list[idx]['post_status']    = widget.group.postStatus;
        list[idx]['comment_status'] = widget.group.commentStatus;
        list[idx]['need_approve']   = widget.group.needApprove;
        prefs?.setString('cached_groups', jsonEncode(list));
      }
    } catch (_) {}
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        backgroundColor: success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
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
              'إعدادات المجموعة',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              widget.group.courseName ?? '',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontXs,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.md),
              children: [
                const SizedBox(height: AppSizes.sm),
                _SectionHeader(label: 'صلاحيات الطلاب'),
                const SizedBox(height: AppSizes.sm),
                _PermissionTile(
                  isDark: isDark,
                  icon: Icons.edit_note_rounded,
                  iconColor: AppColors.primary,
                  title: 'السماح بالنشر',
                  subtitle: _postAllowed
                      ? 'الطلاب يستطيعون إضافة منشورات في المجموعة'
                      : 'تم إيقاف النشر — الطلاب لا يستطيعون النشر',
                  value: _postAllowed,
                  onChanged: (v) => _toggle('post', v),
                ),
                const SizedBox(height: AppSizes.sm),
                _PermissionTile(
                  isDark: isDark,
                  icon: Icons.comment_rounded,
                  iconColor: AppColors.accent,
                  title: 'السماح بالتعليق',
                  subtitle: _commentAllowed
                      ? 'الطلاب يستطيعون التعليق على المنشورات'
                      : 'تم إيقاف التعليقات — الطلاب لا يستطيعون التعليق',
                  value: _commentAllowed,
                  onChanged: (v) => _toggle('comment', v),
                ),
                const SizedBox(height: AppSizes.lg),
                _SectionHeader(label: 'مراجعة المنشورات'),
                const SizedBox(height: AppSizes.sm),
                _PermissionTile(
                  isDark: isDark,
                  icon: Icons.approval_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  title: 'مراجعة المنشورات قبل النشر',
                  subtitle: _needApprove
                      ? 'المنشورات تنتظر موافقة المدرس قبل ظهورها للجميع'
                      : 'المنشورات تظهر فوراً دون مراجعة',
                  value: _needApprove,
                  onChanged: (v) => _toggle('needApprove', v),
                ),
                const SizedBox(height: AppSizes.lg),
                _StatusSummary(
                  isDark: isDark,
                  postAllowed: _postAllowed,
                  commentAllowed: _commentAllowed,
                  needApprove: _needApprove,
                ),
              ],
            ),
          ),
          _SaveBar(
            hasChanges: _hasChanges,
            isSaving: _isSaving,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xs,
        vertical: AppSizes.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          const Icon(Icons.settings_rounded, size: 16, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: value
              ? iconColor.withOpacity(0.4)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: value ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: value
                ? iconColor.withOpacity(0.08)
                : Colors.black.withOpacity(isDark ? 0.15 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.md,
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            // Icon badge
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: value
                    ? iconColor.withOpacity(0.12)
                    : (isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(
                icon,
                color: value ? iconColor : theme.colorScheme.onSurface.withOpacity(0.3),
                size: AppSizes.iconMd,
              ),
            ),
            const SizedBox(width: AppSizes.md),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontMd,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontXs,
                      color: value
                          ? iconColor.withOpacity(0.7)
                          : theme.colorScheme.onSurface.withOpacity(0.45),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),

            // Switch
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: iconColor,
              inactiveThumbColor: theme.colorScheme.onSurface.withOpacity(0.3),
              inactiveTrackColor: theme.colorScheme.onSurface.withOpacity(0.1),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({
    required this.isDark,
    required this.postAllowed,
    required this.commentAllowed,
    required this.needApprove,
  });
  final bool isDark;
  final bool postAllowed;
  final bool commentAllowed;
  final bool needApprove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'ملخص الحالة الحالية',
                textDirection: TextDirection.rtl,
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontSm,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.info_outline_rounded,
                  size: 16, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          _StatusRow(
            label: 'النشر',
            allowed: postAllowed,
            icon: Icons.edit_note_rounded,
          ),
          const SizedBox(height: AppSizes.xs),
          _StatusRow(
            label: 'التعليق',
            allowed: commentAllowed,
            icon: Icons.comment_rounded,
          ),
          const SizedBox(height: AppSizes.xs),
          _StatusRow(
            label: 'المراجعة قبل النشر',
            allowed: needApprove,
            icon: Icons.approval_rounded,
            allowedColor: const Color(0xFF7C3AED),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.allowed,
    required this.icon,
    this.allowedColor,
  });
  final String label;
  final bool allowed;
  final IconData icon;
  final Color? allowedColor;

  @override
  Widget build(BuildContext context) {
    final color = allowed
        ? (allowedColor ?? AppColors.success)
        : AppColors.error;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          allowed ? 'مفعّل' : 'موقوف',
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Icon(
          allowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
          size: 16,
          color: color,
        ),
        const SizedBox(width: AppSizes.sm),
        Text(
          label,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(width: 6),
        Icon(icon, size: 16,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
      ],
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.hasChanges,
    required this.isSaving,
    required this.onSave,
  });
  final bool hasChanges;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppSizes.sm,
        AppSizes.xl,
        AppSizes.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        height: AppSizes.buttonHeight,
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: (hasChanges && !isSaving) ? onSave : null,
          icon: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save_rounded, size: 20),
          label: Text(
            isSaving ? 'جاري الحفظ...' : 'حفظ التغييرات',
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              fontWeight: FontWeight.w700,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primary.withOpacity(0.35),
            disabledForegroundColor: Colors.white54,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            elevation: hasChanges ? 3 : 0,
          ),
        ),
      ),
    );
  }
}
