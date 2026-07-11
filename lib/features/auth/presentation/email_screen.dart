import 'package:flutter/material.dart';
import 'package:myzoo_app/core/widgets/logo_background.dart';
import 'package:myzoo_app/features/auth/presentation/email_form.dart';
import 'package:provider/provider.dart';
import '../auth_provider.dart';


import '../../../core/widgets/app_snackbar.dart';

class EmailScreen extends StatelessWidget {
  const EmailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 240, 243),
      // appBar: const AppScaffoldBar(title: 'تسجيل الدخول'),
      body: LogoBackground(
        child: Center(
          child: SingleChildScrollView(
            child: EmailForm(
             
              onSubmit: (ctx, email) async {
                try {
                  await auth.forgetPassword(ctx, email);
                  AppSnackbar.showSuccess(ctx, 'تم ارسال الرابط للإيميل');
                  Navigator.pushReplacementNamed(ctx, '/login');
                } catch (e) {
                  AppSnackbar.showError(ctx, e.toString());
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
