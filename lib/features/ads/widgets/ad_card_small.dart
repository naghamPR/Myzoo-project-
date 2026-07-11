import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:myzoo_app/features/ads/data/ads_service.dart';
import 'package:myzoo_app/features/ads/presentation/ad_detail_page.dart';
import '../../../core/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

// ignore: must_be_immutable
class AdCardSmall extends StatefulWidget {
  final Map<String, dynamic> ad;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onBuy;
  late bool isInWishlist = ad['is_in_wishlist'];

  AdCardSmall({
    super.key,
    required this.ad,
    this.onTap,
    this.onFavorite,
    this.onBuy,
  });

  @override
  State<AdCardSmall> createState() => _AdCardSmallState();
}

class _AdCardSmallState extends State<AdCardSmall> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final images = (widget.ad['images'] as List?) ?? [];
    final imageUrl = images.isNotEmpty
        ? images[0]['url']
        : widget.ad['category']?['image'] ?? '';
    final title = widget.ad['title'] ?? '';
    final id = widget.ad['id'] ?? '';
    final price = widget.ad['price'] ?? '';
    final sex = widget.ad['sex'] ?? '';
    final type = widget.ad['type'] ?? '';
    final age = widget.ad['age'] ?? '';
    final city = widget.ad['city']?['name'] ?? '';
    final category = widget.ad['category']?['name'] ?? '';
    final createdAt = widget.ad['created_at'] ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                AdDetailPage(ad: widget.ad, isInWishlist: widget.isInWishlist),
          ),
        );
      },
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color.fromARGB(255, 200, 209, 218),
            width: 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
              child: Stack(
                children: [
                  imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: double.infinity,
                          height: 130,
                          fit: BoxFit.cover,
                        )
                      : Container(height: 130, color: Colors.grey[200]),
                  Padding(
                    padding: const EdgeInsets.only(right: 16, top: 8),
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
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                height: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(width: 10),
                    Row(
                      children: [
                        Text(
                          '$price ر.س',
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppColors.third,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),

                        Container(
                          height: 35,
                          width: 90,
                          decoration: BoxDecoration(
                            color: AppColors.label,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      title,
                      maxLines: 1,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Row(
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

                    Row(
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset('assets/map.svg'),
                            SizedBox(width: 2),
                            Text(
                              city.toString().isNotEmpty ? city : 'بلا مدينة',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 5),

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
}
