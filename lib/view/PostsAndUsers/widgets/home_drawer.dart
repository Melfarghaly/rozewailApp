import 'package:barcode_widget/barcode_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:zewail_community/Core/service/notification.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../main.dart';
import '../../Drawer/AboutUs.dart';
import '../../Drawer/privacypage.dart';
import '../../auth/homelogine.dart';

/// Redesigned navigation drawer with user profile header and themed menu items.
class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isTeacher = prefs?.getBool('ist') ?? false;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          // ── User Header ──────────────────────────────────────────
          _DrawerHeader(isTeacher: isTeacher, isDark: isDark),

          const SizedBox(height: AppSizes.sm),

          // ── Menu Items ───────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
              children: [
                if (!isTeacher) ...[
                  _DrawerMenuItem(
                    icon: Icons.person_rounded,
                    label: 'الملف الشخصي',
                    onTap: () => Navigator.pushNamed(context, 'profile'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.calendar_month_rounded,
                    label: 'جدول مواعيدي',
                    onTap: () => Navigator.pushNamed(context, 'appointments'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.analytics_rounded,
                    label: 'تقريري الأكاديمي',
                    onTap: () => Navigator.pushNamed(context, 'report'),
                  ),
                ],
                _DrawerMenuItem(
                  icon: Icons.people_rounded,
                  label: 'من نحن',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AboutUsPage()),
                  ),
                ),
                _DrawerMenuItem(
                  icon: Icons.gavel_rounded,
                  label: 'الشروط والأحكام',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
                  ),
                ),
                const Divider(height: AppSizes.xl),
                _DrawerMenuItem(
                  icon: Icons.logout_rounded,
                  label: 'تسجيل الخروج',
                  isDestructive: true,
                  onTap: () => _showLogoutDialog(context),
                ),
              ],
            ),
          ),

          // ── Footer version ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Text(
              'Rozewail v1.0.0',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontXs,
                color: theme.colorScheme.onSurface.withOpacity(0.35),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      dialogBackgroundColor: isDark ? AppColors.darkCard : Colors.white,
      title: 'تسجيل الخروج',
      desc: 'متأكد أنك تريد الخروج؟',
      btnCancelText: 'لا',
      btnOkText: 'نعم',
      btnCancelColor: isDark ? theme.colorScheme.onSurface.withOpacity(0.12) : Colors.grey.shade300,
      btnOkColor: AppColors.error,
      descTextStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontSm,
        color: theme.colorScheme.onSurface.withOpacity(0.7),
      ),
      titleTextStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontLg,
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      buttonsTextStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontSm,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : Colors.black87,
      ),
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
             await sendFcmToken('');  // أو endpoint منفصل للحذف

  // 2. امسح الـ token من الجهاز
             await FirebaseMessaging.instance.deleteToken();
              await prefs?.clear();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const loginhome()),
          (route) => false,
        );
      },
    ).show();
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Drawer Header
// ──────────────────────────────────────────────────────────────────────────────
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.isTeacher, required this.isDark});
  final bool isTeacher;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final String? name = isTeacher
        ? prefs?.getString('teachername')
        : prefs?.getString('stname');
    final String? profileUrl = isTeacher
        ? prefs?.getString('profilet')
        : prefs?.getString('profile');
    final int? barcode = isTeacher ? null : prefs?.getInt('code');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg, AppSizes.xl, AppSizes.lg, AppSizes.lg,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppSizes.radiusXl),
          bottomRight: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      child: Column(
        children: [
          // Avatar
          AppAvatar(
            imageUrl: profileUrl,
            name: name,
            radius: AppSizes.avatarLg / 2,
          ),
          const SizedBox(height: AppSizes.md),

          // Name
          Text(
            (name != null && name.isNotEmpty) ? name : 'مستخدم',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontLg,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),

          // Barcode if student
          if (barcode != null) ...[
            const SizedBox(height: AppSizes.xs),
         Center(
        child: Container(
          width: MediaQuery.of(context).size.width,
         
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: BarcodeWidget(
                backgroundColor: Colors.white,
                barcode: Barcode.code128(),
                data: prefs!.getInt("code").toString(),
                width: double.infinity,
                height: 100,
                drawText: true,
              ),
            ),
          ),
        ),
      ),
          ],
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Drawer Menu Item
// ──────────────────────────────────────────────────────────────────────────────
class _DrawerMenuItem extends StatelessWidget {
  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDestructive
        ? AppColors.error
        : theme.colorScheme.onSurface;

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      trailing: Icon(icon, color: color, size: AppSizes.iconMd),
      title: Text(
        label,
        textDirection: TextDirection.rtl,
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontMd,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      onTap: onTap,
    );
  }
}
