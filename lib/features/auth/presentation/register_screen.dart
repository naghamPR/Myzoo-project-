import 'package:flutter/material.dart';
import 'package:myzoo_app/core/widgets/logo_background.dart';
import 'package:provider/provider.dart';
import '../auth_provider.dart';
import 'auth_form.dart';

import '../../../core/widgets/app_snackbar.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      // appBar: const AppScaffoldBar(title: 'إنشاء حساب'),
      body: LogoBackground(
        child: Center(
          child: AuthForm(
            isRegister: true,
            onSubmit: (ctx, name, phone, email, password) async {
              try {
                await auth.register(ctx, name, phone, email, password);
                AppSnackbar.showSuccess(ctx, 'تم إنشاء الحساب');
                Navigator.pushReplacementNamed(ctx, '/code');
              } catch (e) {
               AppSnackbar.showError(ctx, e.toString().substring(10));
              }
            },
          ),
        ),
      ),
    );
  }
}
