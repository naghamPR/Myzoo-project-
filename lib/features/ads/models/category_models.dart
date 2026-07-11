class CategoryItem {
  final int id;
  final int? mainCategoryId;
  final String name;
  final String image;

  CategoryItem({
    required this.id,
    this.mainCategoryId,
    required this.name,
    required this.image,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> j) => CategoryItem(
    id: j['id'] ?? 0,
    mainCategoryId: j['main_category_id'] ?? j['main_category_id'],
    name: j['name'] ?? '',
    image: j['image'] ?? '',
  );
}

class MainCategory {
  final int id;
  final int generalCategoryId;
  final String name;
  final String image;
  final List<CategoryItem> categories; // هنا الفئات الفرعية داخل Main

  MainCategory({
    required this.id,
    required this.generalCategoryId,
    required this.name,
    required this.image,
    required this.categories,
  });

  factory MainCategory.fromJson(Map<String, dynamic> j) => MainCategory(
    id: j['id'] ?? 0,
    generalCategoryId: j['general_category_id'] ?? 0,
    name: j['name'] ?? '',
    image: j['image'] ?? '',
    categories:
        (j['categories'] as List<dynamic>?)
            ?.map((e) => CategoryItem.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        [],
  );
}

class GeneralCategory {
  final int id;
  final String name;
  final String image;
  final List<MainCategory> mainCategories;

  GeneralCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.mainCategories,
  });

  factory GeneralCategory.fromJson(Map<String, dynamic> j) => GeneralCategory(
    id: j['id'] ?? 0,
    name: j['name'] ?? '',
    image: j['image'] ?? '',
    mainCategories:
        (j['main_categories'] as List<dynamic>?)
            ?.map((e) => MainCategory.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        [],
  );
}
