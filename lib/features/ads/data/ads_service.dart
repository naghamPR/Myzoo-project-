import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../../core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdsService {
  final base = apiBase;

  /// جلب الإعلانات مع دعم الفلاتر
  Future<List<Map<String, dynamic>>> fetchAds({
    required int page,
    Map<String, dynamic>? filter,
  }) async {
    final queryParams = {
      'page': page.toString(),
      if (filter != null) ...filter,
    };

    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');

    final uri = Uri.parse('$base/ad').replace(queryParameters: queryParams);
    final res = await http.get(
      uri,
      headers: value == null
          ? {'Accept': 'application/json', 'Content-Type': 'application/json'}
          : {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $value',
            },
    );

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);
      final List<dynamic> adsList = body['data']?['ad']?['data'] ?? [];
      return adsList.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyAds() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/my-ads');
    final res = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);

      final List<dynamic> adsList = body['data']?['ad'] ?? [];

      return adsList.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> fetchWishlists() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/wishlists');
    final res = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(res.body);

      final List<dynamic> adsList = body['data']?['wishlits'] ?? [];

      return adsList.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<void> deleteAd(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/ad/$id');
    final res = await http.delete(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<void> deleteImage(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/ad/image/$id');
    final res = await http.delete(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
      print(res.body);
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<void> deleteVideo(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/ad/video/$id');
    final res = await http.delete(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
      print(res.body);
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  Future<void> addToWishlists(String $id) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('token');
    final uri = Uri.parse('$base/wishlists');
    final res = await http.post(
      uri,
      body: jsonEncode({'ad_id': $id}),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $value',
      },
    );

    if (res.statusCode == 200) {
    } else {
      throw Exception('فشل جلب الإعلانات: ${res.statusCode}');
    }
  }

  /// إضافة إعلان جديد
  Future<void> addAd(
    String title,
    String description,
    double price,
    int categoryId,
    int cityId,
    bool negotiable,
    String phoneWhatsapp,
    String phoneCall,
    String address,
    String mapAddress,
    String sex,
    String type,
    String age,
    List<File> images,
    List<File> videos,
  ) async {
    final uri = Uri.parse('$base/ad');
    final request = http.MultipartRequest('POST', uri);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    request.headers['Authorization'] = 'Bearer $token';

    // حقول النصوص
    request.fields.addAll({
      'title': title,
      'description': description,
      'price': price.toString(),
      'category_id': categoryId.toString(),
      'city_id': cityId.toString(),
      'negotiable': negotiable ? '1' : '0',
      'phone_whatsapp': phoneWhatsapp,
      'phone_call': phoneCall,
      'address': address,
      'map_address': mapAddress,
      'sex': sex,
      'type': type,
      'age': age,
    });

    // الصور
    for (var img in images) {
      final mimeType = lookupMimeType(img.path) ?? 'image/jpeg';
      final parts = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          'images[]',
          img.path,
          contentType: MediaType(parts[0], parts[1]),
        ),
      );
    }

    // الفيديوهات
    for (var vid in videos) {
      final mimeType = lookupMimeType(vid.path) ?? 'video/mp4';
      final parts = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          'videos[]',
          vid.path,
          contentType: MediaType(parts[0], parts[1]),
        ),
      );
    }

    final response = await request.send();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("فشل رفع الإعلان: ${response.statusCode}");
    }
  }

  Future<void> uploadImages(List<File> images, String id) async {
    print('object');
    final uri = Uri.parse('$base/ad/image');
    final request = http.MultipartRequest('POST', uri);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    request.headers['Authorization'] = 'Bearer $token';

    // حقول النصوص
    request.fields.addAll({'ad_id': id});

    // الصور
    for (var img in images) {
      final mimeType = lookupMimeType(img.path) ?? 'image/jpeg';
      final parts = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          'images[]',
          img.path,
          contentType: MediaType(parts[0], parts[1]),
        ),
      );
    }

    final response = await request.send();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("فشل رفع الإعلان: ${response.statusCode}");
    } else {
      print('object');
    }
  }

  Future<void> uploadVideos(List<File> videos, String id) async {
    final uri = Uri.parse('$base/ad/video');
    final request = http.MultipartRequest('POST', uri);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    request.headers['Authorization'] = 'Bearer $token';

    // حقول النصوص
    request.fields.addAll({'ad_id': id});

    for (var vid in videos) {
      final mimeType = lookupMimeType(vid.path) ?? 'video/mp4';
      final parts = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          'videos[]',
          vid.path,
          contentType: MediaType(parts[0], parts[1]),
        ),
      );
    }

    final response = await request.send();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("فشل رفع الإعلان: ${response.statusCode}");
    }
  }

  Future<void> updateAd(
    String id,
    String title,
    String description,
    double price,
    int categoryId,
    int cityId,
    bool negotiable,
    String phoneWhatsapp,
    String phoneCall,
    String address,
    String mapAddress,
  ) async {
    final uri = Uri.parse('$base/ad/$id');
    final request = http.MultipartRequest('POST', uri);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    request.headers['Authorization'] = 'Bearer $token';

    // حقول النصوص
    request.fields.addAll({
      'title': title,
      'description': description,
      'price': price.toString(),
      'category_id': categoryId.toString(),
      'city_id': cityId.toString(),
      'negotiable': negotiable ? '1' : '0',
      'phone_whatsapp': phoneWhatsapp,
      'phone_call': phoneCall,
      'address': address,
      'map_address': mapAddress,
      '_method': 'PUT',
    });

    final response = await request.send();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("فشل رفع الإعلان: ${response.statusCode}");
    }
  }
}
