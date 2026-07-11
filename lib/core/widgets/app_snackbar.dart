import 'package:flutter/material.dart';
import '../constants.dart';

class AppSnackbar {
  static void showSuccess(BuildContext ctx, String message) {
    _show(ctx, message, background: AppColors.primary);
  }

  static void showError(BuildContext ctx, String message) {
    _show(ctx, message, background: AppColors.danger);
  }

  static void _show(
    BuildContext ctx,
    String message, {
    required Color background,
  }) {
    final snack = SnackBar(
      content: Center(
        child: Text(message, style: const TextStyle(color: Colors.white)),
      ),
      backgroundColor: background,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(ctx).showSnackBar(snack);
  }
}
