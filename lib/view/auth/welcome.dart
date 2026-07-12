import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/CheckStudentExist.dart/Cubit.dart';
import '../../Controller/CheckStudentExist.dart/States.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_widgets.dart';
import '../../Core/Function/Api.dart';
import '../../Core/Function/validation.dart';
import '../../data/repo/Authrepoimpliment.dart';
import 'Login.dart';
import 'Register.dart';
import 'widgets/auth_widgets.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CheckECubit(AuthRepoim(Apiservice(Dio()))),
      child: BlocConsumer<CheckECubit, checkEsixtStates>(
        listener: _handleState,
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  final isTablet = constraints.maxWidth >= AppSizes.tabletMin;
                  return isTablet
                      ? _TabletLayout(child: _buildForm(ctx))
                      : _MobileLayout(child: _buildForm(ctx));
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleState(BuildContext context, checkEsixtStates state) {
    if (state is checkExistLoadinglState) {
      setState(() => _isLoading = true);
    } else if (state is checkExistSucceslState) {
      setState(() => _isLoading = false);
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;

      if (state.isExist == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Login(phone: _phoneController.text),
          ),
        );
        final dialog = AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dialogBackgroundColor: isDark ? AppColors.darkCard : Colors.white,
          title: 'لديك حساب بالفعل',
          desc: 'تم العثور على حسابك بنجاح. يرجى إدخال كلمة المرور لتسجيل الدخول.',
          btnOkText: 'حسناً',
          btnOkColor: AppColors.primary,
          dismissOnTouchOutside: false,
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
            color: Colors.white,
          ),
        )..show();
        Future.delayed(const Duration(seconds: 1), () => dialog.dismiss());
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const Register()),
        );
        AwesomeDialog(
          context: context,
          dialogType: DialogType.info,
          animType: AnimType.bottomSlide,
          dialogBackgroundColor: isDark ? AppColors.darkCard : Colors.white,
          title: 'حساب جديد',
          desc: 'رقم الهاتف غير مسجل في روزويل. يرجى إنشاء حساب جديد للمتابعة.',
          btnOkText: 'حسناً',
          btnOkColor: AppColors.primary,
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
            color: Colors.white,
          ),
        ).show();
      }
    } else if (state is checkExistErrorState) {
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        message: 'حدث خطأ، يرجى التأكد من الرقم والمحاولة مرة أخرى',
      );
    }
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Graphic Illustration
          Center(
            child: Container(
              height: 160,
              width: 160,
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/welcome.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.verified_user_rounded,
                  size: 80,
                  color: AppColors.primary.withOpacity(0.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),

          // User Guide Text
          Text(
            'ادخل رقم هاتفك للتحقق من حسابك',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontLg,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            'إذا كان لديك حساب مسبق على منصة روزويل، سيتم توجيهك لصفحة تسجيل الدخول، وإلا سيتم توجيهك لإنشاء حساب جديد.',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSizes.xl),

          // Custom verification phone input with visual check icon
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            validator: (value) => Validator().numvalidate(value ?? ''),
            onChanged: (_) => setState(() {}),
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'رقم الهاتف',
              prefixIcon: Icon(
                Icons.phone_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              prefix: Text(
                '',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              suffixIcon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _phoneController.text.length == 11
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 24,
                      )
                    : _phoneController.text.isNotEmpty
                        ? const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.error,
                            size: 24,
                          )
                        : null,
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xl),

          // Submit verification button
          AppButton(
            label: 'تحقق من الرقم',
            isLoading: _isLoading,
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                context.read<CheckECubit>().checkExist(_phoneController.text);
              }
            },
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Layout Wrappers
// ──────────────────────────────────────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AuthHeader(
          title: 'التحقق من رقم الهاتف',
          subtitle: 'خطوتك الأولى للوصول إلى روزويل',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left decorative panel
        Expanded(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school_rounded, size: 80, color: Colors.white),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    'Rozewail',
                    style: GoogleFonts.cairo(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    'مجتمع زويل التعليمي',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontMd,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Right form panel
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
