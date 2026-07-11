import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:myzoo_app/features/ads/models/city_models.dart';
import '../../../core/constants.dart';


class CitiesService {
  Future<List<City>> fetchCities() async {
    final res = await http.get(Uri.parse('$apiBase/city'));
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);
      final List<dynamic> cats = body['data']?['city'] ?? [];
      return cats
          .map((e) => City.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('فشل جلب المدن: ${res.statusCode}');
    }
  }
}
