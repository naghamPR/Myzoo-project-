import 'package:carousel_slider/carousel_slider.dart'; // أضف في pubspec.yaml
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/core/widgets/app_bar.dart';
import 'package:myzoo_app/features/ads/widgets/_video_player_widget.dart';
import 'package:myzoo_app/features/ads/widgets/ad_card_small.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../ads/data/ads_service.dart'; // تأكد من المسار الصحيح

// ignore: must_be_immutable
class AdDetailPage extends StatefulWidget {
  final Map<String, dynamic> ad;
  bool isInWishlist;
  AdDetailPage({super.key, required this.ad, required this.isInWishlist});

  @override
  State<AdDetailPage> createState() => _AdDetailPageState();
}

class _AdDetailPageState extends State<AdDetailPage> {
  final AdsService _adsService = AdsService();
  List<Map<String, dynamic>> _relatedAds = [];

  @override
  void initState() {
    super.initState();
    _loadRelatedAds();
  }

  Future<void> _loadRelatedAds() async {
    final categoryId = widget.ad['category_id'] ?? widget.ad['category']?['id'];
    if (categoryId != null) {
      final ads = await _adsService.fetchAds(
        page: 1,
        filter: {'categories[0]': categoryId.toString()},
      );
      setState(() {
        _relatedAds = ads.where((a) => a['id'] != widget.ad['id']).toList();
      });
    }
  }

  Widget _buildMediaSlider(List<dynamic> urls) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 300,
        autoPlay: false, 
        enlargeCenterPage: false,
        viewportFraction: 1,
      ),
      items: urls.map((url) {
        final String link = url.toString();
        final isVideo = link.endsWith('.mp4') || link.endsWith('.mov');

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: isVideo
                ? VideoPlayerWidget(videoUrl: link)
                : CachedNetworkImage(
                    imageUrl: link,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: Colors.grey[300]),
                    errorWidget: (_, _, _) => const Icon(Icons.error),
                  ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRelatedAds() {
    if (_relatedAds.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'إعلانات ذات صلة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,

            itemCount: _relatedAds.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final ad = _relatedAds[i];

              return AdCardSmall(ad: ad);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final title = ad['title'] ?? '';
    final id = ad['id'] ?? '';
    final description = ad['description'] ?? '';
    final sex = ad['sex'] ?? '';
    final age = ad['age'] ?? '';
    final type = ad['type'] ?? '';
    final price = ad['price']?.toString() ?? '';
    final cityName = ad['city']?['name'] ?? '';
    final createdAt = ad['created_at'];
    final location = ad['map_address'] ?? ad['address'] ?? '';
    final phoneCall = ad['phone_call'];
    final phoneWhatsapp = ad['phone_whatsapp'];
    final name = ad['user']?['name'] ?? '';
    final created = ad['user']?['created_at'] ?? '';
    final negotiable = ad['negotiable'] == 1 ? true : false;

    final media = [
      // الفيديوهات
      if (ad['videos'] is List)
        ...(ad['videos'] as List)
            .map((e) => e is Map ? e['url'] : e.toString())
            .whereType<String>(),

      // الصور
      if (ad['images'] is List)
        ...(ad['images'] as List)
            .map((e) => e is Map ? e['url'] : e.toString())
            .whereType<String>(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppScaffoldBar(title: title),
        body: Column(
          children: [
            if (media.isNotEmpty) _buildMediaSlider(media),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$price ر.س',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  right: 16,
                                  top: 8,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      widget.isInWishlist = widget.isInWishlist
                                          ? false
                                          : true;
                                    });
                                    AdsService().addToWishlists(id.toString());
                                  },
                                  child: SvgPicture.asset(
                                    width: 30,
                                    height: 30,
                                    widget.isInWishlist
                                        ? 'assets/heartDark.svg'
                                        : 'assets/heart.svg',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(title, style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Row(
                                children: [
                                  SvgPicture.asset('assets/map.svg'),
                                  SizedBox(width: 2),
                                  Text(
                                    cityName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              VerticalDivider(),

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

                              VerticalDivider(),

                              Visibility(
                                visible: negotiable,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/message-question.svg',
                                    ),
                                    SizedBox(width: 2),
                                    Text(
                                      'قابل للنقاش',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الوصف',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            description,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'التفاصيل',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'السن',
                                style: const TextStyle(fontSize: 12),
                              ),
                              SizedBox(width: 65),
                              Text(
                                age.toString().isNotEmpty ? age : '--',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                'الجنس',
                                style: const TextStyle(fontSize: 12),
                              ),
                              SizedBox(width: 60),
                              Text(
                                sex.toString().isNotEmpty ? sex : '--',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                'اللون',
                                style: const TextStyle(fontSize: 12),
                              ),
                              SizedBox(width: 55),
                              Text(
                                type.toString().isNotEmpty ? type : '--',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تفاصيل صاحب الاعلان',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              SvgPicture.asset('assets/profile-circle.svg'),
                              SizedBox(width: 10),
                              Column(
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  Text(
                                    createdAt.isNotEmpty
                                        ? _agoUser(created)
                                        : '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 1, color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الموقع',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(location, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),

                    _buildRelatedAds(),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textSecondary,
                    offset: Offset(0, 0),
                    blurRadius: 3,
                  ),
                ],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: 12,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: Row(
                children: [
                  if (phoneWhatsapp != null &&
                      phoneWhatsapp.toString().isNotEmpty) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(
                            "https://wa.me/${phoneWhatsapp.toString()}",
                          ),
                          mode: LaunchMode.externalApplication,
                        ),

                        label: SvgPicture.asset('assets/whatsapp.svg'),

                        icon: const Text(
                          'واتساب',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (phoneCall != null && phoneCall.toString().isNotEmpty)
                    const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => launchUrl(
                        Uri(scheme: 'tel', path: phoneCall.toString()),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: AppColors.primary, width: 1),
                        ),
                        backgroundColor: const Color.fromARGB(
                          255,
                          230,
                          242,
                          255,
                        ),
                      ),
                      label: SvgPicture.asset('assets/call-calling.svg'),

                      icon: Text(
                        'اتصال',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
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

  String _agoUser(String iso) {
    try {
      final d = DateTime.parse(iso);
      final diff = DateTime.now().difference(d);
      if (diff.inDays >= 1) return 'عضو منذ ${diff.inDays} يوم';
      if (diff.inHours >= 1) return 'عضو منذ ${diff.inHours} ساعة';
      if (diff.inMinutes >= 1) return 'عضو منذ ${diff.inMinutes} دقيقة';
      return 'الآن';
    } catch (_) {
      return '';
    }
  }
}
