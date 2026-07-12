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
import 'component/ResetPasswordDialog.dart';
import 'widgets/auth_widgets.dart';

class Login extends StatefulWidget {
  final String? phone;

  const Login({super.key, this.phone});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isChecked = false;

  @override
  void initState() {
    super.initState();
    if (widget.phone != null) _phoneController.text = widget.phone!;
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(AuthRepoim(Apiservice(Dio()))),
      child: BlocConsumer<LoginCubit, LoginStates>(
        listener: _handleState,
        builder: (context, state) {
          if (state is CheckBoxToggled) _isChecked = state.isChecked;
          return Scaffold(
            body: SafeArea(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  final isTablet = constraints.maxWidth >= AppSizes.tabletMin;
                  return isTablet
                      ? _TabletLayout(child: _buildForm(ctx, state))
                      : _MobileLayout(child: _buildForm(ctx, state));
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleState(BuildContext context, LoginStates state) {
    if (state is LoginLoadinglState) {
      setState(() => _isLoading = true);
    } else if (state is LoginSucceslState) {
      setState(() => _isLoading = false);
      _saveUserData(state);
      fetchFCMToken();
      showAppSnackBar(context,
          message: 'تم تسجيل الدخول بنجاح', isSuccess: true);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomePage()),
        (route) => false,
      );
    } else if (state is LoginErrorState) {
      setState(() => _isLoading = false);
      showAppSnackBar(context,
          message: 'حدث خطأ، تأكد من الرقم وكلمة السر');
    }
  }

  void _saveUserData(LoginSucceslState state) {
    prefs!.setString('token', state.stdata.accessToken!);
    prefs!.setInt('stid', state.stdata.student!.stId!);
    prefs!.setString('stname', state.stdata.student!.stName!);
    prefs!.setBool('ist', state.stdata.isTeacher!);
    prefs!.setString('pass', state.stdata.student!.haspass!);
    if (state.stdata.student!.cardCode != null) {
      prefs!.setInt('code', state.stdata.student!.cardCode!);
    }
    if (state.stdata.student!.profile != null) {
      prefs!.setString('profile', state.stdata.student!.profile!);
    }
  }

  Widget _buildForm(BuildContext context, LoginStates state) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SectionTitle(title: '(للطلاب فقط) سجل الدخول الآن'),
          const SizedBox(height: AppSizes.lg),

          // Phone field
          PhoneField(
            controller: _phoneController,
            validator: (val) => Validator().numvalidate(val ?? ''),
          ),
          const SizedBox(height: AppSizes.md),

          // Password field
          PasswordField(
            controller: _passwordController,
            label: 'كلمة السر او رقم الكارنيه',
            validator: (val) => Validator().passvalidate(val ?? ''),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSizes.sm),

          // Forgot password
          ForgotPasswordButton(
            onTap: () => showDialog(
              barrierDismissible: false,
              context: context,
              builder: (_) => ResetPasswordDialog(),
            ),
          ),

          // Terms
          TermsCheckbox(
            value: _isChecked,
            onChanged: (val) =>
                context.read<LoginCubit>().toggleCheckBox(val ?? false),
          ),
          const SizedBox(height: AppSizes.md),

          // Login button
          AppButton(
            label: 'دخول',
            isLoading: _isLoading,
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                context.read<LoginCubit>().Login(
                      _phoneController.text,
                      _passwordController.text,
                    );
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
          title: 'تسجيل دخول الطالب',
          subtitle: 'أدخل بياناتك للوصول إلى حسابك',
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
                  const Icon(Icons.school_rounded,
                      size: 80, color: Colors.white),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    'Rozewail',
                    style: GoogleFonts.cairo(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    'منصة التواصل الطلابي',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontMd,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Right form panel
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تسجيل الدخول',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontXxl,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'للطلاب فقط — أدخل بياناتك',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontSm,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.55),
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                child,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.cairo(
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }
}
