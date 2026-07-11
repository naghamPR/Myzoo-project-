import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final base = apiBase;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$base/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', email);
    if (res.statusCode == 200 || res.statusCode == 201) {
      await prefs.setString('token', body['data']['token'] ?? '');
      await prefs.setString('name', body['data']['user']['name'] ?? '');
      await prefs.setString('email', body['data']['user']['email'] ?? '');
      await prefs.setString('phone', body['data']['user']['phone'] ?? '');
      await prefs.setString('image', body['data']['user']['image'] ?? '');
      return body;
    } else {
      throw Exception(body['message'] ?? 'Login failed');
    }
  }

  Future<void> forgetPassword(String email) async {
    final res = await http.post(
      Uri.parse('$base/forget-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    final body = jsonDecode(res.body);
    if (res.statusCode == 200 || res.statusCode == 201) {
    } else {
      throw Exception(body['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String phone,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('$base/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
      }),
    );
    final body = jsonDecode(res.body);

    if (res.statusCode == 201 || res.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      // await prefs.setString('token', body['token'] ?? '');
      await prefs.setString('name', body['data']['user']['name'] ?? '');
      await prefs.setString('phone', body['data']['user']['phone'] ?? '');
      await prefs.setString('email', body['data']['user']['email'] ?? '');
      await prefs.setString('phone', body['data']['user']['phone'] ?? '');
      await prefs.setString('image', body['data']['user']['image'] ?? '');
      return body;
    } else {
      throw Exception(body['message'][0] ?? 'Register failed');
    }
  }

  Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    final res = await http.post(
      Uri.parse('$base/verified-code'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'code': code}),
    );
    final body = jsonDecode(res.body);

    if (res.statusCode == 201 || res.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', body['data']['token'] ?? '');
      return body;
    } else {
      throw Exception(body['message'] ?? 'Register failed');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> editProfile(
    String name,
    String email,
    String phone,
    File? image,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final uri = Uri.parse('$base/update');
    final request = http.MultipartRequest('POST', uri);

    // الهيدر
    request.headers['Authorization'] = 'Bearer $token';

    // الحقول النصية
    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['phone'] = phone;

    // إذا المستخدم اختار صورة جديدة
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    // إرسال الطلب
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print('object');
    print(responseBody);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        "فشل تعديل الملف الشخصي: ${response.statusCode.toString()}",
      );
    }

    // تحديث البيانات في SharedPreferences
    final data = jsonDecode(responseBody)['data']['user'];
    print(data);
    await prefs.setString('name', data['name'] ?? '');
    await prefs.setString('phone', data['phone'] ?? '');
    await prefs.setString('email', data['email'] ?? '');
    await prefs.setString('image', data['image'] ?? '');
    print('ggg');
  }

  Future<void> changePassword(
    String old,
    String password,
    String passwordCon,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http.post(
      Uri.parse('$base/update'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'old_password': old,
        'password': password,
        'password_confirmation': passwordCon,
      }),
    );

    logout();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("فشل رفع الإعلان: ${response.statusCode}");
    }
  }
}
