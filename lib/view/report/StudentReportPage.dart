import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Core/Constant/links.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/StudentReportModel.dart';
import '../../main.dart';

// ── Constants ─────────────────────────────────────────────────────────────────

const _examColor    = Color(0xFF7C3AED);
const _attendColor  = AppColors.success;
const _absenceColor = AppColors.error;
const _videoColor   = Color(0xFF0EA5E9);

const _arabicMonths = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

// ── Helpers ───────────────────────────────────────────────────────────────────

String _displayDate(String raw) {
  if (raw.isEmpty) return '';
  try {
    final dt = DateTime.parse(raw);
    return '${dt.day} ${_arabicMonths[dt.month - 1]} ${dt.year}';
  } catch (_) {
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }
}

String _apiDate(DateTime dt) =>
    '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

String _dtLabel(DateTime dt) =>
    '${dt.day} ${_arabicMonths[dt.month - 1]} ${dt.year}';

// ── Page ──────────────────────────────────────────────────────────────────────

class StudentReportPage extends StatefulWidget {
  final int stId;
  const StudentReportPage({super.key, required this.stId});

  @override
  State<StudentReportPage> createState() => _StudentReportPageState();
}

class _StudentReportPageState extends State<StudentReportPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late Future<StudentReportModel> _future;

  DateTime _startDate = DateTime(2020, 1, 1);
  DateTime _endDate   = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    _future = _fetch();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<StudentReportModel> _fetch() async {
    final dio   = Dio();
    final token = prefs?.getString('token') ?? '';
    final res   = await dio.get(
      '$baseurl/student/studentReport',
      queryParameters: {
        'st_id'      : widget.stId,
        'start_date' : _apiDate(_startDate),
        'end_date'   : _apiDate(_endDate),
      },
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept'       : 'application/json',
      }),
    );
    return StudentReportModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary  : AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked.start;
        _endDate   = picked.end;
        _future    = _fetch();
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: FutureBuilder<StudentReportModel>(
        future: _future,
        builder: (ctx, snap) {
          final isLoading = snap.connectionState == ConnectionState.waiting;
          final hasError  = snap.hasError;
          final report    = snap.data;

          return Column(
            children: [
              // ── ① Header ──────────────────────────────────────────
              _ReportHeader(
                startDate : _startDate,
                endDate   : _endDate,
                onBack    : () => Navigator.pop(context),
                onFilter  : _pickDateRange,
                onRefresh : () => setState(() => _future = _fetch()),
              ),

              // ── ② Stat Strip ──────────────────────────────────────
              if (!isLoading && !hasError && report != null)
                _StatsStrip(report: report, isDark: isDark),

              // ── ③ TabBar ──────────────────────────────────────────
              _ReportTabBar(
                controller : _tabCtrl,
                isDark     : isDark,
                report     : report,
              ),

              // ── ④ Content ─────────────────────────────────────────
              Expanded(
                child: isLoading
                    ? _LoadingState()
                    : hasError
                        ? _ErrorState(
                            onRetry: () =>
                                setState(() => _future = _fetch()))
                        : TabBarView(
                            controller: _tabCtrl,
                            children: [
                              _SummaryTab(
                                  report: report!, isDark: isDark),
                              _ExamsTab(
                                  marks : report!.marks, isDark: isDark),
                              _AttendanceTab(
                                  records: report!.centerAttends,
                                  isDark : isDark),
                              _AbsenceTab(
                                  records: report!.centerAbsence,
                                  isDark : isDark),
                              _VideosTab(
                                  videos : report!.onlineVideos,
                                  isDark : isDark),
                            ],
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

class _ReportHeader extends StatelessWidget {
  const _ReportHeader({
    required this.startDate,
    required this.endDate,
    required this.onBack,
    required this.onFilter,
    required this.onRefresh,
  });

  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback onBack;
  final VoidCallback onFilter;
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
            // Nav row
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
                    child: Column(
                      children: [
                        Text(
                          'تقرير الطالب',
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontLg,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'سجل كامل للنشاط الأكاديمي',
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontXs,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Colors.white70, size: 20),
                    onPressed: onRefresh,
                  ),
                ],
              ),
            ),

            // Date range filter
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.md, 4, AppSizes.md, AppSizes.lg),
              child: GestureDetector(
                onTap: onFilter,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.md, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius:
                        BorderRadius.circular(AppSizes.radiusMd),
                    border:
                        Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(Icons.date_range_rounded,
                          color: Colors.white, size: 17),
                      const SizedBox(width: 8),
                      Text(
                        '${_dtLabel(startDate)}  ←  ${_dtLabel(endDate)}',
                        style: GoogleFonts.cairo(
                          fontSize: AppSizes.fontSm,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(
                              AppSizes.radiusRound),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.tune_rounded,
                                color: Colors.white, size: 13),
                            const SizedBox(width: 4),
                            Text(
                              'تغيير',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

// ── Stat Strip ────────────────────────────────────────────────────────────────

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.report, required this.isDark});
  final StudentReportModel report;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: AppSizes.sm),
        child: Row(
          children: [
            _StatCard(
              label   : 'امتحانات',
              value   : '${report.marks.length}',
              icon    : Icons.quiz_rounded,
              color   : _examColor,
              subtitle: 'متوسط ${report.avgPercentage.toStringAsFixed(0)}%',
              isDark  : isDark,
            ),
            const SizedBox(width: AppSizes.sm),
            _StatCard(
              label   : 'حضور',
              value   : '${report.totalAttendance}',
              icon    : Icons.how_to_reg_rounded,
              color   : _attendColor,
              subtitle: 'نسبة ${report.attendanceRate.toStringAsFixed(0)}%',
              isDark  : isDark,
            ),
            const SizedBox(width: AppSizes.sm),
            _StatCard(
              label   : 'غياب',
              value   : '${report.totalAbsence}',
              icon    : Icons.person_off_rounded,
              color   : _absenceColor,
              subtitle: 'من الجلسات المسجلة',
              isDark  : isDark,
            ),
            const SizedBox(width: AppSizes.sm),
            _StatCard(
              label   : 'فيديوهات',
              value   : '${report.onlineVideos.length}',
              icon    : Icons.play_lesson_rounded,
              color   : _videoColor,
              subtitle: 'مشاهدة أونلاين',
              isDark  : isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.isDark,
  });

  final String  label;
  final String  value;
  final String  subtitle;
  final IconData icon;
  final Color   color;
  final bool    isDark;

  @override
  Widget build(BuildContext context) {
    final textColor =
        isDark ? AppColors.darkText : AppColors.lightText;

    return Container(
      width: 130,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            value,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontXxl,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1,
            ),
          ),
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: 10,
              color: color.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }
}

// ── TabBar ────────────────────────────────────────────────────────────────────

class _ReportTabBar extends StatelessWidget {
  const _ReportTabBar({
    required this.controller,
    required this.isDark,
    required this.report,
  });

  final TabController       controller;
  final bool                isDark;
  final StudentReportModel? report;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        labelColor: AppColors.primary,
        unselectedLabelColor:
            isDark ? AppColors.darkSubText : AppColors.lightSubText,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        tabs: [
          _tab(Icons.dashboard_rounded, 'ملخص', null, null),
          _tab(Icons.quiz_rounded, 'امتحانات',
              report?.marks.length, _examColor),
          _tab(Icons.how_to_reg_rounded, 'حضور',
              report?.totalAttendance, _attendColor),
          _tab(Icons.person_off_rounded, 'غياب',
              report?.totalAbsence, _absenceColor),
          _tab(Icons.play_lesson_rounded, 'فيديوهات',
              report?.onlineVideos.length, _videoColor),
        ],
      ),
    );
  }

  Widget _tab(
      IconData icon, String label, int? count, Color? badgeColor) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 5),
          Text(label,
              style: GoogleFonts.cairo(fontSize: AppSizes.fontSm)),
          if (count != null && badgeColor != null) ...[
            const SizedBox(width: 4),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.13),
                borderRadius:
                    BorderRadius.circular(AppSizes.radiusRound),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.cairo(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: badgeColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Summary Tab ───────────────────────────────────────────────────────────────

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.report, required this.isDark});
  final StudentReportModel report;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
      child: Column(
        children: [
          // ── Metric circles ────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _MetricCircleCard(
                  title     : 'نسبة الحضور',
                  percentage: report.attendanceRate,
                  color     : _attendColor,
                  isDark    : isDark,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: _MetricCircleCard(
                  title     : 'متوسط الامتحانات',
                  percentage: report.avgPercentage,
                  color     : _examColor,
                  isDark    : isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),

          // ── Activity breakdown bar ────────────────────────────────
          _ActivityBreakdownCard(report: report, isDark: isDark),
          const SizedBox(height: AppSizes.md),

          // ── Recent exams ──────────────────────────────────────────
          if (report.marks.isNotEmpty) ...[
            _SectionTitle(title: 'آخر الامتحانات', color: _examColor),
            ...report.marks.take(3).toList().asMap().entries.map(
                  (e) => _ExamCard(
                      mark: e.value, index: e.key, isDark: isDark),
                ),
            const SizedBox(height: AppSizes.sm),
          ],

          // ── Recent attendance ─────────────────────────────────────
          if (report.centerAttends.isNotEmpty) ...[
            _SectionTitle(title: 'آخر سجلات الحضور', color: _attendColor),
            ...report.centerAttends.take(3).map(
                  (r) => _AttendanceCard(
                      record: r, isAttendance: true, isDark: isDark),
                ),
            const SizedBox(height: AppSizes.sm),
          ],

          // ── Recent videos ─────────────────────────────────────────
          if (report.onlineVideos.isNotEmpty) ...[
            _SectionTitle(
                title: 'آخر الفيديوهات المشاهدة', color: _videoColor),
            ...report.onlineVideos.take(3).map(
                  (v) => _VideoCard(video: v, isDark: isDark),
                ),
          ],
        ],
      ),
    );
  }
}

class _MetricCircleCard extends StatelessWidget {
  const _MetricCircleCard({
    required this.title,
    required this.percentage,
    required this.color,
    required this.isDark,
  });

  final String title;
  final double percentage;
  final Color  color;
  final bool   isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          _ScoreCircle(percentage: percentage, color: color, size: 86),
          const SizedBox(height: AppSizes.sm),
          Text(
            title,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityBreakdownCard extends StatelessWidget {
  const _ActivityBreakdownCard(
      {required this.report, required this.isDark});
  final StudentReportModel report;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final attend = report.totalAttendance;
    final absence = report.totalAbsence;
    final total  = attend + absence;

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              const Icon(Icons.bar_chart_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Text(
                'توزيع الحضور والغياب',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),

          // Stacked progress bar
          if (total > 0)
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(AppSizes.radiusRound),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    Expanded(
                      flex: attend,
                      child: Container(color: _attendColor),
                    ),
                    Expanded(
                      flex: absence,
                      child:
                          Container(color: _absenceColor.withOpacity(0.75)),
                    ),
                  ],
                ),
              ),
            )
          else
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(AppSizes.radiusRound),
              child: Container(
                height: 14,
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
              ),
            ),

          const SizedBox(height: AppSizes.sm),
          Row(
            textDirection: TextDirection.rtl,
            children: [
              _LegendDot(color: _attendColor, label: 'حضور $attend'),
              const SizedBox(width: AppSizes.md),
              _LegendDot(color: _absenceColor, label: 'غياب $absence'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color  color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withOpacity(0.65),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.color});
  final String title;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: AppSizes.sm, top: AppSizes.xs),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Exams Tab ─────────────────────────────────────────────────────────────────

class _ExamsTab extends StatelessWidget {
  const _ExamsTab({required this.marks, required this.isDark});
  final List<ExamMarkModel> marks;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (marks.isEmpty) {
      return const _EmptyState(
        icon   : Icons.quiz_rounded,
        color  : _examColor,
        message: 'لا توجد نتائج امتحانات',
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
      itemCount: marks.length,
      itemBuilder: (_, i) =>
          _ExamCard(mark: marks[i], index: i, isDark: isDark),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard(
      {required this.mark, required this.index, required this.isDark});
  final ExamMarkModel mark;
  final int  index;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      child: IntrinsicHeight(
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Side stripe
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: _examColor,
                borderRadius: BorderRadius.only(
                  topRight   : Radius.circular(AppSizes.radiusLg),
                  bottomRight: Radius.circular(AppSizes.radiusLg),
                ),
              ),
            ),
            // Body
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: _cardDecoration(isDark, _examColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      textDirection: TextDirection.rtl,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circle score
                        _ScoreCircle(
                          percentage: mark.percentage,
                          color: _examColor,
                          size: 56,
                        ),
                        const SizedBox(width: AppSizes.sm),
                        // Title + course
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                mark.title.isEmpty
                                    ? 'امتحان #${mark.id}'
                                    : mark.title,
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
                              Text(
                                mark.courseName,
                                textDirection: TextDirection.rtl,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  fontSize: AppSizes.fontSm,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),
                        // Score pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _examColor.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                            border: Border.all(
                                color: _examColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            mark.scoreText,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontSm,
                              fontWeight: FontWeight.w800,
                              color: _examColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _divider(isDark),
                    // Teacher + date
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(Icons.school_rounded,
                            size: 14, color: _examColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            mark.teacherName,
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontSm,
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.65),
                            ),
                          ),
                        ),
                        _dateChip(mark.createdAt, context),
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

// ── Attendance / Absence Tabs ─────────────────────────────────────────────────

class _AttendanceTab extends StatelessWidget {
  const _AttendanceTab(
      {required this.records, required this.isDark});
  final List<AttendanceRecordModel> records;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const _EmptyState(
        icon   : Icons.how_to_reg_rounded,
        color  : _attendColor,
        message: 'لا توجد سجلات حضور في هذه الفترة',
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
      itemCount: records.length,
      itemBuilder: (_, i) => _AttendanceCard(
        record      : records[i],
        isAttendance: true,
        isDark      : isDark,
      ),
    );
  }
}

class _AbsenceTab extends StatelessWidget {
  const _AbsenceTab({required this.records, required this.isDark});
  final List<AttendanceRecordModel> records;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const _EmptyState(
        icon   : Icons.celebration_rounded,
        color  : _attendColor,
        message: 'ممتاز! لا يوجد غياب 🎉',
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
      itemCount: records.length,
      itemBuilder: (_, i) => _AttendanceCard(
        record      : records[i],
        isAttendance: false,
        isDark      : isDark,
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({
    required this.record,
    required this.isAttendance,
    required this.isDark,
  });

  final AttendanceRecordModel record;
  final bool isAttendance;
  final bool isDark;

  Color    get _color      => isAttendance ? _attendColor : _absenceColor;
  IconData get _statusIcon =>
      isAttendance ? Icons.check_circle_rounded : Icons.cancel_rounded;

  String get _title =>
      record.courseName?.isNotEmpty == true
          ? record.courseName!
          : record.groupName?.isNotEmpty == true
              ? record.groupName!
              : isAttendance ? 'حضور' : 'غياب';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: IntrinsicHeight(
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: const BorderRadius.only(
                  topRight   : Radius.circular(AppSizes.radiusLg),
                  bottomRight: Radius.circular(AppSizes.radiusLg),
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md, vertical: 12),
                decoration: _cardDecoration(isDark, _color),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _color.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: Icon(_statusIcon, color: _color, size: 22),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _title,
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontMd,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          if (record.teacherName?.isNotEmpty == true) ...[
                            const SizedBox(height: 3),
                            Row(
                              textDirection: TextDirection.rtl,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.school_rounded,
                                    size: 13, color: _color),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    record.teacherName!,
                                    textDirection: TextDirection.rtl,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: AppSizes.fontSm,
                                      color: theme.colorScheme.onSurface
                                          .withOpacity(0.6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    _dateChip(record.createdAt, context),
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

// ── Videos Tab ────────────────────────────────────────────────────────────────

class _VideosTab extends StatelessWidget {
  const _VideosTab({required this.videos, required this.isDark});
  final List<VideoRecordModel> videos;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) {
      return const _EmptyState(
        icon   : Icons.play_lesson_rounded,
        color  : _videoColor,
        message: 'لا توجد فيديوهات مشاهدة في هذه الفترة',
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xxl),
      itemCount: videos.length,
      itemBuilder: (_, i) =>
          _VideoCard(video: videos[i], isDark: isDark),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.isDark});
  final VideoRecordModel video;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: IntrinsicHeight(
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: _videoColor,
                borderRadius: BorderRadius.only(
                  topRight   : Radius.circular(AppSizes.radiusLg),
                  bottomRight: Radius.circular(AppSizes.radiusLg),
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: _cardDecoration(isDark, _videoColor),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _videoColor.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(Icons.play_circle_filled_rounded,
                          color: _videoColor, size: 24),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            video.displayTitle,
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
                          if (video.courseName?.isNotEmpty == true) ...[
                            const SizedBox(height: 3),
                            Text(
                              video.courseName!,
                              textDirection: TextDirection.rtl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: AppSizes.fontSm,
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.55),
                              ),
                            ),
                          ],
                          if (video.teacherName?.isNotEmpty == true) ...[
                            const SizedBox(height: 2),
                            Row(
                              textDirection: TextDirection.rtl,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_rounded,
                                    size: 13, color: _videoColor),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    video.teacherName!,
                                    textDirection: TextDirection.rtl,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: AppSizes.fontSm,
                                      color: theme.colorScheme.onSurface
                                          .withOpacity(0.6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _dateChip(video.createdAt, context),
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

// ── Reusable Widgets ──────────────────────────────────────────────────────────

class _ScoreCircle extends StatelessWidget {
  const _ScoreCircle({
    required this.percentage,
    required this.color,
    required this.size,
  });

  final double percentage;
  final Color  color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = (percentage / 100).clamp(0.0, 1.0);
    return SizedBox(
      width : size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value          : value,
            backgroundColor: color.withOpacity(0.12),
            valueColor     : AlwaysStoppedAnimation<Color>(color),
            strokeWidth    : 6,
            strokeCap      : StrokeCap.round,
          ),
          Center(
            child: Text(
              '${percentage.toInt()}%',
              style: GoogleFonts.cairo(
                fontSize  : size * 0.22,
                fontWeight: FontWeight.w800,
                color     : color,
                height    : 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration(bool isDark, Color accent) => BoxDecoration(
      color: isDark ? AppColors.darkCard : Colors.white,
      borderRadius: const BorderRadius.only(
        topLeft    : Radius.circular(AppSizes.radiusLg),
        bottomLeft : Radius.circular(AppSizes.radiusLg),
      ),
      border: Border(
        top   : BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        left  : BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      boxShadow: [
        BoxShadow(
          color     : accent.withOpacity(0.05),
          blurRadius: 8,
          offset    : const Offset(0, 2),
        ),
      ],
    );

Widget _divider(bool isDark) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      child: Divider(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        height: 1,
      ),
    );

Widget _dateChip(String raw, BuildContext context) {
  if (raw.isEmpty) return const SizedBox.shrink();
  return Text(
    _displayDate(raw),
    style: GoogleFonts.cairo(
      fontSize: AppSizes.fontXs,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
    ),
  );
}

// ── Loading / Error / Empty States ────────────────────────────────────────────

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSizes.md),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.md),
        child: AppShimmerCard(
            height: 100, borderRadius: AppSizes.radiusLg),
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
              'تعذّر تحميل التقرير',
              style: GoogleFonts.cairo(
                fontSize  : AppSizes.fontMd,
                fontWeight: FontWeight.w600,
                color     : AppColors.error,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon : const Icon(Icons.refresh_rounded),
              label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation      : 0,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.xl, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusRound),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color    color;
  final String   message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 50, color: color.withOpacity(0.4)),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              message,
              textDirection: TextDirection.rtl,
              textAlign    : TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize  : AppSizes.fontMd,
                fontWeight: FontWeight.w600,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
