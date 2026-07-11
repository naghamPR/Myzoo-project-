import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants.dart';
import '../models/category_models.dart';

class CategoriesService {
  Future<List<GeneralCategory>> fetchGeneralCategories() async {
    final res = await http.get(Uri.parse('$apiBase/general-category'));

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);
      final List<dynamic> cats = body['data']?['category'] ?? [];
      return cats
          .map((e) => GeneralCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('فشل جلب التصنيفات: ${res.statusCode}');
    }
  }

  Future<List<MainCategory>> fetchMainCategories() async {
    final res = await http.get(Uri.parse('$apiBase/main-category'));

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);

      final List<dynamic> cats = body['data']?['category'] ?? [];
      print(cats);
      return cats
          .map((e) => MainCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('فشل جلب التصنيفات: ${res.statusCode}');
    }
  }
}
