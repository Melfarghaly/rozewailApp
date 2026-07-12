import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class CustomActionoptin extends StatelessWidget {
  final void Function() onDeleteConfirmed;
  final void Function()? onEdit;
  final String? titleEdit;
  final String titleDelete;
  final String contenttitleDelete;
  final String contenDelte;

  const CustomActionoptin({
    Key? key,
    required this.onDeleteConfirmed,
    this.onEdit,
    this.titleEdit,
    required this.titleDelete,
    required this.contenttitleDelete,
    required this.contenDelte,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      contentPadding: EdgeInsets.zero,
      content: Container(
        width: double.maxFinite,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (titleEdit != null && onEdit != null) ...[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
                onTap: onEdit,
                title: Text(
                  titleEdit!,
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontMd,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                leading: Icon(
                  Icons.edit_rounded,
                  color: isDark ? AppColors.accent : AppColors.primary,
                ),
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ],
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
              onTap: () {
                // Show confirmation dialog before deleting
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      side: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    title: Text(
                      contenttitleDelete,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.cairo(
                        fontSize: AppSizes.fontLg,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    content: Text(
                      contenDelte,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.cairo(
                        fontSize: AppSizes.fontMd,
                        color: theme.colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                    actionsAlignment: MainAxisAlignment.spaceBetween,
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          "إلغاء",
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1.0,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Dismiss confirmation dialog
                          Navigator.of(context).pop(); // Dismiss option sheet dialog
                          onDeleteConfirmed();
                        },
                        child: Text(
                          "حذف",
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1.0,
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              title: Text(
                titleDelete,
                style: GoogleFonts.cairo(
                  fontSize: AppSizes.fontMd,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
                textDirection: TextDirection.rtl,
              ),
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
