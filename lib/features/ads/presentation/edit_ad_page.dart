// lib/features/ads/presentation/add_ad_page.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:myzoo_app/features/ads/data/cities_service.dart';
import 'package:myzoo_app/features/ads/models/city_models.dart';
import 'package:myzoo_app/features/ads/presentation/video_player_page.dart';
import '../../../core/constants.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/ads_service.dart';
import '../data/categories_service.dart';
import '../models/category_models.dart';

class EditAdPage extends StatefulWidget {
  final Map<String, dynamic> ad;
  const EditAdPage({super.key, required this.ad});
  @override
  State<EditAdPage> createState() => _EditAdPageState();
}

class _EditAdPageState extends State<EditAdPage> {
  final _formKey = GlobalKey<FormState>();
  final titleC = TextEditingController();
  final descC = TextEditingController();
  final priceC = TextEditingController();
  final addressC = TextEditingController();
  final mapAddressC = TextEditingController();
  final phoneWhatsappC = TextEditingController();
  final phoneCallC = TextEditingController();
  final sexC = TextEditingController();
  final typeC = TextEditingController();
  final ageC = TextEditingController();

  final AdsService _service = AdsService();
  final CategoriesService _catService = CategoriesService();
  final CitiesService _cityService = CitiesService();
  List<GeneralCategory> _generalCats = [];
  List<City> _cities = [];
  GeneralCategory? _selectedGeneral;
  City? _selectedCity;
  MainCategory? _selectedMain;
  CategoryItem? _selectedCategory; // الفئة النهائية التي نرسل id لها

  bool _loadingCats = true;
  bool _loadingCity = true;
  bool _submitting = false;

  bool negotiable = true;
  List<Map<String, dynamic>> _images = [];
  List<Map<String, dynamic>> _videos = [];

  @override
  void initState() {
    super.initState();
    _images = List<Map<String, dynamic>>.from(widget.ad['images'] ?? []);
    _videos = List<Map<String, dynamic>>.from(widget.ad['videos'] ?? []);

    _ensureAuthAndLoad();
    _fetchCategories();
    _fetchCitites();
  }

  late String phone;

  Future<void> _ensureAuthAndLoad() async {
    phoneCallC.text = widget.ad['phone_call'];
    phoneWhatsappC.text = widget.ad['phone_whatsapp'];
    titleC.text = widget.ad['title'];
    descC.text = widget.ad['description'];
    ageC.text = widget.ad['age'];
    typeC.text = widget.ad['type'];
    sexC.text = widget.ad['sex'];
    priceC.text = widget.ad['price'].toString();
    mapAddressC.text = widget.ad['map_address'];
    addressC.text = widget.ad['address'];
    negotiable = widget.ad['negotiable'] == 0 ? false : true;
  }

  Future<void> _fetchCategories() async {
    setState(() => _loadingCats = true);
    try {
      final cats = await _catService.fetchGeneralCategories();
      setState(() {
        _generalCats = cats;
        _loadingCats = false;
        _selectedGeneral = _generalCats.firstWhere((element) {
          return element.id ==
              widget.ad['category']['main_category']['general_category_id'];
        });
        _selectedMain = _selectedGeneral?.mainCategories.firstWhere((element) {
          return element.id == widget.ad['category']['main_category']['id'];
        });
        _selectedCategory = _selectedMain?.categories.firstWhere((element) {
          return element.id == widget.ad['category']['id'];
        });
      });
    } catch (e) {
      setState(() => _loadingCats = false);
      AppSnackbar.showError(context, 'خطأ جلب الأقسام: $e');
    }
  }

  Future<void> _fetchCitites() async {
    setState(() => _loadingCity = true);
    try {
      final cities = await _cityService.fetchCities();
      setState(() {
        _cities = cities;
        _loadingCity = false;
        _selectedCity = _cities.firstWhere((element) {
          if (widget.ad['city_id'] != null) {
            return element.id == widget.ad['city_id'];
          } else {
            return false;
          }
        });
      });
    } catch (e) {
      setState(() => _loadingCity = false);
    }
  }

  @override
  void dispose() {
    titleC.dispose();
    descC.dispose();
    priceC.dispose();
    addressC.dispose();
    mapAddressC.dispose();
    phoneCallC.dispose();
    phoneWhatsappC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      AppSnackbar.showError(context, 'اختر الفئة النهائية أولاً');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await _service.updateAd(
        widget.ad['id'].toString(),
        titleC.text.trim(),
        descC.text.trim(),
        double.parse(priceC.text.trim()),
        _selectedCategory!.id,
        _selectedCity!.id,
        negotiable,
        phoneWhatsappC.text.trim(),
        phoneCallC.text.trim(),
        addressC.text.trim(),
        mapAddressC.text.trim(),
      );

      AppSnackbar.showSuccess(context, 'تم تعديل الإعلان');
      Navigator.pushReplacementNamed(
        context,
        'myAds',
      ); // عد للصفحة السابقة بعد النشر
    } catch (e) {
      AppSnackbar.showError(context, e.toString());
    } finally {
      setState(() => _submitting = false);
    }
  }

  Future<void> _deleteImage(int id) async {
    await _service.deleteImage(id.toString());
    setState(() => _images.removeWhere((img) => img['id'] == id));
  }

  Future<void> _deleteVideo(int id) async {
    await _service.deleteVideo(id.toString());
    setState(() => _videos.removeWhere((vid) => vid['id'] == id));
  }

  Future<void> _uploadImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.isNotEmpty) {
      final file = File(result.files.first.path!);
      await _service.uploadImages([
        file,
      ], widget.ad['id'].toString()); // رفع للـ API
      setState(() {
        _images.add({
          'id': DateTime.now().millisecondsSinceEpoch,
          'file': file,
        });
      });
    }
  }

  Future<void> _uploadVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.isNotEmpty) {
      final file = File(result.files.first.path!);
      await _service.uploadVideos([
        file,
      ], widget.ad['id'].toString()); // رفع للـ API
      setState(() {
        _videos.add({
          'id': DateTime.now().millisecondsSinceEpoch,
          'file': file,
        });
      });
    }
  }

  Widget _buildImageItem(Map<String, dynamic> img) {
    final isFile = img.containsKey('file');
    final imageWidget = isFile
        ? Image.file(img['file'], width: 100, height: 100, fit: BoxFit.cover)
        : ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              img['url'],
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          );

    return Stack(
      children: [
        imageWidget,
        Positioned(
          top: 5,
          left: 5,
          child: IconButton(
            icon: SvgPicture.asset('assets/trash.svg', width: 30),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.background,
                  title: const Text("تأكيد الحذف", textAlign: TextAlign.center),
                  content: const Text(
                    "هل تريد حذف هذه الصورة؟",
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("حذف"),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("إلغاء"),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) _deleteImage(img['id']);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVideoItem(Map<String, dynamic> vid) {
    final isFile = vid.containsKey('file');
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VideoPlayerPage(
                  url: isFile ? null : vid['url'],
                  file: isFile ? vid['file'] : null,
                ),
              ),
            );
          },
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.play_circle_fill,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        Positioned(
          top: 5,
          left: 5,
          child: IconButton(
            icon: SvgPicture.asset('assets/trash.svg', width: 30),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.background,
                  title: const Text("تأكيد الحذف", textAlign: TextAlign.center),
                  content: const Text(
                    "هل تريد حذف هذا الفيديو؟",
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("حذف"),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("إلغاء"),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) _deleteVideo(vid['id']);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppScaffoldBar(title: 'عدل إعلانك'),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, left: 16, top: 16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // العنوان
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'العنوان',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: titleC,
                                decoration: InputDecoration(
                                  hintText: 'العنوان',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'مطلوب' : null,
                              ),
                              const SizedBox(height: 12),

                              // الوصف
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'الوصف',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: descC,
                                decoration: InputDecoration(
                                  hintText: 'الوصف',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                minLines: 3,
                                maxLines: 5,
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'مطلوب' : null,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                        // السعر
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'السعر',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: priceC,
                                decoration: InputDecoration(
                                  hintText: 'السعر',
                                  filled: true,
                                  suffixText: 'ر.س',

                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                    v == null || double.tryParse(v) == null
                                    ? 'سعر صالح مطلوب'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Transform.scale(
                                    scale: 1.3,
                                    child: Checkbox(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      activeColor: AppColors.textSecondary,
                                      side: BorderSide(
                                        color: AppColors.textSecondary,
                                        width: 2,
                                      ),
                                      value: negotiable,
                                      onChanged: (value) {
                                        setState(() {
                                          print(value);
                                          negotiable = value!;
                                        });
                                      },
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'قابل للنقاش',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'القسم الرئيسي',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _loadingCats
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : DropdownButtonFormField<GeneralCategory>(
                                      initialValue: _selectedGeneral,
                                      items: _generalCats
                                          .map(
                                            (g) => DropdownMenuItem(
                                              value: g,
                                              child: Center(
                                                child: Text(g.name),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (g) {
                                        setState(() {
                                          _selectedGeneral = g;
                                          _selectedMain = null;
                                          _selectedCategory = null;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: AppColors.labelSecondary,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      dropdownColor: AppColors.white,
                                      validator: (v) =>
                                          v == null ? 'اختر قسم رئيسي' : null,
                                    ),
                              const SizedBox(height: 12),

                              // Main Category dropdown (يظهر بعد اختيار General)
                              if (_selectedGeneral != null) ...[
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'القسم الفرعي',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<MainCategory>(
                                  initialValue: _selectedMain,
                                  items: _selectedGeneral!.mainCategories.map((
                                    m,
                                  ) {
                                    return DropdownMenuItem(
                                      value: m,
                                      child: Center(child: Text(m.name)),
                                    );
                                  }).toList(),
                                  onChanged: (m) {
                                    setState(() {
                                      _selectedMain = m;
                                      _selectedCategory = null;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.labelSecondary,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  dropdownColor: AppColors.white,
                                  validator: (v) =>
                                      v == null ? 'اختر تصنيف فرعي' : null,
                                ),
                                const SizedBox(height: 12),
                              ],

                              // Category dropdown داخل الـ Main (يظهر بعد اختيار Main)
                              if (_selectedMain != null) ...[
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'القسم بعد الفرعي',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<CategoryItem>(
                                  initialValue: _selectedCategory,
                                  items: _selectedMain!.categories
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Center(child: Text(c.name)),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (c) {
                                    setState(() => _selectedCategory = c);
                                  },
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.labelSecondary,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  dropdownColor: AppColors.white,
                                  validator: (v) =>
                                      v == null ? 'اختر الفئة' : null,
                                ),
                                const SizedBox(height: 12),
                              ],

                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'المدينة',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _loadingCity
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : DropdownButtonFormField<City>(
                                      value: _selectedCity,
                                      items: _cities
                                          .map(
                                            (g) => DropdownMenuItem(
                                              value: g,
                                              child: Center(
                                                child: Text(g.name),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (g) {
                                        setState(() {
                                          _selectedCity = g;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: AppColors.labelSecondary,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      dropdownColor: AppColors.white,
                                      validator: (v) =>
                                          v == null ? 'اختر  المدينة' : null,
                                    ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'تفاصيل الموقع',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),

                              TextFormField(
                                controller: addressC,
                                decoration: InputDecoration(
                                  hintText: 'تفاصيل الموقع',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                keyboardType: TextInputType.text,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  ' رابط العنوان',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),

                              TextFormField(
                                controller: mapAddressC,
                                decoration: InputDecoration(
                                  hintText: 'رابط جوجل',
                                  filled: true,
                                  fillColor: AppColors.labelSecondary,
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
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                keyboardType: TextInputType.text,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.back,
                              border: Border.all(
                                width: 0.5,
                                color: AppColors.textSecondary,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'رقم الهاتف المحمول',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                TextFormField(
                                  controller: phoneCallC,
                                  decoration: InputDecoration(
                                    hintText: 'رقم الهاتف المحمول',
                                    filled: true,
                                    fillColor: AppColors.labelSecondary,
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
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                      v == null || double.tryParse(v) == null
                                      ? ' الهاتف مطلوب'
                                      : null,
                                ),

                                const SizedBox(height: 8),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'رقم الواتساب',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                TextFormField(
                                  controller: phoneWhatsappC,
                                  decoration: InputDecoration(
                                    hintText: 'رقم الواتساب',
                                    filled: true,
                                    fillColor: AppColors.labelSecondary,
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
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                      v == null || double.tryParse(v) == null
                                      ? ' الواتساب مطلوب'
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 12),

                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.back,
                            border: Border.all(
                              width: 0.5,
                              color: AppColors.textSecondary,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          // padding: EdgeInsets.all(16),
                          child: Theme(
                            data: Theme.of(
                              context,
                            ).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              internalAddSemanticForOnTap: false,
                              title: const Text(
                                "معلومات إضافية",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: sexC,
                                        decoration: InputDecoration(
                                          labelText: "الجنس",
                                          filled: true,
                                          fillColor: AppColors.labelSecondary,
                                          hintStyle: TextStyle(
                                            color: AppColors.textSecondary,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: AppColors.textSecondary,
                                              width: 0.5,
                                            ),
                                          ),
                                        ),
                                        // onChanged: (v) => gender = v,
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: typeC,
                                        decoration: InputDecoration(
                                          labelText: "اللون",
                                          filled: true,
                                          fillColor: AppColors.labelSecondary,
                                          hintStyle: TextStyle(
                                            color: AppColors.textSecondary,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: AppColors.textSecondary,
                                              width: 0.5,
                                            ),
                                          ),
                                        ),
                                        // onChanged: (v) => breed = v,
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: ageC,
                                        decoration: InputDecoration(
                                          labelText: "العمر",
                                          filled: true,
                                          fillColor: AppColors.labelSecondary,
                                          hintStyle: TextStyle(
                                            color: AppColors.textSecondary,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: AppColors.textSecondary,
                                              width: 0.5,
                                            ),
                                          ),
                                        ),
                                        keyboardType: TextInputType.text,
                                        // onChanged: (v) => age = v,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Divider(),

                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'الصور',

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _images.map(_buildImageItem).toList(),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _uploadImage,
                          icon: const Icon(Icons.add),
                          label: const Text("إضافة صورة"),
                        ),

                        const Divider(height: 30),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'الفيديوهات',

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _videos.map(_buildVideoItem).toList(),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _uploadVideo,
                          icon: const Icon(Icons.add),
                          label: const Text("إضافة فيديو"),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),

              // أزرار
              Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary,
                      offset: Offset(0, 0),
                      blurRadius: 3,
                    ),
                  ],
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                padding: EdgeInsets.only(
                  bottom: 12,
                  top: 30,
                  right: 8,
                  left: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.2,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('تعديل الإعلان'),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2.2,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          maximumSize: const Size(300, 50),
                          minimumSize: const Size(300, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.textSecondary,
                              width: 0.5,
                            ),
                          ),
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.textPrimary,
                        ),
                        child: const Text('إلغاء'),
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
}
