import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:myzoo_app/core/constants.dart';
// import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/models/category_models.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GeneralCategories extends StatelessWidget {
  final GeneralCategory item;
  final void Function(MainCategory) onMainTap;
  const GeneralCategories({
    super.key,
    required this.item,
    required this.onMainTap,
  });
  @override
  Widget build(BuildContext context) {
    // return Column(
    //   children: items.map((g) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 420,
          child: AlignedGridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            itemCount: item.mainCategories.length,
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
                      Container(
                        height: 40,
                        alignment: Alignment.center,
                        child: Text(
                          m.name,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
