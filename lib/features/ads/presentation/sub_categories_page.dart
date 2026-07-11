// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:myzoo_app/features/ads/widgets/main_categories.dart';
import '../../../core/widgets/app_bar.dart';
import '../models/category_models.dart';

class SubCategoriesPage extends StatefulWidget {
  const SubCategoriesPage({
    super.key,
    required this.category,
    required this.title,
  });
  final String title;
  final MainCategory category;
  @override
  State<SubCategoriesPage> createState() => _SubCategoriesPageState();
}

class _SubCategoriesPageState extends State<SubCategoriesPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppScaffoldBar(title: widget.title),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height - 100,
            child: MainCategories(
              item: widget.category,
              onMainTap: (m) {
                Navigator.pushNamed(
                  context,
                  '/all-ads',
                  arguments: {
                    'title': m.name,
                    'filter': {'categories[0]': m.id.toString()},
                  },
                );
              },
            ),
          ),
          SizedBox(height: 5),
        ],
      ),
    );
  }
}
