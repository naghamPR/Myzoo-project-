import 'package:flutter/material.dart';
import 'package:myzoo_app/features/auth/data/auth_service.dart';
import '../../../core/constants.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_snackbar.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final oldPasswordC = TextEditingController();
  final newPasswordC = TextEditingController();
  final confirmPasswordC = TextEditingController();

  bool _submitting = false;

  // متغيرات إظهار/إخفاء كلمات المرور
  bool _showOldPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  // متغيرات لتتبع تحقق شروط كلمة المرور الجديدة
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasDigit = false;
  bool _hasSpecialChar = false;

  final AuthService _service = AuthService();

  @override
  void initState() {
    super.initState();
    newPasswordC.addListener(_updatePasswordValidation);
  }

  void _updatePasswordValidation() {
    final value = newPasswordC.text;
    print('Updating validation for: $value'); // للتأكد من عمل المستمع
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
    oldPasswordC.dispose();
    newPasswordC.dispose();
    confirmPasswordC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await _service.changePassword(
        oldPasswordC.text.trim(),
        newPasswordC.text.trim(),
        confirmPasswordC.text.trim(),
      );

      if (mounted) {
        AppSnackbar.showSuccess(context, 'تم تغيير كلمة المرور بنجاح');
        Navigator.restorablePushReplacementNamed(context, 'login');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: isMet ? Colors.green : Colors.grey.shade400,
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
              decorationThickness: 2,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppScaffoldBar(title: 'تعديل كلمة السر'),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // كلمة المرور القديمة
                              const Text(
                                'كلمة المرور الحالية',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: oldPasswordC,
                                obscureText: !_showOldPassword,
                                decoration: InputDecoration(
                                  hintText: 'كلمة المرور الحالية',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      _showOldPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _showOldPassword = !_showOldPassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'الرجاء إدخال كلمة المرور الحالية';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 20),

                              // كلمة المرور الجديدة
                              const Text(
                                'كلمة المرور الجديدة',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: newPasswordC,
                                obscureText: !_showNewPassword,
                                decoration: InputDecoration(
                                  hintText: 'كلمة المرور الجديدة',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      _showNewPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _showNewPassword = !_showNewPassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'الرجاء إدخال كلمة المرور الجديدة';
                                  }
                                  return null;
                                },
                              ),

                              // شروط كلمة المرور الجديدة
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

                                    // رسالة تحقق إضافية
                                    if (newPasswordC.text.isNotEmpty &&
                                        !(_hasMinLength &&
                                            _hasUppercase &&
                                            _hasLowercase &&
                                            _hasDigit &&
                                            _hasSpecialChar))
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          'كلمة المرور يجب أن تستوفي جميع الشروط',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.orange.shade700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // تأكيد كلمة المرور
                              const Text(
                                'تأكيد كلمة المرور الجديدة',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: confirmPasswordC,
                                obscureText: !_showConfirmPassword,
                                decoration: InputDecoration(
                                  hintText: 'تأكيد كلمة المرور الجديدة',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      _showConfirmPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _showConfirmPassword =
                                            !_showConfirmPassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value != newPasswordC.text) {
                                    return 'كلمة المرور غير متطابقة';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // زر الحفظ
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withOpacity(0.3),
                      offset: const Offset(0, -2),
                      blurRadius: 3,
                    ),
                  ],
                  color: AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 12,
                ),
                child: Center(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width / 1.5,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('تغيير كلمة المرور'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
