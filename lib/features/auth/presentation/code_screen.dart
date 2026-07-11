import 'package:flutter/material.dart';
import 'package:myzoo_app/core/widgets/logo_background.dart';
import 'package:myzoo_app/features/auth/presentation/code_form.dart';

import 'package:provider/provider.dart';
import '../auth_provider.dart';

import '../../../core/widgets/app_snackbar.dart';

class CodeScreen extends StatelessWidget {
  const CodeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 240, 243),
      // appBar: const AppScaffoldBar(title: 'تسجيل الدخول'),
      body: LogoBackground(
        child: Center(
          child: SingleChildScrollView(
            child: CodeForm(
              onSubmit: (ctx, email, code) async {
                try {
                  await auth.verfiyCode(ctx, email, code);
                  AppSnackbar.showSuccess(ctx, 'الكود صحيح');
                  Navigator.pushReplacementNamed(ctx, '/home');
                } catch (e) {
                 AppSnackbar.showError(ctx, e.toString().substring(10));
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
