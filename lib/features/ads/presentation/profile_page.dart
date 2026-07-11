import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/widgets/app_snackbar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? name, email, phone;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    setState(() {
      name = prefs.getString('name') ?? '';
      email = prefs.getString('email') ?? '';
      phone = prefs.getString('phone') ?? '';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    AppSnackbar.showSuccess(context, 'تم تسجيل الخروج');
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/profile-circle.svg',
                    height: 40,
                    width: 40,
                  ),
                  SizedBox(width: 10),
                  Text(
                    name!,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              Divider(),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/edit');
                },
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/profile-circle_dark.svg',
                    height: 25,
                    width: 25,
                  ),
                  title: Text('عرض وتعديل الملف الشخصي'),
                  trailing: const Icon(Icons.chevron_right, size: 25),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/wishlists');
                },
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/heart.svg',
                    height: 25,
                    width: 25,
                  ),
                  title: Text('قائمة المفضلات'),
                  trailing: const Icon(Icons.chevron_right, size: 25),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/my-ads');
                },
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/fatrows.svg',
                    height: 25,
                    width: 25,
                  ),
                  title: Text('إعلاناتي'),
                  trailing: const Icon(Icons.chevron_right, size: 25),
                ),
              ),
              Divider(),
              // ListTile(
              //   leading: SvgPicture.asset(
              //     'assets/setting-2.svg',
              //     height: 25,
              //     width: 25,
              //   ),
              //   title: Text('الإعدادات'),
              //   trailing: const Icon(Icons.chevron_right, size: 25),
              // ),
              // ListTile(
              //   leading: SvgPicture.asset(
              //     'assets/message-question.svg',
              //     height: 25,
              //     width: 25,
              //   ),
              //   title: Text('الإسئلة الشائعة'),
              //   trailing: const Icon(Icons.chevron_right, size: 25),
              // ),
              ListTile(
                leading: SvgPicture.asset(
                  'assets/building.svg',
                  height: 25,
                  width: 25,
                ),
                title: Text('من نحن'),
                trailing: const Icon(Icons.chevron_right, size: 25),
              ),
              ListTile(
                leading: SvgPicture.asset(
                  'assets/sms-tracking.svg',
                  height: 25,
                  width: 25,
                ),
                title: Text('تواصل معنا'),
                trailing: const Icon(Icons.chevron_right, size: 25),
              ),
              ListTile(
                leading: SvgPicture.asset(
                  'assets/document-text.svg',
                  height: 25,
                  width: 25,
                ),
                title: Text('سياسة الخصوصية'),
                trailing: const Icon(Icons.chevron_right, size: 25),
              ),
              Divider(),

              GestureDetector(
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: AlertDialog(
                        backgroundColor: AppColors.white,
                        title: const Text("تأكيد"),
                        content: const Text(
                          "هل أنت متأكد أنك تريد تسجيل الخروج؟",
                        ),
                        actions: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text("تسجيل الخروج"),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: AppColors.primary,
                                    width: 1,
                                  ),
                                ),
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  230,
                                  242,
                                  255,
                                ),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text(
                                "إلغاء",
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  if (confirm == true) {
                    _logout(); // نفّذ عملية تسجيل الخروج
                  }
                },
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/login.svg',
                    height: 25,
                    width: 25,
                  ),
                  title: const Text('تسجيل الخروج'),
                  trailing: const Icon(Icons.chevron_right, size: 25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
