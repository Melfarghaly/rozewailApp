import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/login/cubit/cubit.dart';
import '../../Controller/login/cubit/states.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_widgets.dart';
import '../../Core/Function/Api.dart';
import '../../Core/Function/validation.dart';
import '../../data/repo/Authrepoimpliment.dart';
import 'Login.dart';
import 'widgets/auth_widgets.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  
  final _studentNameController = TextEditingController();
  final _studentPhoneController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _fatherPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isMaleSelected = false;
  bool _isFemaleSelected = false;
  bool _isAgree = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _studentNameController.dispose();
    _studentPhoneController.dispose();
    _fatherNameController.dispose();
    _fatherPhoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(AuthRepoim(Apiservice(Dio()))),
      child: BlocConsumer<LoginCubit, LoginStates>(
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

  void _handleState(BuildContext context, LoginStates state) {
    if (state is RegisterLoadinglState) {
      setState(() => _isLoading = true);
    } else if (state is RegisterSucceslState) {
      setState(() => _isLoading = false);
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Login(phone: _studentPhoneController.text),
        ),
      );
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        dialogBackgroundColor: isDark ? AppColors.darkCard : Colors.white,
        title: 'تم التسجيل بنجاح',
        desc: 'يرجى تسجيل الدخول باستخدام رقم هاتفك وكلمة السر.',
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
    } else if (state is RegisterErrorState) {
      setState(() => _isLoading = false);
      String errMsg = 'فشل التسجيل، يرجى التحقق من المدخلات';
      try {
        if (state.error != null && state.error['error'] != null) {
          final errObj = state.error['error'];
          if (errObj['st_mobile'] != null && errObj['st_mobile'].isNotEmpty) {
            errMsg = errObj['st_mobile'][0].toString();
          }
        }
      } catch (_) {}
      showAppSnackBar(context, message: errMsg);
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
          // Student Name
          TextFormField(
            controller: _studentNameController,
            validator: (val) => Validator().namevalidate(val ?? ''),
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'اسم الطالب رباعي',
              prefixIcon: Icon(
                Icons.person_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Student Phone
          TextFormField(
            controller: _studentPhoneController,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            validator: (val) => Validator().numvalidate(val ?? ''),
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'رقم هاتف الطالب',
              prefixIcon: Icon(
                Icons.phone_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              prefix: Text(
                '+20 ',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontSm + 1.0,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Father Name
          TextFormField(
            controller: _fatherNameController,
            validator: (val) => Validator().namevalidate(val ?? ''),
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'اسم ولي الأمر ثنائي',
              prefixIcon: Icon(
                Icons.supervised_user_circle_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Father Phone
          TextFormField(
            controller: _fatherPhoneController,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            validator: (val) => Validator().numvalidate(val ?? ''),
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'رقم هاتف ولي الأمر',
              prefixIcon: Icon(
                Icons.phone_enabled_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              prefix: Text(
                '+20 ',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontSm + 1.0,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Address
          TextFormField(
            controller: _addressController,
            validator: (val) => Validator().Emptyvalidate(val ?? ''),
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'العنوان بالتفصيل',
              prefixIcon: Icon(
                Icons.home_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              labelStyle: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),

          // Gender Selection (Premium option cards instead of checkbox)
          Text(
            'الجنس',
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            textDirection: TextDirection.rtl,
            children: [
              // Male Option Card
              Expanded(
                child: _buildGenderCard(
                  label: 'ذكر',
                  isSelected: _isMaleSelected,
                  icon: Icons.male_rounded,
                  onTap: () => setState(() {
                    _isMaleSelected = true;
                    _isFemaleSelected = false;
                  }),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              // Female Option Card
              Expanded(
                child: _buildGenderCard(
                  label: 'أنثى',
                  isSelected: _isFemaleSelected,
                  icon: Icons.female_rounded,
                  onTap: () => setState(() {
                    _isFemaleSelected = true;
                    _isMaleSelected = false;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),

          // Password
          PasswordField(
            controller: _passwordController,
            label: 'كلمة السر (حد أدنى 6 أحرف)',
            validator: (val) => Validator().passvalidate(val ?? ''),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSizes.md),

          // Confirm Password
          PasswordField(
            controller: _confirmPasswordController,
            label: 'تأكيد كلمة السر',
            validator: (val) => Validator().passvalidate(val ?? ''),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSizes.sm),

          // Terms
          TermsCheckbox(
            value: _isAgree,
            onChanged: (val) => setState(() => _isAgree = val ?? false),
          ),
          const SizedBox(height: AppSizes.lg),

          // Submit button
          AppButton(
            label: 'إنشاء حساب طالب',
            isLoading: _isLoading,
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                if (!_isMaleSelected && !_isFemaleSelected) {
                  showAppSnackBar(context, message: 'الرجاء اختيار الجنس');
                  return;
                }
                if (!_isAgree) {
                  showAppSnackBar(context, message: 'الرجاء الموافقة على الشروط والأحكام');
                  return;
                }
                if (_passwordController.text != _confirmPasswordController.text) {
                  showAppSnackBar(context, message: 'كلمتا السر غير متطابقتين');
                  return;
                }
                context.read<LoginCubit>().register(
                      _studentPhoneController.text,
                      _passwordController.text,
                      _studentNameController.text,
                      _isMaleSelected ? 'male' : 'female',
                      _fatherNameController.text,
                      _fatherPhoneController.text,
                      _addressController.text,
                    );
              }
            },
          ),
          const SizedBox(height: AppSizes.md),

          // Navigate back link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.rtl,
            children: [
              Text(
                'لديك حساب بالفعل؟',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontSm,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'تسجيل دخول',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontSm,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
        ],
      ),
    );
  }

  Widget _buildGenderCard({
    required String label,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? Colors.white : theme.colorScheme.onSurface,
        backgroundColor: isSelected
            ? AppColors.primary
            : (isDark ? AppColors.darkCard : AppColors.lightSurface),
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: AppSizes.iconSm + 2.0,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.darkIcon : AppColors.lightIcon),
          ),
          const SizedBox(width: AppSizes.sm),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Colors.white
                  : (isDark ? AppColors.darkText : AppColors.lightText),
            ),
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
          title: 'إنشاء حساب جديد',
          subtitle: 'سجل بياناتك للانضمام إلى منصة روزويل',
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
                constraints: const BoxConstraints(maxWidth: 450),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
