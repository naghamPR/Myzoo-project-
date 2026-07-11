import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/core/widgets/app_snackbar.dart';
import 'package:myzoo_app/features/ads/presentation/ad_detail_page.dart';
import 'package:myzoo_app/features/ads/presentation/edit_ad_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:myzoo_app/core/widgets/app_bar.dart';
import 'package:myzoo_app/features/ads/data/ads_service.dart';

class MyAdsPage extends StatefulWidget {
  final dynamic args;
  const MyAdsPage({super.key, this.args});

  @override
  State<MyAdsPage> createState() => _MyAdsPageState();
}

class _MyAdsPageState extends State<MyAdsPage> {
  final AdsService _adsService = AdsService();

  late Future<List<Map<String, dynamic>>> _future;
  int _page = 1;
  bool _loadingMore = false;
  final List<Map<String, dynamic>> _items = [];

  String _statusFilter = 'all'; // فلتر الحالة

  @override
  void initState() {
    super.initState();
    _future = _loadFirst();
  }

  Future<List<Map<String, dynamic>>> _loadFirst() async {
    final res = await _adsService.fetchMyAds();
    _items.clear();
    _items.addAll(res);
    _page = 1;
    return _items;
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    _page++;
    try {
      final next = await _adsService.fetchAds(page: _page);
      setState(() => _items.addAll(next));
    } catch (_) {
      // ignore
    } finally {
      setState(() => _loadingMore = false);
    }
  }

  Widget _buildShimmerLoader() {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) => Shimmer.fromColors(
        baseColor: AppColors.textSecondary,
        highlightColor: AppColors.background,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.textSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(id) async {
    _adsService.deleteAd(id).whenComplete(() {
      AppSnackbar.showSuccess(context, 'تم حذف الإعلان بنجاح');
      _future = _loadFirst();
    });
  }

  Widget _buildAdCard(Map<String, dynamic> ad) {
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
    final status = ad['status'] ?? '';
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
            builder: (_) =>
                AdDetailPage(ad: ad, isInWishlist: ad['is_in_wishlist']),
          ),
        );
      },
      child: Card(
        color: AppColors.white,
        shadowColor: AppColors.textSecondary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.textSecondary, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الجزء الثابت: الصورة والحالة
            Stack(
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
                            placeholder: (_, __) =>
                                Container(color: Colors.grey[300]),
                            errorWidget: (_, __, ___) =>
                                const Icon(Icons.error),
                          )
                        : Container(color: Colors.grey[300]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 15, top: 5),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: status == 'accepted'
                          ? const Color.fromARGB(255, 208, 255, 209)
                          : status == 'pending'
                          ? const Color.fromARGB(255, 255, 241, 208)
                          : const Color.fromARGB(255, 255, 198, 194),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: status == 'accepted'
                            ? Colors.green
                            : status == 'pending'
                            ? Colors.orange
                            : Colors.red,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      status == 'accepted'
                          ? 'نشط'
                          : status == 'pending'
                          ? 'معلق'
                          : 'مرفوض',
                      style: TextStyle(
                        color: status == 'accepted'
                            ? Colors.green
                            : status == 'pending'
                            ? Colors.orange
                            : Colors.red,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),

            // الجزء الديناميكي: تفاصيل الإعلان
            Expanded(
              child: SizedBox(
                height: 170,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // السعر وأزرار التعديل والحذف
                      Row(
                        children: [
                          Text(
                            '$price ر.س',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditAdPage(ad: ad),
                                    ),
                                  );
                                },
                                child: SvgPicture.asset('assets/edit.svg'),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => Directionality(
                                      textDirection: TextDirection.rtl,
                                      child: AlertDialog(
                                        backgroundColor: AppColors.white,
                                        title: Center(
                                          child: SvgPicture.asset(
                                            'assets/trash.svg',
                                            width: 60,
                                          ),
                                        ),
                                        content: const Text(
                                          "هل أنت متأكد من حذف هذا الإعلان؟",
                                          style: TextStyle(fontSize: 16),
                                          textAlign: TextAlign.center,
                                        ),
                                        actions: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.danger,
                                              ),
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(true),
                                              child: const Text("حذف"),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  side: BorderSide(
                                                    color:
                                                        AppColors.textSecondary,
                                                    width: 1,
                                                  ),
                                                ),
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                      255,
                                                      242,
                                                      242,
                                                      242,
                                                    ),
                                              ),
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(false),
                                              child: const Text(
                                                "إلغاء",
                                                style: TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );

                                  if (confirm == true) {
                                    _delete(id); // تنفيذ الحذف
                                  }
                                },
                                child: SvgPicture.asset('assets/trash.svg'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),

                      // العنوان
                      Container(
                        alignment: Alignment.centerRight,
                        height: 20,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),

                      // الوصف
                      Container(
                        alignment: Alignment.centerRight,
                        height: 35,
                        child: Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 5),

                      // الصفات (الجنس، النوع، العمر)
                      SizedBox(
                        height: 30,
                        child: Row(
                          children: [
                            if (sex.toString().isNotEmpty)
                              Container(
                                height: 25,
                                width: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.label,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  sex,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            if (sex.toString().isNotEmpty)
                              const SizedBox(width: 5),
                            if (type.toString().isNotEmpty)
                              Container(
                                height: 25,
                                width: 70,
                                decoration: BoxDecoration(
                                  color: AppColors.label,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  type,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            if (type.toString().isNotEmpty)
                              const SizedBox(width: 5),
                            if (age.toString().isNotEmpty)
                              Container(
                                height: 25,
                                width: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.label,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  age,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),

                      // المدينة والوقت
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Row(
                          children: [
                            Row(
                              children: [
                                SvgPicture.asset('assets/map.svg'),
                                const SizedBox(width: 2),
                                Text(
                                  cityName.toString().isNotEmpty
                                      ? cityName
                                      : 'بلا مدينة',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Row(
                              children: [
                                SvgPicture.asset('assets/clock.svg'),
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
                      ),
                    ],
                  ),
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

  @override
  Widget build(BuildContext context) {
    final title = 'اعلاناتي';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppScaffoldBar(title: title),
        body: Builder(
          builder: (ctx) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.labelSecondary,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  dropdownColor: AppColors.white,
                  items: const [
                    DropdownMenuItem(
                      value: 'all',
                      child: Center(child: Text('الكل')),
                    ),
                    DropdownMenuItem(
                      value: 'accepted',
                      child: Center(child: Text('نشط')),
                    ),
                    DropdownMenuItem(
                      value: 'pending',
                      child: Center(child: Text('معلق')),
                    ),
                    DropdownMenuItem(
                      value: 'rejected',
                      child: Center(child: Text('مرفوض')),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _statusFilter = val ?? 'all';
                    });
                  },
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
                    if (snap.hasError && _items.isEmpty) {
                      return Center(child: Text('خطأ: ${snap.error}'));
                    }
                    if (_items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/logo.png', width: 150),
                            Text(
                              'لا توجد نتائج',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final filteredItems = _statusFilter == 'all'
                        ? _items
                        : _items
                              .where((ad) => ad['status'] == _statusFilter)
                              .toList();

                    return RefreshIndicator(
                      onRefresh: () async {
                        _future = _loadFirst();
                        setState(() {});
                      },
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
                          itemCount:
                              filteredItems.length + (_loadingMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            if (i == filteredItems.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final ad = filteredItems[i];
                            return GestureDetector(
                              onTap: () {
                                // افتح تفاصيل الإعلان
                              },
                              child: _buildAdCard(ad),
                            );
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
