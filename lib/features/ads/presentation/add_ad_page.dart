import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myzoo_app/features/ads/data/cities_service.dart';
import 'package:myzoo_app/features/ads/models/city_models.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../../core/constants.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/ads_service.dart';
import '../data/categories_service.dart';
import '../models/category_models.dart';

// ==================== نماذج البيانات ====================
class MediaFile {
  final File file;
  final File? thumbnail;

  MediaFile({required this.file, this.thumbnail});
}

class PendingSelection {
  final String? generalId;
  final String? mainId;
  final String? categoryId;
  final String? cityId;

  PendingSelection({this.generalId, this.mainId, this.categoryId, this.cityId});
}

// ==================== ويدجت تشغيل الفيديو ====================
class VideoPlayerWidget extends StatefulWidget {
  final File videoFile;
  const VideoPlayerWidget({super.key, required this.videoFile});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoController = VideoPlayerController.file(widget.videoFile);
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoController!.value.aspectRatio,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
      materialProgressColors: ChewieProgressColors(
        playedColor: AppColors.primary,
        handleColor: AppColors.primary,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.grey.shade300,
      ),
    );

    setState(() => _isInitialized = true);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isInitialized
        ? Chewie(controller: _chewieController!)
        : const Center(child: CircularProgressIndicator());
  }
}

// ==================== الصفحة الرئيسية ====================
class AddAdPage extends StatefulWidget {
  const AddAdPage({super.key});

  @override
  State<AddAdPage> createState() => _AddAdPageState();
}

class _AddAdPageState extends State<AddAdPage> with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  final _priceC = TextEditingController();
  final _addressC = TextEditingController();
  final _mapAddressC = TextEditingController();
  final _phoneWhatsappC = TextEditingController();
  final _phoneCallC = TextEditingController();
  final _typeC = TextEditingController();
  final _ageC = TextEditingController();
  String? _selectedGender = ''; // 'ذكر' أو 'أنثى'

  // Services
  final _adsService = AdsService();
  final _categoriesService = CategoriesService();
  final _citiesService = CitiesService();
  final _imagePicker = ImagePicker();

  // Data lists
  List<GeneralCategory> _generalCategories = [];
  List<City> _cities = [];

  // Selected items
  GeneralCategory? _selectedGeneral;
  City? _selectedCity;
  MainCategory? _selectedMain;
  CategoryItem? _selectedCategory;

  // State flags
  bool _isLoadingCategories = true;
  bool _isLoadingCities = true;
  bool _isSubmitting = false;
  bool _isAuthenticated = false;
  bool _isNegotiable = true;

  // Media collections
  final List<MediaFile> _images = [];
  final List<MediaFile> _videos = [];

  // Pending data
  Map<String, dynamic>? _pendingSubmission;
  PendingSelection? _pendingSelection;

  late String _userPhone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _titleC.dispose();
    _descC.dispose();
    _priceC.dispose();
    _addressC.dispose();
    _mapAddressC.dispose();
    _phoneCallC.dispose();
    _phoneWhatsappC.dispose();
    _ageC.dispose();
    _typeC.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAuthAfterResume();
    }
  }

  // ==================== دوال التهيئة ====================
  Future<void> _initializePage() async {
    await Future.wait([
      _checkAuthAndLoad(),
      _fetchCategories(),
      _fetchCities(),
    ]);
  }

  Future<void> _checkAuthAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      setState(() {
        _isAuthenticated = true;
        _userPhone = prefs.getString('phone')!;
        _phoneCallC.text = _userPhone;
        _phoneWhatsappC.text = _userPhone;
      });
      await _loadSavedFormData();
    }
  }

  Future<void> _checkAuthAfterResume() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty && !_isAuthenticated) {
      setState(() {
        _isAuthenticated = true;
        _userPhone = prefs.getString('phone')!;
        _phoneCallC.text = _userPhone;
        _phoneWhatsappC.text = _userPhone;
      });

      if (_pendingSubmission != null) {
        _submitWithSavedData();
      }
    }
  }

  // ==================== دوال جلب البيانات ====================
  Future<void> _fetchCategories() async {
    setState(() => _isLoadingCategories = true);
    try {
      final categories = await _categoriesService.fetchGeneralCategories();
      setState(() {
        _generalCategories = categories;
        _isLoadingCategories = false;
        if (_pendingSelection != null) _applyPendingSelections();
      });
    } catch (e) {
      setState(() => _isLoadingCategories = false);
      AppSnackbar.showError(context, 'خطأ جلب الأقسام: $e');
    }
  }

  Future<void> _fetchCities() async {
    setState(() => _isLoadingCities = true);
    try {
      final cities = await _citiesService.fetchCities();
      setState(() {
        _cities = cities;
        _isLoadingCities = false;
        if (_pendingSelection != null) _applyPendingSelections();
      });
    } catch (e) {
      setState(() => _isLoadingCities = false);
      AppSnackbar.showError(context, 'خطأ جلب المدن: $e');
    }
  }

  // ==================== دوال حفظ وتحميل البيانات ====================
  Future<void> _saveFormData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // حفظ النصوص
      await prefs.setString('pending_title', _titleC.text);
      await prefs.setString('pending_desc', _descC.text);
      await prefs.setString('pending_price', _priceC.text);
      await prefs.setString('pending_address', _addressC.text);
      await prefs.setString('pending_map_address', _mapAddressC.text);
      await prefs.setString('pending_phone_call', _phoneCallC.text);
      await prefs.setString('pending_phone_whatsapp', _phoneWhatsappC.text);
      await prefs.setString('pending_sex', _selectedGender!);
      await prefs.setString('pending_type', _typeC.text);
      await prefs.setString('pending_age', _ageC.text);

      // حفظ القيم المنطقية والمراجع
      await prefs.setBool('pending_negotiable', _isNegotiable);

      if (_selectedGeneral != null) {
        await prefs.setString(
          'pending_general_id',
          _selectedGeneral!.id.toString(),
        );
      }
      if (_selectedCity != null) {
        await prefs.setString('pending_city_id', _selectedCity!.id.toString());
      }
      if (_selectedMain != null) {
        await prefs.setString('pending_main_id', _selectedMain!.id.toString());
      }
      if (_selectedCategory != null) {
        await prefs.setString(
          'pending_category_id',
          _selectedCategory!.id.toString(),
        );
      }

      // حفظ مسارات الصور
      List<String> imagePaths = _images.map((m) => m.file.path).toList();
      await prefs.setStringList('pending_images', imagePaths);

      // حفظ مسارات الفيديوهات والثمبنيلات
      List<String> videoPaths = _videos.map((v) => v.file.path).toList();
      List<String> thumbnailPaths = _videos
          .where((v) => v.thumbnail != null)
          .map((v) => v.thumbnail!.path)
          .toList();
      await prefs.setStringList('pending_videos', videoPaths);
      await prefs.setStringList('pending_thumbnails', thumbnailPaths);
    } catch (e) {
      print('خطأ في حفظ البيانات: $e');
    }
  }

  Future<void> _loadSavedFormData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // تحميل النصوص
      _titleC.text = prefs.getString('pending_title') ?? '';
      _descC.text = prefs.getString('pending_desc') ?? '';
      _priceC.text = prefs.getString('pending_price') ?? '';
      _addressC.text = prefs.getString('pending_address') ?? '';
      _mapAddressC.text = prefs.getString('pending_map_address') ?? '';
      _phoneCallC.text = prefs.getString('pending_phone_call') ?? _userPhone;
      _phoneWhatsappC.text =
          prefs.getString('pending_phone_whatsapp') ?? _userPhone;
      _selectedGender = prefs.getString('pending_sex') ?? '';
      _typeC.text = prefs.getString('pending_type') ?? '';
      _ageC.text = prefs.getString('pending_age') ?? '';

      // تحميل القيم المنطقية
      _isNegotiable = prefs.getBool('pending_negotiable') ?? true;

      // تحميل الصور
      List<String>? imagePaths = prefs.getStringList('pending_images');
      if (imagePaths != null) {
        _images.clear();
        for (String path in imagePaths) {
          final file = File(path);
          if (await file.exists()) {
            _images.add(MediaFile(file: file));
          }
        }
      }

      // تحميل الفيديوهات
      List<String>? videoPaths = prefs.getStringList('pending_videos');
      List<String>? thumbnailPaths = prefs.getStringList('pending_thumbnails');

      if (videoPaths != null) {
        _videos.clear();
        for (int i = 0; i < videoPaths.length; i++) {
          final videoFile = File(videoPaths[i]);
          if (await videoFile.exists()) {
            File? thumbnailFile;
            if (thumbnailPaths != null && i < thumbnailPaths.length) {
              final thumbFile = File(thumbnailPaths[i]);
              if (await thumbFile.exists()) {
                thumbnailFile = thumbFile;
              }
            }
            _videos.add(MediaFile(file: videoFile, thumbnail: thumbnailFile));
          }
        }
      }

      // تحميل التحديدات
      _pendingSelection = PendingSelection(
        generalId: prefs.getString('pending_general_id'),
        mainId: prefs.getString('pending_main_id'),
        categoryId: prefs.getString('pending_category_id'),
        cityId: prefs.getString('pending_city_id'),
      );

      setState(() {}); // تحديث الواجهة
    } catch (e) {
      print('خطأ في تحميل البيانات: $e');
    }
  }

  Future<void> _clearSavedFormData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = [
        'pending_title',
        'pending_desc',
        'pending_price',
        'pending_address',
        'pending_map_address',
        'pending_phone_call',
        'pending_phone_whatsapp',
        'pending_sex',
        'pending_type',
        'pending_age',
        'pending_negotiable',
        'pending_general_id',
        'pending_city_id',
        'pending_main_id',
        'pending_category_id',
        'pending_images',
        'pending_videos',
        'pending_thumbnails',
      ];

      for (var key in keys) {
        await prefs.remove(key);
      }
    } catch (e) {
      print('خطأ في مسح البيانات: $e');
    }
  }

  void _applyPendingSelections() {
    if (_pendingSelection == null) return;

    // تعيين المدينة
    if (_pendingSelection!.cityId != null && _cities.isNotEmpty) {
      _selectedCity = _cities.firstWhere(
        (city) => city.id == _pendingSelection!.cityId,
        orElse: () => _cities.first,
      );
    }

    // تعيين التصنيف العام
    if (_pendingSelection!.generalId != null && _generalCategories.isNotEmpty) {
      _selectedGeneral = _generalCategories.firstWhere(
        (gen) => gen.id == _pendingSelection!.generalId,
        orElse: () => _generalCategories.first,
      );

      if (_selectedGeneral != null && _pendingSelection!.mainId != null) {
        _selectedMain = _selectedGeneral!.mainCategories.firstWhere(
          (main) => main.id == _pendingSelection!.mainId,
          orElse: () => _selectedGeneral!.mainCategories.first,
        );

        if (_selectedMain != null && _pendingSelection!.categoryId != null) {
          _selectedCategory = _selectedMain!.categories.firstWhere(
            (cat) => cat.id == _pendingSelection!.categoryId,
            orElse: () => _selectedMain!.categories.first,
          );
        }
      }
    }

    setState(() {});
  }

  // ==================== دوال الصلاحيات ====================
  Future<bool> _requestStoragePermission() async {
    if (Platform.isIOS) return true; // ImagePicker يتعامل مع الصلاحيات

    if (Platform.isAndroid) {
      if (await Permission.photos.isGranted) return true;
      final photosStatus = await Permission.photos.request();
      if (photosStatus.isGranted) return true;

      if (await Permission.storage.isGranted) return true;
      final storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    }
    return false;
  }

  Future<bool> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  void _showPermissionDeniedDialog(String permissionName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text('الإذن مطلوب'),
          content: Text(
            'التطبيق يحتاج إلى إذن $permissionName لإكمال العملية. الرجاء منح الإذن من إعدادات التطبيق.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              child: const Text('فتح الإعدادات'),
            ),
          ],
        );
      },
    );
  }

  // ==================== دوال معالجة الملفات ====================
  Future<File> _saveFileToPermanentDirectory(
    File tempFile, {
    String prefix = 'file',
  }) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final extension = tempFile.path.split('.').last;
      final fileName =
          '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final permanentFile = File('${appDir.path}/$fileName');
      await tempFile.copy(permanentFile.path);
      return permanentFile;
    } catch (e) {
      print('خطأ في حفظ الملف: $e');
      return tempFile;
    }
  }

  Future<File?> _generateVideoThumbnail(File videoFile) async {
    try {
      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoFile.path,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
      );

      if (thumbnailPath != null) {
        File thumbnailFile = File(thumbnailPath);
        if (Platform.isIOS) {
          thumbnailFile = await _saveFileToPermanentDirectory(
            thumbnailFile,
            prefix: 'thumbnail',
          );
        }
        return thumbnailFile;
      }
    } catch (e) {
      print('خطأ في إنشاء thumbnail: $e');
    }
    return null;
  }

  // ==================== دوال اختيار الوسائط ====================
  Future<void> _pickImages() async {
    final hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      _showPermissionDeniedDialog('الوصول إلى المعرض');
      return;
    }

    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      for (var pickedFile in pickedFiles) {
        File tempFile = File(pickedFile.path);

        if (Platform.isIOS) {
          tempFile = await _saveFileToPermanentDirectory(
            tempFile,
            prefix: 'image',
          );
        }

        final size = await tempFile.length();
        if (size > 5 * 1024 * 1024) {
          AppSnackbar.showError(context, 'الصورة أكبر من 5MB');
          continue;
        }

        final croppedFile = await ImageCropper().cropImage(
          sourcePath: tempFile.path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'تعديل الصورة',
              toolbarColor: AppColors.primary,
              toolbarWidgetColor: Colors.white,
              lockAspectRatio: false,
              activeControlsWidgetColor: AppColors.primary,
              backgroundColor: Colors.black,
              showCropGrid: true,
              cropFrameColor: AppColors.primary,
              cropFrameStrokeWidth: 2,
              cropGridColor: Colors.white,
              aspectRatioPresets: [
                CropAspectRatioPreset.original,
                CropAspectRatioPreset.square,
                CropAspectRatioPreset.ratio4x3,
                CropAspectRatioPreset.ratio16x9,
                CropAspectRatioPreset.ratio3x2,
              ],
            ),
            IOSUiSettings(
              title: 'تعديل الصورة',
              aspectRatioLockEnabled: false,
              resetAspectRatioEnabled: true,
              doneButtonTitle: 'تم',
              cancelButtonTitle: 'إلغاء',
            ),
          ],
        );

        if (croppedFile != null) {
          File finalFile = File(croppedFile.path);
          if (Platform.isIOS) {
            finalFile = await _saveFileToPermanentDirectory(
              finalFile,
              prefix: 'cropped_image',
            );
          }

          setState(() {
            _images.add(MediaFile(file: finalFile));
          });
        }
      }
    } catch (e) {
      AppSnackbar.showError(context, 'حدث خطأ أثناء اختيار الصور: $e');
    }
  }

  Future<void> _takePhoto() async {
    final hasPermission = await _requestCameraPermission();
    if (!hasPermission) {
      _showPermissionDeniedDialog('الكاميرا');
      return;
    }

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        File tempFile = File(pickedFile.path);
        if (Platform.isIOS) {
          tempFile = await _saveFileToPermanentDirectory(
            tempFile,
            prefix: 'camera_image',
          );
        }

        final croppedFile = await ImageCropper().cropImage(
          sourcePath: tempFile.path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'تعديل الصورة',
              toolbarColor: AppColors.primary,
              toolbarWidgetColor: Colors.white,
              lockAspectRatio: false,
              activeControlsWidgetColor: AppColors.primary,
              backgroundColor: Colors.black,
              showCropGrid: true,
              cropFrameColor: AppColors.primary,
              cropFrameStrokeWidth: 2,
              cropGridColor: Colors.white,
              aspectRatioPresets: [
                CropAspectRatioPreset.original,
                CropAspectRatioPreset.square,
                CropAspectRatioPreset.ratio4x3,
                CropAspectRatioPreset.ratio16x9,
                CropAspectRatioPreset.ratio3x2,
              ],
            ),
            IOSUiSettings(
              title: 'تعديل الصورة',
              aspectRatioLockEnabled: false,
              resetAspectRatioEnabled: true,
              doneButtonTitle: 'تم',
              cancelButtonTitle: 'إلغاء',
            ),
          ],
        );

        if (croppedFile != null) {
          File finalFile = File(croppedFile.path);
          if (Platform.isIOS) {
            finalFile = await _saveFileToPermanentDirectory(
              finalFile,
              prefix: 'cropped_camera',
            );
          }

          setState(() {
            _images.add(MediaFile(file: finalFile));
          });
        }
      }
    } catch (e) {
      AppSnackbar.showError(context, 'حدث خطأ أثناء التقاط الصورة: $e');
    }
  }

  Future<void> _pickVideos() async {
    try {
      // ImagePicker يتعامل مع الصلاحيات تلقائياً في iOS
      final List<XFile>? pickedVideos = await _imagePicker.pickMultiVideo();

      if (pickedVideos != null && pickedVideos.isNotEmpty) {
        for (var pickedVideo in pickedVideos) {
          File tempFile = File(pickedVideo.path);

          final size = await tempFile.length();
          if (size > 20 * 1024 * 1024) {
            AppSnackbar.showError(context, 'الفيديو أكبر من 20MB');
            continue;
          }

          if (Platform.isIOS) {
            tempFile = await _saveFileToPermanentDirectory(
              tempFile,
              prefix: 'video',
            );
          }

          final thumbnailFile = await _generateVideoThumbnail(tempFile);

          setState(() {
            _videos.add(MediaFile(file: tempFile, thumbnail: thumbnailFile));
          });
        }
      }
    } catch (e) {
      print(e);
      AppSnackbar.showError(context, 'خطأ في اختيار الفيديو: $e');
    }
  }

  // ==================== دوال عرض الوسائط ====================
  void _showImageSourceOptions() {
    showModalBottomSheet(
      backgroundColor: AppColors.background,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: AppColors.primary,
                  ),
                  title: const Text('اختر من المعرض'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImages();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                  ),
                  title: const Text('التقاط صورة'),
                  onTap: () {
                    Navigator.pop(context);
                    _takePhoto();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.cancel, color: Colors.red),
                  title: const Text('إلغاء'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewImage(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Center(
                child: Image.file(_images[index].file, fit: BoxFit.contain),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _viewVideo(int index) {
    if (index >= 0 && index < _videos.length) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Colors.black87,
            insetPadding: const EdgeInsets.all(10),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Stack(
                children: [
                  Center(
                    child: VideoPlayerWidget(videoFile: _videos[index].file),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  void _removeImage(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text('حذف الصورة'),
          content: const Text('هل أنت متأكد من حذف هذه الصورة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _images.removeAt(index));
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  void _removeVideo(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text('حذف الفيديو'),
          content: const Text('هل أنت متأكد من حذف هذا الفيديو؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _videos.removeAt(index));
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  // ==================== دوال الإرسال ====================
  Future<bool> _checkAuthBeforeSubmit() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      await _saveFormData();

      _pendingSubmission = {
        'title': _titleC.text,
        'desc': _descC.text,
        'price': _priceC.text,
        'category': _selectedCategory,
        'city': _selectedCity,
        'negotiable': _isNegotiable,
        'phoneWhatsapp': _phoneWhatsappC.text,
        'phoneCall': _phoneCallC.text,
        'address': _addressC.text,
        'mapAddress': _mapAddressC.text,
        'sex': _selectedGender,
        'type': _typeC.text,
        'age': _ageC.text,
        'images': _images,
        'videos': _videos,
      };

      Navigator.pushNamed(
        context,
        '/login',
      ).then((_) => _checkAuthAfterResume());
      return false;
    }

    setState(() {
      _isAuthenticated = true;
      _userPhone = prefs.getString('phone')!;
    });

    return true;
  }

  Future<void> _submitWithSavedData() async {
    if (_pendingSubmission == null) return;

    setState(() => _isSubmitting = true);

    try {
      await _adsService.addAd(
        _pendingSubmission!['title'],
        _pendingSubmission!['desc'],
        double.parse(_pendingSubmission!['price']),
        (_pendingSubmission!['category'] as CategoryItem).id,
        (_pendingSubmission!['city'] as City).id,
        _pendingSubmission!['negotiable'],
        _pendingSubmission!['phoneWhatsapp'],
        _pendingSubmission!['phoneCall'],
        _pendingSubmission!['address'],
        _pendingSubmission!['mapAddress'],
        _pendingSubmission!['sex'],
        _pendingSubmission!['type'],
        _pendingSubmission!['age'],
        (_pendingSubmission!['images'] as List<MediaFile>)
            .map((m) => m.file)
            .toList(),
        (_pendingSubmission!['videos'] as List<MediaFile>)
            .map((m) => m.file)
            .toList(),
      );

      await _clearSavedFormData();
      AppSnackbar.showSuccess(context, 'تم إضافة الإعلان');
      Navigator.pop(context);
    } catch (e) {
      AppSnackbar.showError(context, 'حدث خطأ ما');
    } finally {
      setState(() {
        _isSubmitting = false;
        _pendingSubmission = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      AppSnackbar.showError(context, 'اختر الفئة النهائية أولاً');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final isAuthenticated = await _checkAuthBeforeSubmit();
    if (!isAuthenticated) return;

    setState(() => _isSubmitting = true);

    try {
      await _adsService.addAd(
        _titleC.text.trim(),
        _descC.text.trim(),
        double.parse(_priceC.text.trim()),
        _selectedCategory!.id,
        _selectedCity!.id,
        _isNegotiable,
        _phoneWhatsappC.text.trim(),
        _phoneCallC.text.trim(),
        _addressC.text.trim(),
        _mapAddressC.text.trim(),
        _selectedGender!.trim(),
        _typeC.text.trim(),
        _ageC.text.trim(),
        _images.map((m) => m.file).toList(),
        _videos.map((m) => m.file).toList(),
      );

      await _clearSavedFormData();
      AppSnackbar.showSuccess(context, 'تم إضافة الإعلان');
      Navigator.pop(context);
    } catch (e) {
      AppSnackbar.showError(context, 'حدث خطأ ما');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  // ==================== دوال بناء الواجهة ====================
  Widget _buildMediaSection({
    required String title,
    required List<MediaFile> items,
    required VoidCallback onAdd,
    required Function(int) onRemove,
    required Function(int) onView,
    required bool isVideo,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              isVideo
                  ? '(اختر من الألبوم - MP4, MOV - الحد الأقصى: 20MB)'
                  : '- الصيغة المسموح بها: JPG أو PNG فقط\n- الحد الأقصى لحجم الصورة: 5MB\n- يمكنك قص وتعديل الصور بعد الاختيار',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 0.5),
                ),
                child: Icon(
                  isVideo ? Icons.video_call : Icons.add_a_photo_outlined,
                  size: 35,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      GestureDetector(
                        onTap: () => onView(index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: items[index].thumbnail != null
                                ? Image.file(
                                    items[index].thumbnail!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  )
                                : isVideo
                                ? Container(
                                    color: Colors.black54,
                                    child: const Icon(
                                      Icons.play_circle,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  )
                                : Image.file(
                                    items[index].file,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => onRemove(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (!isVideo)
                        const Positioned(
                          bottom: 0,
                          left: 8,
                          child: Icon(
                            Icons.crop,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppScaffoldBar(title: 'إنشر إعلانك'),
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
                        // العنوان والوصف
                        _buildInputSection(
                          title: 'العنوان',
                          controller: _titleC,
                          hint: 'العنوان',
                        ),
                        const SizedBox(height: 12),

                        _buildInputSection(
                          title: 'الوصف',
                          controller: _descC,
                          hint: 'الوصف',
                          maxLines: 5,
                          minLines: 3,
                        ),
                        const SizedBox(height: 12),

                        // السعر
                        _buildPriceSection(),
                        const SizedBox(height: 12),

                        // الأقسام والمدينة
                        _buildCategoriesSection(),
                        const SizedBox(height: 12),

                        // الصور
                        _buildMediaSection(
                          title: 'تحميل الصور',
                          items: _images,
                          onAdd: _showImageSourceOptions,
                          onRemove: _removeImage,
                          onView: _viewImage,
                          isVideo: false,
                        ),
                        const SizedBox(height: 12),

                        // الفيديو
                        _buildMediaSection(
                          title: 'تحميل الفيديوهات',
                          items: _videos,
                          onAdd: _pickVideos,
                          onRemove: _removeVideo,
                          onView: _viewVideo,
                          isVideo: true,
                        ),
                        const SizedBox(height: 12),

                        // تفاصيل الموقع
                        _buildLocationSection(),
                        const SizedBox(height: 12),

                        // أرقام الهاتف
                        _buildPhoneSection(),
                        const SizedBox(height: 12),

                        // معلومات إضافية
                        _buildAdditionalInfoSection(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),

              // الأزرار
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection({
    required String title,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int minLines = 1,
    TextInputType? keyboardType,
    String? suffixText,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              suffixText: suffixText,
              fillColor: AppColors.labelSecondary,
              hintStyle: TextStyle(color: AppColors.textSecondary),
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
            keyboardType: keyboardType,
            maxLines: maxLines,
            minLines: minLines,
            validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'السعر',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _priceC,
            decoration: InputDecoration(
              hintText: 'السعر',
              filled: true,
              suffixText: 'ر.س',
              fillColor: AppColors.labelSecondary,
              hintStyle: TextStyle(color: AppColors.textSecondary),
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
            validator: (v) => v == null || double.tryParse(v) == null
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
                  side: BorderSide(color: AppColors.textSecondary, width: 2),
                  value: _isNegotiable,
                  onChanged: (value) => setState(() => _isNegotiable = value!),
                ),
              ),
              Text(
                'قابل للنقاش',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildDropdown<GeneralCategory>(
            title: 'القسم الرئيسي',
            value: _selectedGeneral,
            items: _generalCategories,
            isLoading: _isLoadingCategories,
            onChanged: (g) {
              setState(() {
                _selectedGeneral = g;
                _selectedMain = null;
                _selectedCategory = null;
              });
            },
          ),
          if (_selectedGeneral != null) ...[
            const SizedBox(height: 12),
            _buildDropdown<MainCategory>(
              title: 'القسم الفرعي',
              value: _selectedMain,
              items: _selectedGeneral!.mainCategories,
              isLoading: false,
              onChanged: (m) {
                setState(() {
                  _selectedMain = m;
                  _selectedCategory = null;
                });
              },
            ),
          ],
          if (_selectedMain != null) ...[
            const SizedBox(height: 12),
            _buildDropdown<CategoryItem>(
              title: 'القسم بعد الفرعي',
              value: _selectedCategory,
              items: _selectedMain!.categories,
              isLoading: false,
              onChanged: (c) => setState(() => _selectedCategory = c),
            ),
          ],
          const SizedBox(height: 8),
          _buildDropdown<City>(
            title: 'المدينة',
            value: _selectedCity,
            items: _cities,
            isLoading: _isLoadingCities,
            onChanged: (c) => setState(() => _selectedCity = c),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String title,
    required T? value,
    required List<T> items,
    required bool isLoading,
    required Function(T?) onChanged,
    String? Function(T?)? validator,
  }) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        isLoading
            ? const Center(child: CircularProgressIndicator())
            : DropdownButtonFormField<T>(
                value: value,
                items: items.map((item) {
                  String itemName = '';
                  if (item is GeneralCategory)
                    itemName = (item as GeneralCategory).name;
                  else if (item is MainCategory)
                    itemName = (item as MainCategory).name;
                  else if (item is CategoryItem)
                    itemName = (item as CategoryItem).name;
                  else if (item is City)
                    itemName = (item as City).name;

                  return DropdownMenuItem(
                    value: item,
                    child: Center(child: Text(itemName)),
                  );
                }).toList(),
                onChanged: onChanged,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.labelSecondary,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                dropdownColor: AppColors.white,
                validator: (v) => v == null ? 'اختر $title' : null,
              ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'تفاصيل الموقع',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _addressC,
            decoration: InputDecoration(
              hintText: 'تفاصيل الموقع',
              filled: true,
              fillColor: AppColors.labelSecondary,
              hintStyle: TextStyle(color: AppColors.textSecondary),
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
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'رابط العنوان',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _mapAddressC,
            decoration: InputDecoration(
              hintText: 'رابط جوجل',
              filled: true,
              fillColor: AppColors.labelSecondary,
              hintStyle: TextStyle(color: AppColors.textSecondary),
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
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneSection() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.back,
          border: Border.all(width: 0.5, color: AppColors.textSecondary),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'رقم الهاتف المحمول',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneCallC,
              decoration: InputDecoration(
                hintText: 'رقم الهاتف المحمول',
                filled: true,
                fillColor: AppColors.labelSecondary,
                hintStyle: TextStyle(color: AppColors.textSecondary),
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
              validator: (v) => v == null || v.isEmpty ? 'الهاتف مطلوب' : null,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'رقم الواتساب',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneWhatsappC,
              decoration: InputDecoration(
                hintText: 'رقم الواتساب',
                filled: true,
                fillColor: AppColors.labelSecondary,
                hintStyle: TextStyle(color: AppColors.textSecondary),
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
                  v == null || v.isEmpty ? 'الواتساب مطلوب' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.back,
        border: Border.all(width: 0.5, color: AppColors.textSecondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          internalAddSemanticForOnTap: false,
          title: const Text(
            "معلومات إضافية",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedGender,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.labelSecondary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    dropdownColor: AppColors.white,
                    items: ['', 'ذكر', 'أنثى'].map((gender) {
                      return DropdownMenuItem(
                        value: gender,
                        child: Center(child: Text(gender.length > 2 ? gender : 'الجنس')),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedGender = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'اختر الجنس' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _typeC,
                    decoration: InputDecoration(
                      labelText: "اللون",
                      filled: true,
                      fillColor: AppColors.labelSecondary,
                      hintStyle: TextStyle(color: AppColors.textSecondary),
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
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ageC,
                    decoration: InputDecoration(
                      labelText: "العمر",
                      filled: true,
                      fillColor: AppColors.labelSecondary,
                      hintStyle: TextStyle(color: AppColors.textSecondary),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withOpacity(0.3),
            offset: const Offset(0, -2),
            blurRadius: 3,
          ),
        ],
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 12, top: 30, right: 8, left: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width / 2.2,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('نشر الإعلان'),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width / 2.2,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.textPrimary,
                side: BorderSide(color: AppColors.textSecondary, width: 0.5),
              ),
              child: const Text('إلغاء'),
            ),
          ),
        ],
      ),
    );
  }
}
