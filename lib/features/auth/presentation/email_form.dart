import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myzoo_app/core/constants.dart';
import '../../../core/widgets/app_snackbar.dart';

class EmailForm extends StatefulWidget {
  final Future<void> Function(BuildContext ctx, String email) onSubmit;

  const EmailForm({super.key, required this.onSubmit});

  @override
  State<EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<EmailForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();

  @override
  void dispose() {
    emailC.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await widget.onSubmit(context, emailC.text.trim());
      // AppSnackbar.showSuccess(
      //   context,
      //   widget.isRegister ? 'تم إنشاء الحساب' : 'تم تسجيل الدخول',
      // );
      // التحويل بعد النجاح
    } catch (e) {
      AppSnackbar.showError(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'MyZoo',
                style: GoogleFonts.acme(
                  textStyle: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColorDark,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Image.asset('assets/logo.png', width: 50),
            ],
          ),
          SizedBox(height: 20),
          Text(
            'نسيت كلمة المرور؟',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20),
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
            ),

            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'البريد الإلكتروني',
                      style: TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: emailC,
                      decoration: InputDecoration(
                        hintText: 'ادخل بريدك الإلكتروني',
                        filled: true,
                        fillColor: AppColors.background,
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.textSecondary,
                            width: 1,
                          ),
                        ),
                      ),
                      validator: (v) => v == null || !v.contains('@')
                          ? 'بريد صالح مطلوب'
                          : null,
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: Text(
                          'إرسال',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
