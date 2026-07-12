import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zewail_community/Core/service/notification.dart';

import '../../Controller/login/cubit/cubit.dart';
import '../../Controller/login/cubit/states.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_widgets.dart';
import '../../Core/Function/Api.dart';
import '../../Core/Function/validation.dart';
import '../../data/repo/Authrepoimpliment.dart';
import '../../main.dart';
import '../PostsAndUsers/HomePage.dart';
import 'widgets/auth_widgets.dart';

class LoginTeacher extends StatefulWidget {
  const LoginTeacher({super.key});

  @override
  State<LoginTeacher> createState() => _LoginTeacherState();
}

class _LoginTeacherState extends State<LoginTeacher> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isChecked = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(AuthRepoim(Apiservice(Dio()))),
      child: BlocConsumer<LoginCubit, LoginStates>(
        listener: _handleState,
        builder: (context, state) {
          if (state is CheckBoxToggled) {
            _isChecked = state.isChecked;
          }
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
    if (state is LoginTeacherLoadinglState) {
      setState(() => _isLoading = true);
    } else if (state is LoginTeacherSucceslState) {
      setState(() => _isLoading = false);

      if (state.teacherdata.accessToken != null) {
        prefs!.setString("token", state.teacherdata.accessToken!);
      }
      prefs!.setInt("teacherid", state.teacherdata.teacher!.tId!);
      prefs!.setString("teachername", state.teacherdata.teacher!.tName!);
      prefs!.setBool("ist", state.teacherdata.isTeacher!);

      if (state.teacherdata.teacher!.profile != null) {
        prefs!.setString("profilet", state.teacherdata.teacher!.profile!);
      }
        fetchFCMToken();
      showAppSnackBar(
        context,
        message: 'تم تسجيل الدخول بنجاح',
        isSuccess: true,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } else if (state is LoginTeacherErrorState) {
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        message: 'حدث خطأ، يرجى التأكد من الرقم والرمز السري',
      );
    }
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '(للمدرسين فقط) سجل الدخول الآن بحسابك',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontLg,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.xl),

          // Phone / Teacher Number Field
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            validator: (val) => Validator().numvalidate(val ?? ''),
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontMd,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: 'رقم هاتف المدرس',
              prefixIcon: Icon(
                Icons.phone_rounded,
                size: AppSizes.iconSm,
                color: theme.colorScheme.outline,
              ),
              prefix: Text(
                '+20 ',
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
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

          // Password Field
          PasswordField(
            controller: _passwordController,
            label: 'كلمة السر',
            validator: (val) => Validator().passvalidate(val ?? ''),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSizes.sm),

          // Terms
          TermsCheckbox(
            value: _isChecked,
            onChanged: (val) =>
                context.read<LoginCubit>().toggleCheckBox(val ?? false),
          ),
          const SizedBox(height: AppSizes.xl),

          // Login Button
          AppButton(
            label: 'دخول',
            isLoading: _isLoading,
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                context
                    .read<LoginCubit>()
                    .LoginTeacher(_phoneController.text, _passwordController.text);
              }
            },
          ),
          const SizedBox(height: AppSizes.lg),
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
          title: 'تسجيل دخول المدرس',
          subtitle: 'أدخل بياناتك للوصول إلى لوحة المدرس',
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
