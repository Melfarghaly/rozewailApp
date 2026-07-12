import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zewail_community/Controller/unreadcupit/Cubit.dart';

import '../../Controller/groups/Cubit/cubit.dart';
import '../../Controller/groups/Cubit/states.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../data/models/Groups_model.dart';
import '../../main.dart';
import '../PostsAndUsers/PostsPage.dart';
import 'widgets/group_card.dart';

class Groupss extends StatefulWidget {
  const Groupss({super.key});

  @override
  State<Groupss> createState() => _GroupsState();
}

class _GroupsState extends State<Groupss> {
  int _selectedIndex = 0;
  List<GroupModel> _cachedGroups = [];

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
            data.map((e) => GroupModel.fromJson(e)).toList();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        context.read<groupCubit>().fetchgroups();
       context.read<unreadCubit>().fetchUnreadnotif();

      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: AppSizes.md),

          // ── Header ──────────────────────────────────────────────
          _GroupsHeader(),

          const SizedBox(height: AppSizes.lg),

          // ── Groups carousel / grid ──────────────────────────────
          BlocConsumer<groupCubit, groupStates>(
            listener: (context, state) {
              if (state is groupSucceslState) {
                final groupsJson = jsonEncode(
                  state.groups.map((g) => g.toJson()).toList(),
                );
                prefs?.setString('cached_groups', groupsJson);
              }
            },
            builder: (context, state) {
              if (state is groupSucceslState) {
                return _GroupsList(
                  groups: state.groups,
                  selectedIndex: _selectedIndex,
                  onPageChanged: (i) => setState(() => _selectedIndex = i),
                );
              } else if (state is groupfailuerState) {
                return Column(
                  children: [
                    _InlineError(
                      message: state.error,
                      onRetry: () =>
                          context.read<groupCubit>().fetchgroups(),
                    ),
                    if (_cachedGroups.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.md),
                      _GroupsList(
                        groups: _cachedGroups,
                        selectedIndex: _selectedIndex,
                        onPageChanged: (i) =>
                            setState(() => _selectedIndex = i),
                      ),
                    ],
                  ],
                );
              }
              // Loading state
              return const _GroupsLoading();
            },
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Header
// ──────────────────────────────────────────────────────────────────────────────
class _GroupsHeader extends StatelessWidget {
  const _GroupsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        children: [
          Image.asset(
            'assets/group.png',
            height: 140,
            fit: BoxFit.contain,
          ),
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
            'اختر مجموعتك للوصول إلى المنشورات',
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
// Groups Carousel List
// ──────────────────────────────────────────────────────────────────────────────
class _GroupsList extends StatelessWidget {
  const _GroupsList({
    required this.groups,
    required this.selectedIndex,
    required this.onPageChanged,
  });

  final List<GroupModel> groups;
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
                builder: (_, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: GroupCard(
                  name: group.name,
                  teacherName: group.teachername,
                  imageUrl: group.image,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Psots(
                          groupid: group.id,
                          groupName: group.name,
                          postStatus: group.postStatus,
                          commentStatus: group.commentStatus,
                          needApprove: group.needApprove,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppSizes.md),

        // ── Dot indicators ───────────────────────────────────────
        _GroupIndicators(
          count: groups.length,
          currentIndex: selectedIndex,
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Dot Indicators
// ──────────────────────────────────────────────────────────────────────────────
class _GroupIndicators extends StatelessWidget {
  const _GroupIndicators({
    required this.count,
    required this.currentIndex,
  });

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

// ──────────────────────────────────────────────────────────────────────────────
// Skeleton Loading
// ──────────────────────────────────────────────────────────────────────────────
class _GroupsLoading extends StatelessWidget {
  const _GroupsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        children: List.generate(
          2,
          (index) => Padding(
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

// ──────────────────────────────────────────────────────────────────────────────
// Inline Error (for showing error + cached data below)
// ──────────────────────────────────────────────────────────────────────────────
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
          const SizedBox(width: AppSizes.sm),
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
