import 'package:flutter/material.dart';
import 'package:flutter_pin_code_fields/flutter_pin_code_fields.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/auth/data/auth_service.dart';
import '../../../core/widgets/app_snackbar.dart';

class CodeForm extends StatefulWidget {
  final Future<void> Function(BuildContext ctx, String email, String code)
  onSubmit;

  const CodeForm({super.key, required this.onSubmit});

  @override
  State<CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends State<CodeForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final AuthService _service = AuthService();

  final codeC = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    codeC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    String? email = await _service.getEmail();

    try {
      await widget.onSubmit(context, email!, codeC.text.trim());
      // AppSnackbar.showSuccess(context, 'الكود صحيح');
      // التحويل بعد النجاح
    } catch (e) {
      AppSnackbar.showError(context, e.toString());
    }

    setState(() {
      isLoading = false;
    });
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
            'تحقق من إيميلك',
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
                      'ادخل الكود',
                      style: TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 6),

                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: PinCodeFields(
                        animationDuration: const Duration(milliseconds: 200),
                        animationCurve: Curves.easeInOut,
                        switchInAnimationCurve: Curves.easeIn,
                        switchOutAnimationCurve: Curves.easeOut,
                        animation: Animations.slideInDown,
                        length: 6,
                        fieldBorderStyle: FieldBorderStyle.square,
                        responsive: true,
                        fieldHeight: 33.0,
                        fieldWidth: 33.0,
                        borderWidth: 1.0,
                        controller: codeC,
                        activeBorderColor: AppColors.primary,
                        activeBackgroundColor: AppColors.white,
                        borderRadius: BorderRadius.circular(10.0),
                        keyboardType: TextInputType.text,
                        autoHideKeyboard: true,
                        fieldBackgroundColor: AppColors.white,
                        borderColor: AppColors.textPrimary,
                        textStyle: const TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        onComplete: (output) {
                          codeC.text = output;
                        },
                      ),
                    ),

                    const SizedBox(height: 20),
                    isLoading
                        ? Center(child: CircularProgressIndicator())
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submit,
                              child: Text(
                                'متابعة',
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
