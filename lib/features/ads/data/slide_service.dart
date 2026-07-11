// lib/features/home/data/slide_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:myzoo_app/core/constants.dart';

class SlideService {
  final String baseUrl = "$apiBase/slide"; // عدّل الرابط

  Future<List<dynamic>> fetchSlides() async {
    final resp = await http.get(Uri.parse(baseUrl));
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(resp.body);
      final List<dynamic> slides = body['data']?['slide'] ?? [];
      // بافتراض أن الـ API يرجع قائمة صور مثل: [{"image":"url1"}, {"image":"url2"}]
      // ignore: unnecessary_cast
      return slides;
    } else {
      throw Exception("فشل جلب السلايدات");
    }
  }
}
