import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Core/Constant/links.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/AppointmentModel.dart';
import '../../main.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────

const _orderedDays = [
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

const _cardAccents = [
  AppColors.primary,
  AppColors.accent,
  Color(0xFF7C3AED),
  AppColors.success,
  Color(0xFF0EA5E9),
];

String _normDay(String s) => s
    .replaceAll('أ', 'ا')
    .replaceAll('إ', 'ا')
    .replaceAll('آ', 'ا')
    .trim();

String _todayArabic() {
  const map = {
    1: 'الاثنين',
    2: 'الثلاثاء',
    3: 'الأربعاء',
    4: 'الخميس',
    5: 'الجمعة',
    6: 'السبت',
    7: 'الأحد',
  };
  return map[DateTime.now().weekday] ?? 'الأحد';
}

String _fmtTime(String raw) {
  if (raw.isEmpty || raw == '00:00:00') return '';
  final parts = raw.split(':');
  if (parts.length < 2) return '';
  int h = int.tryParse(parts[0]) ?? 0;
  final m = parts[1];
  final p = h >= 12 ? 'م' : 'ص';
  if (h == 0) {
    h = 12;
  } else if (h > 12) {
    h -= 12;
  }
  return '$h:$m $p';
}

// ── Page ──────────────────────────────────────────────────────────────────────

class AppointmentsPage extends StatefulWidget {
  final int stId;
  const AppointmentsPage({super.key, required this.stId});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  late Future<List<AppointmentModel>> _future;
  String _selectedDay = _todayArabic();

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<AppointmentModel>> _fetch() async {
    final dio = Dio();
    final token = prefs?.getString('token') ?? '';
    final res = await dio.get(
      '$baseurl/student/getAppointments',
      queryParameters: {'st_id': widget.stId},
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
    if (res.data['success'] == true) {
      final List raw = res.data['appointments'];
      return raw.map((e) => AppointmentModel.fromJson(e)).toList();
    }
    return [];
  }

  int _countForDay(List<AppointmentModel> all, String day) {
    if (day == 'الكل') return all.length;
    return all
        .where((a) => a.days.any((d) => _normDay(d) == _normDay(day)))
        .length;
  }

  List<String> _buildTabs(List<AppointmentModel> all) {
    final found = <String>{};
    for (final a in all) {
      found.addAll(a.days);
    }
    final sorted = _orderedDays
        .where((d) => found.any((f) => _normDay(f) == _normDay(d)))
        .toList();
    return ['الكل', ...sorted];
  }

  List<AppointmentModel> _filter(List<AppointmentModel> all) {
    if (_selectedDay == 'الكل') return all;
    return all
        .where((a) => a.days.any((d) => _normDay(d) == _normDay(_selectedDay)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: FutureBuilder<List<AppointmentModel>>(
        future: _future,
        builder: (ctx, snap) {
          final isLoading = snap.connectionState == ConnectionState.waiting;
          final hasError = snap.hasError;
          final all = snap.data ?? [];
          final tabs = _buildTabs(all);
          final filtered = _filter(all);

          // Auto-switch to "الكل" if today has no appointments
          if (!isLoading && !hasError && _selectedDay != 'الكل') {
            if (_countForDay(all, _selectedDay) == 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _selectedDay = 'الكل');
              });
            }
          }

          return Column(
            children: [
              // ── ① Gradient header ────────────────────────────────────
              _PageHeader(
                selectedDay: _selectedDay,
                totalCount: isLoading ? null : all.length,
                dayCount: isLoading ? null : _countForDay(all, _selectedDay),
                onBack: () => Navigator.pop(ctx),
                onRefresh: () => setState(() {
                  _selectedDay = _todayArabic();
                  _future = _fetch();
                }),
              ),

              // ── ② Day selector ───────────────────────────────────────
              if (!isLoading && !hasError && tabs.length > 1)
                _DayTabBar(
                  tabs: tabs,
                  selected: _selectedDay,
                  countForDay: (d) => _countForDay(all, d),
                  onSelect: (d) => setState(() => _selectedDay = d),
                  isDark: isDark,
                ),

              // ── ③ Content ────────────────────────────────────────────
              Expanded(
                child: isLoading
                    ? _LoadingState()
                    : hasError
                        ? _ErrorState(
                            onRetry: () =>
                                setState(() => _future = _fetch()),
                          )
                        : filtered.isEmpty
                            ? _EmptyDayState(day: _selectedDay)
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  AppSizes.md,
                                  AppSizes.md,
                                  AppSizes.md,
                                  AppSizes.xxl,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (_, i) => _AppointmentCard(
                                  appointment: filtered[i],
                                  colorIndex: i,
                                  isDark: isDark,
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Gradient Header ───────────────────────────────────────────────────────────

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.selectedDay,
    required this.totalCount,
    required this.dayCount,
    required this.onBack,
    required this.onRefresh,
  });

  final String selectedDay;
  final int? totalCount;
  final int? dayCount;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Nav row ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 20),
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Text(
                      'جدول مواعيدي',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: AppSizes.fontLg,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Colors.white70, size: 20),
                    onPressed: onRefresh,
                    tooltip: 'تحديث',
                  ),
                ],
              ),
            ),

            // ── Stats row ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md, 0, AppSizes.md, AppSizes.lg),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  // Stat chips
                  if (totalCount != null) ...[
                    _StatChip(
                      icon: Icons.menu_book_rounded,
                      label: 'إجمالي المواد',
                      value: '$totalCount',
                    ),
                    const SizedBox(width: AppSizes.sm),
                    _StatChip(
                      icon: Icons.today_rounded,
                      label: selectedDay == 'الكل' ? 'الكل' : selectedDay,
                      value: '${dayCount ?? 0}',
                    ),
                  ] else ...[
                    _StatChip(
                      icon: Icons.hourglass_empty_rounded,
                      label: 'جاري التحميل',
                      value: '...',
                    ),
                  ],
                  const Spacer(),
                  // Calendar illustration
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                        Positioned(
                          bottom: 10,
                          child: Text(
                            '${DateTime.now().day}',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontLg,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Day Tab Bar ───────────────────────────────────────────────────────────────

class _DayTabBar extends StatefulWidget {
  const _DayTabBar({
    required this.tabs,
    required this.selected,
    required this.countForDay,
    required this.onSelect,
    required this.isDark,
  });

  final List<String> tabs;
  final String selected;
  final int Function(String) countForDay;
  final ValueChanged<String> onSelect;
  final bool isDark;

  @override
  State<_DayTabBar> createState() => _DayTabBarState();
}

class _DayTabBarState extends State<_DayTabBar> {
  final _scrollCtrl = ScrollController();
  final _keys = <GlobalKey>[];

  @override
  void initState() {
    super.initState();
    _keys.addAll(List.generate(widget.tabs.length, (_) => GlobalKey()));
  }

  @override
  void didUpdateWidget(_DayTabBar old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _scrollToSelected();
    }
  }

  void _scrollToSelected() {
    final idx = widget.tabs.indexOf(widget.selected);
    if (idx < 0 || idx >= _keys.length) return;
    final ctx = _keys[idx].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.5,
      );
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        controller: _scrollCtrl,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: 10),
        itemCount: widget.tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
        itemBuilder: (_, i) {
          final day = widget.tabs[i];
          final isSelected = day == widget.selected;
          final count = widget.countForDay(day);

          return GestureDetector(
            key: _keys[i],
            onTap: () => widget.onSelect(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md, vertical: 6),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? AppColors.heroGradient
                    : null,
                color: isSelected
                    ? null
                    : (widget.isDark
                        ? AppColors.darkBackground
                        : AppColors.lightBackground),
                borderRadius:
                    BorderRadius.circular(AppSizes.radiusRound),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : (widget.isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl,
                children: [
                  Text(
                    day,
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontSm,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (widget.isDark
                              ? AppColors.darkSubText
                              : AppColors.lightSubText),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.25)
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusRound),
                    ),
                    child: Text(
                      '$count',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color:
                            isSelected ? Colors.white : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Appointment Card ──────────────────────────────────────────────────────────

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.colorIndex,
    required this.isDark,
  });

  final AppointmentModel appointment;
  final int colorIndex;
  final bool isDark;

  Color get _accent => _cardAccents[colorIndex % _cardAccents.length];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fromFmt = _fmtTime(appointment.fromHour);
    final toFmt = _fmtTime(appointment.toHour);
    final hasTime = fromFmt.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      child: IntrinsicHeight(
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Colored right stripe ─────────────────────────────────
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(AppSizes.radiusLg),
                  bottomRight: Radius.circular(AppSizes.radiusLg),
                ),
              ),
            ),

            // ── Card body ────────────────────────────────────────────
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSizes.radiusLg),
                    bottomLeft: Radius.circular(AppSizes.radiusLg),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                    bottom: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                    left: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // ── Top row: icon + name + time ─────────────────
                    Row(
                      textDirection: TextDirection.rtl,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Subject icon
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _accent.withOpacity(0.12),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: _accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),

                        // Course + group
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                appointment.courseName,
                                textDirection: TextDirection.rtl,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: AppSizes.fontMd,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                textDirection: TextDirection.rtl,
                                children: [
                                  Icon(
                                    Icons.people_alt_rounded,
                                    size: 13,
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.4),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      appointment.groupName,
                                      textDirection: TextDirection.rtl,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: AppSizes.fontSm,
                                        color: theme.colorScheme.onSurface
                                            .withOpacity(0.55),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Time pill
                        if (hasTime) ...[
                          const SizedBox(width: AppSizes.sm),
                          _TimePill(
                            from: fromFmt,
                            to: toFmt,
                            color: _accent,
                          ),
                        ],
                      ],
                    ),

                    // ── Divider ──────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                              height: 1,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: AppSizes.sm),
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: _accent.withOpacity(0.4),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Bottom row: teacher + day chips ──────────────
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Icon(Icons.school_rounded,
                            size: 15, color: _accent),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            appointment.teacherName,
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontSm,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.75),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),
                        // Day chips (max 3)
                        ...appointment.days.take(3).map(
                              (d) => _MiniDayChip(day: d, color: _accent),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Time Pill ─────────────────────────────────────────────────────────────────

class _TimePill extends StatelessWidget {
  const _TimePill({
    required this.from,
    required this.to,
    required this.color,
  });

  final String from;
  final String to;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.access_time_rounded, size: 11, color: color),
              const SizedBox(width: 3),
              Text(
                from,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                  height: 1.2,
                ),
              ),
            ],
          ),
          if (to.isNotEmpty) ...[
            Icon(Icons.arrow_downward_rounded,
                size: 10, color: color.withOpacity(0.5)),
            Text(
              to,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Mini Day Chip ─────────────────────────────────────────────────────────────

class _MiniDayChip extends StatelessWidget {
  const _MiniDayChip({required this.day, required this.color});
  final String day;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
      ),
      child: Text(
        day,
        style: GoogleFonts.cairo(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ── States ────────────────────────────────────────────────────────────────────

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSizes.md),
      itemCount: 5,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.md),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 106,
              decoration: BoxDecoration(
                color: _cardAccents[i % _cardAccents.length].withOpacity(0.3),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(AppSizes.radiusLg),
                  bottomRight: Radius.circular(AppSizes.radiusLg),
                ),
              ),
            ),
            Expanded(
              child: AppShimmerCard(
                height: 106,
                borderRadius: AppSizes.radiusLg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded,
                  size: 44, color: AppColors.error.withOpacity(0.7)),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              'تعذّر تحميل الجدول',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w600,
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
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.xl, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDayState extends StatelessWidget {
  const _EmptyDayState({required this.day});
  final String day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVacation = day != 'الكل';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.08),
                    AppColors.primaryLight.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isVacation
                    ? Icons.weekend_rounded
                    : Icons.event_busy_rounded,
                size: 52,
                color: AppColors.primary.withOpacity(0.35),
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              isVacation ? 'يوم $day إجازة 🎉' : 'لا توجد مواد مسجّلة',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontLg,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              isVacation ? 'استمتع بيومك ✨' : 'لم يتم تسجيل أي مجموعات بعد',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
