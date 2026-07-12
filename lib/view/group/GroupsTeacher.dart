import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/GroupTeacher/States.dart';
import '../../Controller/GroupTeacher/cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../data/models/GroupsTeacherModel.dart';
import '../../main.dart';
import '../PostsAndUsers/PostsPage.dart';
import 'GroupSettingsPage.dart';
import 'StudentsInGroupPage.dart';
import 'widgets/group_card.dart';

class GroupssTeacher extends StatefulWidget {
  const GroupssTeacher({super.key});

  @override
  State<GroupssTeacher> createState() => _GroupssTeacherState();
}

class _GroupssTeacherState extends State<GroupssTeacher> {
  int _selectedIndex = 0;
  List<GroupTeacherModel> _cachedGroups = [];

  @override
  void initState() {
    super.initState();
    _loadCachedGroups();
  }

  void _loadCachedGroups() {
    try {
      final json = prefs?.getString('cached_groups') ?? '';
      if (json.isNotEmpty) {
        final List<dynamic> data = jsonDecode(json);
        _cachedGroups =
            data.map((e) => GroupTeacherModel.fromJson(e)).toList();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        context.read<groupTeacherCubit>().fetchgroupsTeacher();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: AppSizes.md),
          _TeacherGroupsHeader(),
          const SizedBox(height: AppSizes.lg),

          BlocConsumer<groupTeacherCubit, groupTeacherStates>(
            listener: (context, state) {
              if (state is groupTeacherSucceslState) {
                final groupsJson = jsonEncode(
                  state.groups.map((g) => g.toJson()).toList(),
                );
                prefs?.setString('cached_groups', groupsJson);
              }
            },
            builder: (context, state) {
              if (state is groupTeacherSucceslState) {
                return _TeacherGroupsList(
                  groups: state.groups,
                  selectedIndex: _selectedIndex,
                  onPageChanged: (i) =>
                      setState(() => _selectedIndex = i),
                );
              } else if (state is groupTeacherfailuerState) {
                return Column(
                  children: [
                    _InlineError(
                      message: state.error,
                      onRetry: () => context
                          .read<groupTeacherCubit>()
                          .fetchgroupsTeacher(),
                    ),
                    if (_cachedGroups.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.md),
                      _TeacherGroupsList(
                        groups: _cachedGroups,
                        selectedIndex: _selectedIndex,
                        onPageChanged: (i) =>
                            setState(() => _selectedIndex = i),
                      ),
                    ],
                  ],
                );
              }
              return const _GroupsLoading();
            },
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
class _TeacherGroupsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        children: [
          Image.asset('assets/img.png', height: 140, fit: BoxFit.contain),
          const SizedBox(height: AppSizes.md),
          Text(
            'المجموعات الدراسية',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontXl,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            'اختر مجموعتك لإدارة المنشورات',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
class _TeacherGroupsList extends StatelessWidget {
  const _TeacherGroupsList({
    required this.groups,
    required this.selectedIndex,
    required this.onPageChanged,
  });

  final List<GroupTeacherModel> groups;
  final int selectedIndex;
  final void Function(int) onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const AppEmptyState(
        message: 'لا توجد مجموعات بعد',
        icon: Icons.groups_rounded,
      );
    }

    final isTablet =
        MediaQuery.of(context).size.width >= AppSizes.tabletMin;

    return Column(
      children: [
        SizedBox(
          height: isTablet ? 260 : 220,
          child: PageView.builder(
            controller: PageController(
              viewportFraction: isTablet ? 0.4 : 0.72,
            ),
            itemCount: groups.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final group = groups[index];
              final scale = selectedIndex == index ? 1.0 : 0.88;
              return TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 300),
                tween: Tween(begin: scale, end: scale),
                curve: Curves.easeOut,
                builder: (_, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: GroupCard(
                  name: group.courseName,
                  teacherName: group.teachername,
                  imageUrl: group.image,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Psots(
                        groupid: group.id,
                        groupName: group.courseName,
                        needApprove: group.needApprove,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSizes.md),
        _GroupIndicators(
          count: groups.length,
          currentIndex: selectedIndex,
        ),
        const SizedBox(height: AppSizes.lg),
        _GroupActions(group: groups[selectedIndex]),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
class _GroupActions extends StatelessWidget {
  const _GroupActions({required this.group});
  final GroupTeacherModel group;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.people_alt_rounded,
                  label: 'طلاب المجموعة',
                  color: AppColors.accent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentsInGroupPage(
                        groupId: group.id,
                        groupName: group.courseName ?? '',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: _ActionButton(
                  icon: Icons.article_rounded,
                  label: 'منشورات المجموعة',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Psots(
                        groupid: group.id,
                        groupName: group.courseName,
                        needApprove: group.needApprove,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          _ActionButton(
            icon: Icons.tune_rounded,
            label: 'إعدادات المجموعة',
            color: AppColors.warning,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupSettingsPage(group: group),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: color.withOpacity(isDark ? 0.15 : 0.1),
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.md,
            horizontal: AppSizes.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontSm,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
class _GroupIndicators extends StatelessWidget {
  const _GroupIndicators({required this.count, required this.currentIndex});
  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : AppColors.primary.withOpacity(0.25),
            borderRadius: BorderRadius.circular(AppSizes.radiusRound),
          ),
        );
      }),
    );
  }
}

class _GroupsLoading extends StatelessWidget {
  const _GroupsLoading();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        children: List.generate(
          2,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.md),
            child: AppShimmerCard(
              height: 180,
              borderRadius: AppSizes.radiusXl,
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: AppColors.error,
              ),
            ),
          ),
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
