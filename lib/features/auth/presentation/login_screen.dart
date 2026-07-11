import 'package:flutter/material.dart';
import 'package:myzoo_app/core/widgets/logo_background.dart';

import 'package:provider/provider.dart';
import '../auth_provider.dart';
import 'auth_form.dart';

import '../../../core/widgets/app_snackbar.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 240, 243),
      // appBar: const AppScaffoldBar(title: 'تسجيل الدخول'),
      body: LogoBackground(
        child: Center(
          child: AuthForm(
            isRegister: false,
            onSubmit: (ctx, name, phone, email, password) async {
              try {
                await auth.login(ctx, email, password);
                AppSnackbar.showSuccess(ctx, 'تم تسجيل الدخول');
                Navigator.pushReplacementNamed(ctx, '/home');
              } catch (e) {
                if (e.toString().contains('your code')) {
                  Navigator.pushReplacementNamed(ctx, '/code');
                } else {
                  AppSnackbar.showError(ctx, e.toString().substring(10));
                }
              }
            },
          ),
        ),
      ),
    );
  }
}
