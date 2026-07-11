// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:myzoo_app/features/ads/data/categories_service.dart';
import 'package:myzoo_app/features/ads/widgets/general_categories.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/constants.dart';

import '../models/category_models.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.id, required this.title});
  final int id;
  final String title;
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final CategoriesService _service = CategoriesService();
  late Future<List<GeneralCategory>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadCategories();
  }

  Future<List<GeneralCategory>> _loadCategories() async {
    try {
      return await _service.fetchGeneralCategories();
    } catch (e) {
      debugPrint('خطأ في تحميل التصنيفات: $e');
      throw _getUserFriendlyError(e);
    }
  }

  String _getUserFriendlyError(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('socketexception') ||
        errorString.contains('network') ||
        errorString.contains('internet')) {
      return 'خطأ في الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى';
    } else if (errorString.contains('timeout')) {
      return 'انتهت مهلة الاتصال. حاول مرة أخرى';
    } else if (errorString.contains('403')) {
      return 'غير مصرح بالوصول. سجل الدخول مرة أخرى';
    } else if (errorString.contains('500') || errorString.contains('server')) {
      return 'خطأ في الخادم. حاول مرة أخرى لاحقاً';
    } else if (errorString.contains('404')) {
      return 'الصفحة غير موجودة';
    } else {
      return 'حدث خطأ في تحميل التصنيفات';
    }
  }

  void _retryLoad() {
    setState(() {
      _future = _loadCategories();
    });
  }

  Widget _buildErrorWidget(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            Text(
              'عذراً، حدث خطأ',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _retryLoad,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/logo.png', width: 120, height: 120),
          const SizedBox(height: 20),
          Text(
            'لا توجد تصنيفات',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'لم نتمكن من العثور على أي تصنيفات متاحة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _retryLoad,
            icon: const Icon(Icons.refresh),
            label: const Text('تحديث'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 100,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppScaffoldBar(title: widget.title),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height - 420,
            child: RefreshIndicator(
              onRefresh: () async {
                _future = _loadCategories();
                setState(() {});
              },
              color: AppColors.primary,
              child: FutureBuilder<List<GeneralCategory>>(
                future: _future,
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return _buildShimmerLoader();
                  }

                  if (snap.hasError) {
                    return _buildErrorWidget(snap.error.toString());
                  }

                  final cats = snap.data ?? [];

                  if (cats.isEmpty) {
                    return _buildEmptyWidget();
                  }

                  if (widget.id >= cats.length) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'التصنيف المطلوب غير موجود',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: GeneralCategories(
                      item: cats[widget.id],
                      onMainTap: (m) {
                        Navigator.pushNamed(
                          context,
                          '/all-ads',
                          arguments: {
                            'title': m.name,
                            'filter': {'main_categories[0]': m.id.toString()},
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
