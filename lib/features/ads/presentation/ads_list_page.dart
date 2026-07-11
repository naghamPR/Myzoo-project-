// lib/features/ads/presentation/ads_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/data/ads_cache.dart';
import 'package:myzoo_app/features/ads/presentation/sub_categories_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:myzoo_app/features/ads/data/ads_service.dart';
import 'package:myzoo_app/features/ads/data/categories_service.dart';
import 'package:myzoo_app/features/ads/widgets/general_categories_row.dart';
import 'package:myzoo_app/features/ads/widgets/header_banner.dart';
import 'package:myzoo_app/features/ads/widgets/section_horizontal.dart';
import '../models/category_models.dart';

class AdsListPage extends StatefulWidget {
  const AdsListPage({super.key});

  @override
  State<AdsListPage> createState() => _AdsListPageState();
}

class _AdsListPageState extends State<AdsListPage> {
  final AdsService _adsService = AdsService();
  final CategoriesService _catService = CategoriesService();

  List<Map<String, dynamic>> _ads = [];
  List<GeneralCategory> _cats = [];
  bool _loadingAds = true;
  bool _loadingCats = true;
  String? _errorAds;
  String? _errorCats;
  String? name = 'بك في MyZoo';

  @override
  void initState() {
    super.initState();
    _loadDataOnce();
  }

  Future<void> _loadDataOnce() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      name = prefs.getString('token') != null
          ? prefs.getString('name')?.split(' ')[0]
          : '';
    });

    // تحقق إذا الكاش فيه بيانات
    if (AdsCache.ads.isNotEmpty && AdsCache.cats.isNotEmpty) {
      setState(() {
        _ads = AdsCache.ads;
        _cats = AdsCache.cats;
        _loadingAds = false;
        _loadingCats = false;
      });
      return; // لا تعيد التحميل
    }

    try {
      final ads = await _adsService.fetchAds(page: 1);
      AdsCache.ads = ads; // خزّن في الكاش
      setState(() {
        _ads = ads;
        _loadingAds = false;
      });
    } catch (e) {
      setState(() {
        _errorAds = e.toString();
        _loadingAds = false;
      });
    }

    try {
      final cats = await _catService.fetchGeneralCategories();
      AdsCache.cats = cats; // خزّن في الكاش
      setState(() {
        _cats = cats;
        _loadingCats = false;
      });
    } catch (e) {
      setState(() {
        _errorCats = e.toString();
        _loadingCats = false;
      });
    }
  }

  void _onMainCategoryTap(MainCategory mainCategory, String mainCategoryName) {
    if (mainCategory.categories.isEmpty) {
      Navigator.pushNamed(
        context,
        '/all-ads',
        arguments: {
          'title': mainCategoryName,
          'filter': {'main_categories[0]': mainCategory.id.toString()},
        },
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SubCategoriesPage(
            category: mainCategory,
            title: mainCategoryName,
          ),
        ),
      );
    }
  }

  void _openAllAds(String title, {Map<String, dynamic>? filter}) {
    Navigator.pushNamed(
      context,
      '/all-ads',
      arguments: {'title': title, 'filter': filter},
    );
  }

  /// 🔹 Skeleton Loader مع Shimmer
  Widget _buildShimmerSkeleton({double height = 120, int count = 5}) {
    return Shimmer.fromColors(
      baseColor: AppColors.textSecondary,
      highlightColor: AppColors.background,
      child: SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: count,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (ctx, i) => Container(
            width: 120,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 Widget لعرض رسالة خطأ أنيقة
  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _loadDataOnce,
            child: const Text("إعادة المحاولة"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = _ads.take(4).toList();
    final recommended = _ads.take(8).toList();
    final recent = _ads.take(10).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 194, 204, 215),
                blurRadius: 5,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: SvgPicture.asset('assets/notification.svg'),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Row(
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        'مرحباً ${name!} في MyZoo',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Image.asset('assets/logo.png'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const HeaderBanner(),
              if (_loadingCats || _loadingAds)
                SizedBox(
                  height: 600,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildShimmerSkeleton(height: 120),
                      _buildShimmerSkeleton(height: 120),
                      _buildShimmerSkeleton(height: 120),
                    ],
                  ),
                )
              else if (_errorCats != null || _errorAds != null)
                _buildError("تعذر تحميل البيانات")
              else ...[
                if (_cats.isNotEmpty) ...[
                  GeneralCategoriesRow(
                    item: _cats[0],
                    onMainTap: (m) => _onMainCategoryTap(m, m.name),
                  ),

                  SectionHorizontal(
                    title: 'إختيارات MyZoo',
                    items: featured,
                    onMore: () => _openAllAds('إختيارات MyZoo'),
                    onTap: (ad) {},
                  ),
                ],
                SizedBox(height: 15),

                if (_cats.length > 1) ...[
                  GeneralCategoriesRow(
                    item: _cats[1],
                    onMainTap: (m) => _onMainCategoryTap(m, m.name),
                  ),
                  SizedBox(height: 15),

                  SectionHorizontal(
                    title: 'توصياتنا لك',
                    items: recommended,
                    onMore: () => _openAllAds('توصياتنا لك'),
                    onTap: (ad) {},
                  ),
                ],

                SizedBox(height: 15),

                if (_cats.length > 2) ...[
                  GeneralCategoriesRow(
                    item: _cats[2],
                    onMainTap: (m) => _onMainCategoryTap(m, m.name),
                  ),

                  SectionHorizontal(
                    title: 'وصل حديثاً',
                    items: recent,
                    onMore: () => _openAllAds('وصل حديثاً'),
                    onTap: (ad) {},
                  ),
                ],
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
