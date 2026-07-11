import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/auth/presentation/email_screen.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../../core/widgets/app_snackbar.dart';

class AuthForm extends StatefulWidget {
  final bool isRegister;
  final Future<void> Function(
    BuildContext ctx,
    String name,
    String phone,
    String email,
    String password,
  )
  onSubmit;

  const AuthForm({super.key, required this.isRegister, required this.onSubmit});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final phoneC = TextEditingController(); // سيظل للعرض فقط
  final emailC = TextEditingController();
  final passC = TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true;
  bool _isPhoneValid = false;
  String _fullPhoneNumber = ''; // الرقم الكامل مع كود الدولة
  String _selectedIsoCode = 'SA'; // لتتبع الدولة المحددة

  // متغيرات لتتبع تحقق شروط كلمة المرور
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasDigit = false;
  bool _hasSpecialChar = false;

  @override
  void initState() {
    super.initState();
    passC.addListener(_updatePasswordValidation);
  }

  void _updatePasswordValidation() {
    final value = passC.text;
    setState(() {
      _hasMinLength = value.length >= 8;
      _hasUppercase = value.contains(RegExp(r'[A-Z]'));
      _hasLowercase = value.contains(RegExp(r'[a-z]'));
      _hasDigit = value.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // في حالة التسجيل، نتحقق من صحة رقم الهاتف
    if (widget.isRegister && !_isPhoneValid) {
      AppSnackbar.showError(context, 'رقم الهاتف غير صحيح للدولة المحددة');
      return;
    }

    String phoneToSend = widget.isRegister ? _fullPhoneNumber : '';

    try {
      setState(() => isLoading = true);
      await widget.onSubmit(
        context,
        widget.isRegister ? nameC.text.trim() : '',
        phoneToSend,
        emailC.text.trim(),
        passC.text,
      );
    } catch (e) {
      AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 60),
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
            const SizedBox(width: 10),
            Image.asset('assets/logo.png', width: 50),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          widget.isRegister ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle : Icons.circle_outlined,
          size: 16,
          color: isMet ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isMet ? Colors.green : Colors.grey.shade600,
              decoration: isMet
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              decorationColor: Colors.green,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 40, bottom: 20),
            child: _buildHeader(),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.0),
                    ),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 30,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // حقول خاصة بالتسجيل فقط
                            if (widget.isRegister) ...[
                              const Text(
                                'الإسم',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: nameC,
                                decoration: InputDecoration(
                                  hintText: 'الاسم',
                                  filled: true,
                                  fillColor: AppColors.background,
                                  hintStyle: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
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
                                validator: (v) => v == null || v.isEmpty
                                    ? 'الاسم مطلوب'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'رقم الهاتف',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: InternationalPhoneNumberInput(
                                  onInputChanged: (PhoneNumber number) {
                                    setState(() {
                                      _fullPhoneNumber =
                                          number.phoneNumber ?? '';
                                      _selectedIsoCode = number.isoCode ?? 'SA';
                                    });
                                    print(
                                      'Phone changed: $_fullPhoneNumber, isoCode: $_selectedIsoCode',
                                    );
                                  },
                                  onInputValidated: (bool value) {
                                    setState(() {
                                      _isPhoneValid = value;
                                    });
                                  },
                                  selectorConfig: const SelectorConfig(
                                    selectorType:
                                        PhoneInputSelectorType.BOTTOM_SHEET,
                                    useBottomSheetSafeArea: true,
                                    setSelectorButtonAsPrefixIcon: true,
                                    leadingPadding: 8,
                                  ),
                                  ignoreBlank: false,
                                  autoValidateMode: AutovalidateMode.disabled,
                                  selectorTextStyle: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                  initialValue: PhoneNumber(
                                    isoCode: _selectedIsoCode,
                                  ),
                                  textFieldController: phoneC,
                                  formatInput: true,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        signed: true,
                                        decimal: true,
                                      ),
                                  inputBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: AppColors.textSecondary,
                                      width: 1,
                                    ),
                                  ),
                                  inputDecoration: InputDecoration(
                                    hintText: 'أدخل رقم الهاتف',
                                    filled: true,
                                    fillColor: AppColors.background,
                                    hintStyle: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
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
                                    counterText: '',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'رقم الهاتف مطلوب';
                                    }
                                    if (!_isPhoneValid) {
                                      return 'رقم الهاتف غير صحيح للدولة المحددة';
                                    }
                                    return null;
                                  },
                                  locale: 'ar',
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // حقول مشتركة
                            const Text(
                              'البريد الإلكتروني',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: emailC,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'ادخل بريدك الإلكتروني',
                                filled: true,
                                fillColor: AppColors.background,
                                hintStyle: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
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
                                  ? 'الرجاء التأكد من إدخال بريدك الالكتروني بشكل صحيح'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'كلمة المرور',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: passC,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                hintText: '************',
                                hintStyle: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                                filled: true,
                                fillColor: AppColors.background,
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
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'الرجاء إدخال كلمة المرور';
                                }
                                if (widget.isRegister) {
                                  if (!_hasMinLength ||
                                      !_hasUppercase ||
                                      !_hasLowercase ||
                                      !_hasDigit ||
                                      !_hasSpecialChar) {
                                    return 'كلمة المرور يجب أن تستوفي جميع الشروط';
                                  }
                                }
                                return null;
                              },
                            ),

                            // شروط كلمة المرور (للتسجيل فقط)
                            if (widget.isRegister) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'شروط كلمة المرور:',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildPasswordRequirement(
                                      '8 أحرف على الأقل',
                                      _hasMinLength,
                                    ),
                                    const SizedBox(height: 4),
                                    _buildPasswordRequirement(
                                      'حرف كبير (A-Z)',
                                      _hasUppercase,
                                    ),
                                    const SizedBox(height: 4),
                                    _buildPasswordRequirement(
                                      'حرف صغير (a-z)',
                                      _hasLowercase,
                                    ),
                                    const SizedBox(height: 4),
                                    _buildPasswordRequirement(
                                      'رقم (0-9)',
                                      _hasDigit,
                                    ),
                                    const SizedBox(height: 4),
                                    _buildPasswordRequirement(
                                      'رمز خاص (!@#\$%^&*)',
                                      _hasSpecialChar,
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),

                            // زر الإرسال
                            isLoading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(
                                          context,
                                        ).primaryColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                      ),
                                      child: Text(
                                        widget.isRegister
                                            ? 'إنشاء حساب'
                                            : 'تسجيل الدخول',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),

                            // نسيت كلمة المرور (لتسجيل الدخول فقط)
                            if (!widget.isRegister) ...[
                              Center(
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EmailScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'نسيت كلمة المرور؟',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            // التبديل بين تسجيل الدخول والتسجيل
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    widget.isRegister ? '/login' : '/register',
                                  );
                                },
                                child: Text(
                                  widget.isRegister
                                      ? 'لديك حساب؟ تسجيل الدخول'
                                      : 'لم تسجّل بعد؟ إنشاء حساب جديد',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
