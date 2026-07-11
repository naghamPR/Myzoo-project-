// lib/features/ads/presentation/all_ads_page.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/models/city_models.dart';
import 'package:myzoo_app/features/ads/presentation/ad_detail_page.dart';
import 'package:shimmer/shimmer.dart';

import 'package:myzoo_app/core/widgets/app_bar.dart';
import 'package:myzoo_app/features/ads/data/ads_service.dart';
import 'package:myzoo_app/features/ads/data/categories_service.dart';
import 'package:myzoo_app/features/ads/data/cities_service.dart';

import '../models/category_models.dart';

class AllAdsPage extends StatefulWidget {
  final dynamic args;
  const AllAdsPage({super.key, this.args});

  @override
  State<AllAdsPage> createState() => _AllAdsPageState();
}

class _AllAdsPageState extends State<AllAdsPage> {
  final AdsService _adsService = AdsService();
  final CategoriesService _catService = CategoriesService();
  final CitiesService _cityService = CitiesService();

  late Future<List<Map<String, dynamic>>> _future;
  int _page = 1;
  bool _loadingMore = false;
  final List<Map<String, dynamic>> _items = [];

  // فلاتر
  List<GeneralCategory> _generalCats = [];
  List<City> _cities = [];
  final Set<int> _selectedGeneral = {};
  final Set<int> _selectedMain = {};
  final Set<int> _selectedCategory = {};
  final Set<int> _selectedCities = {};
  String? _minPrice;
  String? _maxPrice;
  String? _titleQuery;
  bool _newest = false;
  bool _oldest = false;

  // ignore: unused_field
  bool _retryLoading = false;

  @override
  void initState() {
    super.initState();
    _future = _loadFirst();
    _loadFiltersData();
  }

  Future<void> _loadFiltersData() async {
    try {
      final cats = await _catService.fetchGeneralCategories();
      final cities = await _cityService.fetchCities();
      setState(() {
        _generalCats = cats;
        _cities = cities;
      });
    } catch (e) {
      // تجاهل الأخطاء في تحميل الفلاتر
      debugPrint('خطأ في تحميل بيانات الفلاتر: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _loadFirst() async {
    try {
      final filterArg = _buildFilterQuery().isNotEmpty
          ? _buildFilterQuery()
          : (widget.args is Map
                ? widget.args['filter'] as Map<String, dynamic>?
                : null);

      final res = await _adsService.fetchAds(page: 1, filter: filterArg);
      _items.clear();
      _items.addAll(res);
      _page = 1;
      return _items;
    } catch (e) {
      debugPrint('خطأ في تحميل الإعلانات: $e');
      // إعادة رمي الخطأ مع رسالة مفهومة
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
      return 'حدث خطأ في تحميل الإعلانات: ${error.toString()}';
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    _page++;
    try {
      final next = await _adsService.fetchAds(
        page: _page,
        filter: _buildFilterQuery(),
      );
      setState(() => _items.addAll(next));
    } catch (e) {
      debugPrint('خطأ في تحميل المزيد: $e');
      _page--; // تراجع الصفحة في حالة الخطأ

      // عرض رسالة خطأ للمستخدم
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل المزيد من الإعلانات'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Map<String, dynamic> _buildFilterQuery() {
    final Map<String, dynamic> q = {};
    int i = 0;
    for (var g in _selectedGeneral) {
      q['general_categories[$i]'] = g.toString();
      i++;
    }
    i = 0;
    for (var m in _selectedMain) {
      q['main_categories[$i]'] = m.toString();
      i++;
    }
    i = 0;
    for (var c in _selectedCategory) {
      q['categories[$i]'] = c.toString();
      i++;
    }
    i = 0;
    for (var city in _selectedCities) {
      q['cities[$i]'] = city.toString();
      i++;
    }
    if (_minPrice != null && _minPrice!.isNotEmpty) q['min_price'] = _minPrice!;
    if (_maxPrice != null && _maxPrice!.isNotEmpty) q['max_price'] = _maxPrice!;
    if (_titleQuery != null && _titleQuery!.isNotEmpty) {
      q['title'] = _titleQuery!;
    }
    if (_newest) q['newest'] = '1';
    if (_oldest) q['oldest'] = '1';
    return q;
  }

  void _applyFilters() {
    setState(() {
      _future = _loadFirst();
    });
  }

  void _applySorted() {
    setState(() {
      _future = _loadFirst();
    });
  }

  void _retryLoad() {
    setState(() {
      _retryLoading = true;
      _future = _loadFirst();
    });
  }

  Widget _buildShimmerLoader() {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 170,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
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
            'لا توجد إعلانات',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'لم نتمكن من العثور على أي إعلانات تطابق بحثك',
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

  Widget _buildAdCard(Map<String, dynamic> ad, bool isInWishlist) {
    String? imageUrl;

    // صور متعددة مع url داخلي
    final images = ad['images'];
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      if (first is Map && first['url'] is String) {
        imageUrl = first['url'] as String;
      } else if (first is String) {
        imageUrl = first;
      }
    }
    // بديل من صورة التصنيف
    imageUrl ??= (ad['category'] is Map && ad['category']['image'] is String)
        ? ad['category']['image'] as String
        : null;

    final title = (ad['title'] ?? '').toString();
    final id = (ad['id'] ?? '').toString();
    final description = (ad['description'] ?? '').toString();
    final price = (ad['price'] ?? '').toString();
    final createdAt = (ad['created_at'] ?? '').toString();
    final sex = ad['sex'] ?? '';
    final type = ad['type'] ?? '';
    final age = ad['age'] ?? '';

    final cityName = ad['city'] is Map
        ? (ad['city']['name'] ?? '').toString()
        : '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdDetailPage(
              ad: ad,
              isInWishlist: ad['is_in_wishlist'] ?? false,
            ),
          ),
        );
      },
      child: Card(
        color: AppColors.white,
        shadowColor: AppColors.textSecondary.withOpacity(0.3),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: AppColors.textSecondary.withOpacity(0.3),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              child: SizedBox(
                width: 120,
                height: 170,
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.error, color: Colors.grey),
                        ),
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 170,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '$price ر.س',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              ad['is_in_wishlist'] =
                                  !(ad['is_in_wishlist'] ?? false);
                            });
                            AdsService().addToWishlists(id);
                          },
                          child: SvgPicture.asset(
                            (ad['is_in_wishlist'] ?? false)
                                ? 'assets/heartDark.svg'
                                : 'assets/heart.svg',
                            width: 24,
                            height: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        if (sex.isNotEmpty)
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: AppColors.label,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              sex,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        if (type.isNotEmpty) ...[
                          const SizedBox(width: 5),
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: AppColors.label,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              type,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                        if (age.isNotEmpty) ...[
                          const SizedBox(width: 5),
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: AppColors.label,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              age,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset(
                              'assets/map.svg',
                              width: 14,
                              height: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              cityName.isNotEmpty ? cityName : 'بلا مدينة',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Row(
                          children: [
                            SvgPicture.asset(
                              'assets/clock.svg',
                              width: 14,
                              height: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              createdAt.isNotEmpty ? _ago(createdAt) : '',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ago(String iso) {
    try {
      final d = DateTime.parse(iso);
      final diff = DateTime.now().difference(d);
      if (diff.inDays >= 1) return 'قبل ${diff.inDays} يوم';
      if (diff.inHours >= 1) return 'قبل ${diff.inHours} ساعة';
      if (diff.inMinutes >= 1) return 'قبل ${diff.inMinutes} دقيقة';
      return 'الآن';
    } catch (_) {
      return '';
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: FractionallySizedBox(
              heightFactor: 0.85,
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  return Column(
                    children: [
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          padding: const EdgeInsets.all(12),
                          child: ListView(
                            children: [
                              const Text(
                                'تصفية',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const Divider(),
                              const Text(
                                'التصنيفات',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),

                              for (var g in _generalCats)
                                ExpansionTile(
                                  title: Text(g.name),
                                  children: [
                                    for (var m in g.mainCategories)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: ExpansionTile(
                                          title: Text(m.name),
                                          children: [
                                            for (var c in m.categories)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 32,
                                                    ),
                                                child: CheckboxListTile(
                                                  title: Text(c.name),
                                                  value: _selectedCategory
                                                      .contains(c.id),
                                                  onChanged: (val) {
                                                    setModalState(() {
                                                      if (val == true) {
                                                        _selectedCategory.add(
                                                          c.id,
                                                        );
                                                        _selectedMain.add(m.id);
                                                        _selectedGeneral.add(
                                                          g.id,
                                                        );
                                                      } else {
                                                        _selectedCategory
                                                            .remove(c.id);
                                                      }
                                                    });
                                                  },
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),

                              const Divider(),
                              const Text(
                                'المدن',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              for (var city in _cities)
                                CheckboxListTile(
                                  title: Text(city.name),
                                  value: _selectedCities.contains(city.id),
                                  onChanged: (val) {
                                    setModalState(() {
                                      if (val == true) {
                                        _selectedCities.add(city.id);
                                      } else {
                                        _selectedCities.remove(city.id);
                                      }
                                    });
                                  },
                                ),

                              const Divider(),
                              const Text(
                                'السعر',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.white,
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
                                      width: 1,
                                    ),
                                  ),
                                  hintText: 'السعر الأدنى',
                                ),
                                keyboardType: TextInputType.number,
                                onChanged: (v) => _minPrice = v,
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.white,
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
                                      width: 1,
                                    ),
                                  ),
                                  hintText: 'السعر الأعلى',
                                ),
                                keyboardType: TextInputType.number,
                                onChanged: (v) => _maxPrice = v,
                              ),
                              const SizedBox(height: 10),

                              const Divider(),
                              const Text(
                                'بحث بالاسم',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.white,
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
                                      width: 1,
                                    ),
                                  ),
                                  hintText: 'عنوان الإعلان',
                                ),
                                onChanged: (v) => _titleQuery = v,
                              ),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              offset: const Offset(0, -2),
                              blurRadius: 6,
                            ),
                          ],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            _applyFilters();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('تطبيق الفلاتر'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.args is Map && widget.args['title'] != null
        ? widget.args['title'] as String
        : 'جميع الإعلانات';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppScaffoldBar(title: title),
        body: Builder(
          builder: (ctx) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _openFilterSheet,
                      child: Container(
                        height: 40,
                        width: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.textSecondary,
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text('تصفية'),
                            Icon(Icons.keyboard_arrow_left),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      icon: Container(
                        height: 40,
                        width: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.textSecondary,
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text('ترتيب حسب'),
                            Icon(Icons.keyboard_arrow_down_sharp),
                          ],
                        ),
                      ),
                      onSelected: (val) {
                        setState(() {
                          _newest = val == 'newest';
                          _oldest = val == 'oldest';
                        });
                        _applySorted();
                      },
                      itemBuilder: (ctx) => const [
                        PopupMenuItem(
                          value: 'newest',
                          child: Text('أضيف حديثا'),
                        ),
                        PopupMenuItem(value: 'oldest', child: Text('الأقدم')),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _future,
                  builder: (ctx, snap) {
                    if (snap.connectionState == ConnectionState.waiting &&
                        _items.isEmpty) {
                      return _buildShimmerLoader();
                    }

                    if (snap.hasError) {
                      return _buildErrorWidget(snap.error.toString());
                    }

                    if (_items.isEmpty) {
                      return _buildEmptyWidget();
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        _future = _loadFirst();
                        setState(() {});
                      },
                      color: AppColors.primary,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (scrollInfo) {
                          if (!_loadingMore &&
                              scrollInfo.metrics.pixels >=
                                  scrollInfo.metrics.maxScrollExtent - 200) {
                            _loadMore();
                          }
                          return false;
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _items.length + (_loadingMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            if (i == _items.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final ad = _items[i];
                            bool isInWishlist = ad['is_in_wishlist'] ?? false;
                            return _buildAdCard(ad, isInWishlist);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
