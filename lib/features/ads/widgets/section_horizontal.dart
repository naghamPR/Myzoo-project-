import 'package:flutter/material.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/widgets/ad_card_small.dart';

class SectionHorizontal extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  final VoidCallback? onMore;
  final Function(Map) onTap;
  const SectionHorizontal({
    super.key,
    required this.title,
    required this.items,
    this.onMore,
    required this.onTap,
  });
  @override
  Widget build(BuildContext ctx) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              GestureDetector(
                onTap: onMore,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'عرض المزيد',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    SizedBox(width: 5),
                    Padding(
                      padding: EdgeInsetsGeometry.only(top: 3),
                      child: Icon(
                        Icons.arrow_forward_sharp,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 5),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 265,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (c, i) => AdCardSmall(ad: items[i]),
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: items.length,
          ),
        ),
      ],
    );
  }
}
