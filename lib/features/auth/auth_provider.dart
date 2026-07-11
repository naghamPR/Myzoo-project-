import 'package:flutter/material.dart';
import 'package:myzoo_app/routes/routes.dart';
import 'data/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _service = AuthService();
  bool isLoading = false;
  String? token;

  Future<void> login(BuildContext ctx, String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      await _service.login(email, password);
      token = await _service.getToken();
      // ScaffoldMessenger.of(ctx).clearSnackBars();
      // عرض نجاح
      // استخدم AppSnackbar.showSuccess(ctx, 'تم تسجيل الدخول');
    } catch (e) {
      if (e.toString().contains('يجب تأكيد الحساب عن طريق الكود')) {
        Navigator.pushReplacementNamed(ctx, AppRoutes.code);
      }
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgetPassword(BuildContext ctx, String email) async {
    isLoading = true;
    notifyListeners();
    try {
      await _service.forgetPassword(email);
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(
    BuildContext ctx,
    String name,
    String phone,
    String email,
    String password,
  ) async {
    isLoading = true;
    notifyListeners();
    try {
      await _service.register(name, phone, email, password);
      // token = await _service.getToken();
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verfiyCode(BuildContext ctx, String email, String code) async {
    isLoading = true;
    notifyListeners();
    try {
      await _service.verifyCode(email, code);
      // token = await _service.getToken();
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _service.logout();
    token = null;
    notifyListeners();
  }
}
