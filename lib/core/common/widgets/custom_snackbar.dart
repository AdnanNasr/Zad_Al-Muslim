import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void showMessage(
  String message, {
  required BuildContext context,
  bool isError = true,
}) {
  final colors = Theme.of(context).colorScheme;
  final background = isError ? colors.errorContainer : colors.primaryContainer;
  final foreground = isError
      ? colors.onErrorContainer
      : colors.onPrimaryContainer;
  ScaffoldMessenger.of(context).clearSnackBars();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
      padding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      duration: const Duration(seconds: 3),
      content: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: foreground.withValues(alpha: .25),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isError ? Icons.info_outline_rounded : Icons.check_circle_rounded,
              color: foreground,
              size: 22.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: foreground,
                  fontFamily: "Cairo",
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
