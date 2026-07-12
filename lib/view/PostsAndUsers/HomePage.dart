import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zewail_community/Core/service/upgradService.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/theme_cubit.dart';
import '../../Controller/unreadcupit/Cubit.dart';
import '../../Controller/unreadcupit/States.dart';
import '../../core/widgets/app_state_widgets.dart';
import 'widgets/home_nav_item.dart';
import 'widgets/notification_badge.dart';
import 'widgets/home_drawer.dart';
import '../group/notifacation.dart';
import '../group/Groups.dart';
import '../group/GroupsTeacher.dart';
import '../Drawer/webView.dart';
import '../../Controller/GroupTeacher/cubit.dart';
import '../../Controller/groups/Cubit/cubit.dart';
import '../../Core/Function/Api.dart';
import '../../Core/Function/AlertExit.dart';
import '../../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _pageIndex = 1;
  final PageController _pageController = PageController(initialPage: 1);
  late final bool _isTeacher;

  final _pages = <Widget>[];
final _webViewKey = GlobalKey<MyWebViewState>();
StreamSubscription? _notifSub;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
    UpgradeService.checkUpdate(context);
  });
    super.initState();
    _isTeacher = prefs?.getBool('ist') ?? false;
    _pages.addAll([
      const NotificationPage(),
      _isTeacher ? const GroupssTeacher() : const Groupss(),
        MyWebView(key: _webViewKey), 

    ]);

    // Refresh data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isTeacher) {
        context.read<groupTeacherCubit>().fetchgroupsTeacher();
      } else {
        context.read<groupCubit>().fetchgroups();
      }
      context.read<unreadCubit>().fetchUnreadnotif();
    });

     _notifSub = notificationPageStream.stream.listen((_) {
    _onNavTap(0); // روح لصفحة الإشعارات
  });
  }

  @override
  void dispose() {
      _notifSub?.cancel();

    _pageController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() => _pageIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      
      onWillPop:()async{

     if (_pageIndex == 2) {
      final shouldPop = await _webViewKey.currentState?.handleBackPress() ?? true;
      if (!shouldPop) return false;
    }
    return showExitConfirmationDialog(context);

      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= AppSizes.tabletMin;
          return isTablet
              ? _TabletShell(
                  pages: _pages,
                  pageIndex: _pageIndex,
                  pageController: _pageController,
                  onNavTap: _onNavTap,
                  isTeacher: _isTeacher,
                )
              : _MobileShell(
                  pages: _pages,
                  pageIndex: _pageIndex,
                  pageController: _pageController,
                  onNavTap: _onNavTap,
                );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Mobile Shell
// ──────────────────────────────────────────────────────────────────────────────
class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.pages,
    required this.pageIndex,
    required this.pageController,
    required this.onNavTap,
  });

  final List<Widget> pages;
  final int pageIndex;
  final PageController pageController;
  final void Function(int) onNavTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width / 1.35,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSizes.radiusXl),
            bottomLeft: Radius.circular(AppSizes.radiusXl),
          ),
        ),
        child: const HomeDrawer(),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _HomeAppBar(pageIndex: pageIndex),
      bottomNavigationBar: _BottomNav(
        pageIndex: pageIndex,
        onTap: onNavTap,
        isDark: isDark,
      ),
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: pageController,
        children: pages,
        onPageChanged: (_) {},
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Tablet Shell (Navigation Rail)
// ──────────────────────────────────────────────────────────────────────────────
class _TabletShell extends StatelessWidget {
  const _TabletShell({
    required this.pages,
    required this.pageIndex,
    required this.pageController,
    required this.onNavTap,
    required this.isTeacher,
  });

  final List<Widget> pages;
  final int pageIndex;
  final PageController pageController;
  final void Function(int) onNavTap;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _HomeAppBar(pageIndex: pageIndex),
      endDrawer: Drawer(
        width: 350.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSizes.radiusXl),
            bottomLeft: Radius.circular(AppSizes.radiusXl),
          ),
        ),
        child: const HomeDrawer(),
      ),
      body: Row(
        children: [
          // Navigation Rail
          _TabletNavRail(
            pageIndex: pageIndex,
            onTap: onNavTap,
            isDark: isDark,
          ),
          // Divider
          const VerticalDivider(width: 1),
          // Page content
          Expanded(
            child: PageView(
              physics: const NeverScrollableScrollPhysics(),
              controller: pageController,
              children: pages,
              onPageChanged: (_) {},
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// App Bar
// ──────────────────────────────────────────────────────────────────────────────
class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HomeAppBar({required this.pageIndex});
  final int pageIndex;

  static const _titles = ['الإشعارات', 'المجموعات', 'المنصة الإلكترونية'];

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      elevation: 0,
      title: Text(
        _titles[pageIndex],
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontLg,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      actions: [
        // Theme toggle
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => IconButton(
            tooltip: mode == ThemeMode.dark ? 'الوضع النهاري' : 'الوضع الليلي',
            icon: Icon(
              mode == ThemeMode.dark
                  ? Icons.wb_sunny_rounded
                  : Icons.dark_mode_rounded,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
        ),
        // Drawer toggle
        Builder(
          builder: (ctx) => IconButton(
            icon: Icon(Icons.menu_rounded,
                color: Theme.of(context).colorScheme.onSurface),
            onPressed: () => Scaffold.of(ctx).openEndDrawer(),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBarHeight);
}

// ──────────────────────────────────────────────────────────────────────────────
// Bottom Navigation Bar
// ──────────────────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.pageIndex,
    required this.onTap,
    required this.isDark,
  });

  final int pageIndex;
  final void Function(int) onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.07),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NotificationNavItem(
                isSelected: pageIndex == 0,
                onTap: () => onTap(0),
              ),
              HomeNavItem(
                icon: Icons.home_rounded,
                label: 'الرئيسية',
                isSelected: pageIndex == 1,
                onTap: () => onTap(1),
              ),
              HomeNavItem(
                icon: Icons.language_rounded,
                label: 'المنصة',
                isSelected: pageIndex == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Notification nav item with unread badge
class _NotificationNavItem extends StatelessWidget {
  const _NotificationNavItem({
    required this.isSelected,
    required this.onTap,
  });

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<unreadCubit, unreadStates>(
      builder: (context, state) {
        int? count;
        if (state is unreadSucceslState &&
            state.counts != null &&
            state.counts! > 0) {
          count = state.counts;
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            HomeNavItem(
              icon: Icons.notifications_rounded,
              label: 'الإشعارات',
              isSelected: isSelected,
              onTap: onTap,
            ),
            if (count != null)
              Positioned(
                top: 0,
                right: 8,
                child: NotificationBadge(count: count),
              ),
          ],
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Tablet Navigation Rail
// ──────────────────────────────────────────────────────────────────────────────
class _TabletNavRail extends StatelessWidget {
  const _TabletNavRail({
    required this.pageIndex,
    required this.onTap,
    required this.isDark,
  });

  final int pageIndex;
  final void Function(int) onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      minWidth: 90,
      groupAlignment: -0.9,
      selectedIndex: pageIndex,
      onDestinationSelected: onTap,
      extended: false,
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.lightSurface,
      selectedIconTheme: const IconThemeData(
        color: AppColors.primary,
        size: AppSizes.iconXl,
      ),
      unselectedIconTheme: IconThemeData(
        color: AppColors.navItemInactive,
        size: AppSizes.iconLg,
      ),
      selectedLabelTextStyle: GoogleFonts.cairo(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
        fontSize: AppSizes.fontXs,
      ),
      unselectedLabelTextStyle: GoogleFonts.cairo(
        color: AppColors.navItemInactive,
        fontSize: AppSizes.fontXs,
      ),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => IconButton(
            icon: Icon(
              mode == ThemeMode.dark
                  ? Icons.wb_sunny_rounded
                  : Icons.dark_mode_rounded,
            ),
            color: AppColors.navItemInactive,
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
        ),
      ),
destinations: [
  NavigationRailDestination(
    icon: BlocBuilder<unreadCubit, unreadStates>(
      builder: (context, state) {
        int? count;
        if (state is unreadSucceslState &&
            state.counts != null &&
            state.counts! > 0) {
          count = state.counts;
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_outlined),
            if (count != null)
              Positioned(
                top: 0,
                right: 0,
                child: NotificationBadge(count: count),
              ),
          ],
        );
      },
    ),
    selectedIcon: BlocBuilder<unreadCubit, unreadStates>(
      builder: (context, state) {
        int? count;
        if (state is unreadSucceslState &&
            state.counts != null &&
            state.counts! > 0) {
          count = state.counts;
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_rounded),
            if (count != null)
              Positioned(
                top: 0,
                right: 0,
                child: NotificationBadge(count: count),
              ),
          ],
        );
      },
    ),
    label: const Text('إشعارات'),
  ),

  const NavigationRailDestination(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home_rounded),
    label: Text('الرئيسية'),
  ),
  const NavigationRailDestination(
    icon: Icon(Icons.language_outlined),
    selectedIcon: Icon(Icons.language_rounded),
    label: Text('المنصة'),
  ),
],
    );
  }
}
