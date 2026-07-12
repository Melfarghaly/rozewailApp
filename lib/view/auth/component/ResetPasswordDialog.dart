import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../Core/widgets/app_widgets.dart';
import '../../../../Core/Function/Api.dart';
import '../../../../Core/Function/validation.dart';
import '../../../../Core/Constant/links.dart';

class ResetPasswordDialog extends StatefulWidget {
  const ResetPasswordDialog({Key? key}) : super(key: key);

  @override
  State<ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<ResetPasswordDialog> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isSending = false;

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      title: Text(
        'استعادة كلمة المرور',
        textDirection: TextDirection.rtl,
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontLg,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              'سيتم إرسال كلمة سر جديدة إلى الواتساب الخاص بك. تأكد من إدخال الرقم المسجل عليه واتساب.',
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm + 1.0,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: AppSizes.md),
            TextFormField(
              validator: (val) => Validator().numvalidate(val ?? ''),
              controller: _phoneNumberController,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontMd,
                color: theme.colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                labelText: 'رقم الهاتف',
                labelStyle: GoogleFonts.cairo(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                prefixIcon: const Icon(Icons.phone_android_rounded),
                hintText: 'مثال: 01012345678',
              ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: <Widget>[
        TextButton(
          onPressed: _isSending ? null : () => Navigator.of(context).pop(),
          child: Text(
            'إلغاء',
            style: GoogleFonts.cairo(
              fontSize: AppSizes.fontSm + 1.0,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.accent : AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
            minimumSize: const Size(120, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
          ),
          onPressed: _isSending ? null : _handleSubmit,
          child: _isSending
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'إرسال كلمة السر',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    fontSize: AppSizes.fontSm + 1.0,
                  ),
                ),
        ),
      ],
    );
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSending = true);
      final phoneNumber = _phoneNumberController.text.trim();
      await _sendPasswordToPhoneNumber(phoneNumber);
      if (mounted) {
        setState(() => _isSending = false);
        Navigator.of(context).pop();
        showAppSnackBar(
          context,
          message: 'تم إرسال الرسالة إلى الواتساب بنجاح',
          isSuccess: true,
        );
      }
    }
  }

  Future<void> _sendPasswordToPhoneNumber(String phoneNumber) async {
    try {
      await Api().post(
        url: '$baseurl/change-password?st_mobile=$phoneNumber',
        body: {
          "st_mobile": phoneNumber,
        },
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
