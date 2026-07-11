import 'package:flutter/material.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/models/category_models.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GeneralCategoriesRow extends StatelessWidget {
  final GeneralCategory item;
  final void Function(MainCategory) onMainTap;
  const GeneralCategoriesRow({
    super.key,
    required this.item,
    required this.onMainTap,
  });
  @override
  Widget build(BuildContext context) {
    // return Column(
    //   children: items.map((g) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/all-ads',
                    arguments: {
                      'title': item.name,
                      'filter': {'general_categories[0]': item.id.toString()},
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'عرض الكل',
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        color: AppColors.primary,
                      ),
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
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: item.mainCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 0),
              itemBuilder: (ctx, i) {
                final m = item.mainCategories[i];
                return GestureDetector(
                  onTap: () => onMainTap(m),
                  child: Container(
                    width: 100,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              height: 75,
                              width: 80,
                              imageUrl: m.image,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          m.name,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
    //   }).toList(),
    // );
  }
}
