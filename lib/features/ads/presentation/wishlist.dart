// lib/features/ads/presentation/all_ads_page.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/presentation/ad_detail_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:myzoo_app/core/widgets/app_bar.dart';
import 'package:myzoo_app/features/ads/data/ads_service.dart';

class WishlistPage extends StatefulWidget {
  final dynamic args;
  const WishlistPage({super.key, this.args});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final AdsService _adsService = AdsService();

  late Future<List<Map<String, dynamic>>> _future;
  int _page = 1;
  bool _loadingMore = false;
  final List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _future = _loadFirst();
  }

  Future<List<Map<String, dynamic>>> _loadFirst() async {
    // إذا عندي فلاتر من الـ Drawer استخدمها، وإلا استخدم الفلتر القادم من args

    final res = await _adsService.fetchWishlists();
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

    final type = ad['type'] ?? '';
    final age = ad['age'] ?? '';
    final cityName = ad['city'] is Map
        ? (ad['city']['name'] ?? '').toString()
        : '';

    return Visibility(
      visible: (ad['is_in_wishlist'] ?? false),
      child: GestureDetector(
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
            children: [
              ClipRRect(
                borderRadius: BorderRadius.only(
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
                          errorWidget: (_, __, ___) => const Icon(Icons.error),
                        )
                      : Container(color: Colors.grey[300]),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 170,
                width: MediaQuery.of(context).size.width - 190,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10),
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
                        Spacer(),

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
                            width: 30,
                            height: 30,
                          ),
                        ),
                        SizedBox(width: 10),
                      ],
                    ),
                    SizedBox(height: 5),

                    Container(
                      alignment: Alignment.centerRight,
                      height: 20,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),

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
                    SizedBox(height: 5),
                    Container(
                      height: 30,
                      child: Row(
                        children: [
                          sex.toString().isNotEmpty
                              ? Container(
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
                                )
                              : SizedBox(width: 0),
                          SizedBox(width: 5),
                          type.toString().isNotEmpty
                              ? Container(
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
                                )
                              : SizedBox(width: 0),
                          SizedBox(width: 5),
                          age.toString().isNotEmpty
                              ? Container(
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
                                )
                              : SizedBox(width: 0),
                        ],
                      ),
                    ),
                    SizedBox(height: 5),

                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Row(
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset('assets/map.svg'),
                              SizedBox(width: 2),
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
                          SizedBox(width: 10),
                          Row(
                            children: [
                              SvgPicture.asset('assets/clock.svg'),
                              SizedBox(width: 2),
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
            ],
          ),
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
    final title = 'المفضلات';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppScaffoldBar(title: title),
        body: Builder(
          builder: (ctx) => Column(
            children: [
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
