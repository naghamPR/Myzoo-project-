import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:myzoo_app/features/auth/data/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_snackbar.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final phoneC = TextEditingController();
  final emailC = TextEditingController();
  bool _submitting = false;
  final AuthService _service = AuthService();
  String? _profileImageUrl; // من الـ API
  File? _newProfileImage; // صورة جديدة محلية

  @override
  void initState() {
    super.initState();
    _ensureAuthAndLoad();
  }

  Future<void> _ensureAuthAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImageUrl = prefs.getString('image'); // رابط الصورة من الـ API
      phoneC.text = prefs.getString('phone') ?? '';
      emailC.text = prefs.getString('email') ?? '';
      nameC.text = prefs.getString('name') ?? '';
    });
  }

  @override
  void dispose() {
    phoneC.dispose();
    emailC.dispose();
    nameC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await _service.editProfile(
        nameC.text.trim(),
        emailC.text.trim(),
        phoneC.text.trim(),
        _newProfileImage, // null إذا لم يتم اختيار صورة
      );

      AppSnackbar.showSuccess(context, 'تم التعديل بنجاح');
      Navigator.pop(context);
    } catch (e) {
      // رسالة خطأ مناسبة للمستخدم
      String errorMessage = e.toString();
      if (errorMessage.contains('500') ||
          errorMessage.contains('Internal server error') ||
          errorMessage.contains('Server error')) {
        errorMessage = 'خطأ في البيانات المرسلة';
      } else if (errorMessage.contains('401')) {
        errorMessage = 'غير مصرح به، يرجى تسجيل الدخول مرة أخرى';
      } else if (errorMessage.contains('400')) {
        errorMessage = 'البيانات المرسلة غير صحيحة';
      } else if (errorMessage.contains('SocketException') ||
          errorMessage.contains('Network')) {
        errorMessage = 'خطأ في الاتصال بالإنترنت';
      }
      AppSnackbar.showError(context, errorMessage);
    } finally {
      setState(() => _submitting = false);
    }
  }

  Future<void> _pickProfileImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _newProfileImage = File(result.files.first.path!);
      });
    }
  }

  Widget _buildProfileImage() {
    Widget imageWidget;

    if (_newProfileImage != null) {
      imageWidget = CircleAvatar(
        radius: 50,
        backgroundImage: FileImage(_newProfileImage!),
      );
    } else if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      imageWidget = CircleAvatar(
        radius: 50,
        backgroundImage: NetworkImage(_profileImageUrl!),
      );
    } else {
      imageWidget = CircleAvatar(
        radius: 50,
        backgroundColor: Colors.grey[300],
        child: const Icon(Icons.person, size: 50, color: Colors.white),
      );
    }

    return GestureDetector(onTap: _pickProfileImage, child: imageWidget);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppScaffoldBar(title: 'الملف الشخصي'),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, left: 16, top: 16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildProfileImage(),
                        const SizedBox(height: 16),
                        // حقل الاسم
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
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'الأسم',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: nameC,
                                decoration: InputDecoration(
                                  hintText: 'الأسم',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // حقل الهاتف والبريد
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
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'رقم الهاتف المحمول',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextFormField(
                                  controller: phoneC,
                                  decoration: InputDecoration(
                                    hintText: 'الهاتف',
                                    filled: true,
                                    suffixText: '',
                                    fillColor: AppColors.labelSecondary,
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
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'البريد الإلكتروني',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextFormField(
                                  controller: emailC,
                                  decoration: InputDecoration(
                                    hintText: 'البريد',
                                    filled: true,
                                    suffixText: '',
                                    fillColor: AppColors.labelSecondary,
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
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 64),

                        // زر تغيير كلمة المرور
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/change-password');
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: MediaQuery.of(context).size.width,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.back,
                              border: Border.all(
                                width: 0.5,
                                color: AppColors.textSecondary,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'تغيير كلمة المرور',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // زر حفظ المعلومات
              Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withOpacity(0.3),
                      offset: const Offset(0, 0),
                      blurRadius: 3,
                    ),
                  ],
                  color: AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                padding: const EdgeInsets.only(
                  bottom: 12,
                  top: 30,
                  right: 8,
                  left: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 1.5,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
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
                            : const Text('حفظ المعلومات'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
