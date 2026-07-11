import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../data/slide_service.dart';

class HeaderBanner extends StatefulWidget {
  const HeaderBanner({super.key});

  @override
  State<HeaderBanner> createState() => _HeaderBannerState();
}

class _HeaderBannerState extends State<HeaderBanner> {
  final SlideService _service = SlideService();
  late Future<List<dynamic>> _slidesFuture;

  @override
  void initState() {
    super.initState();
    _slidesFuture = _service.fetchSlides();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _slidesFuture,
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return SizedBox(
            height: 180,
            child: Center(child: Text("خطأ في تحميل السلايدات")),
          );
        }
        final slides = snapshot.data ?? [];
        if (slides.isEmpty) {
          return SizedBox(
            height: 180,
            child: Center(child: Text("لا توجد سلايدات")),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: CarouselSlider(
            options: CarouselOptions(
              height: 100,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 1.0,
            ),
            items: slides.map((url) {
              return GestureDetector(
                onTap: () {
                  var data = url['url'].toString().substring(
                    url['url'].toString().indexOf('?') + 1,
                  );

                  Navigator.pushNamed(
                    context,
                    '/all-ads',
                    arguments: {
                      'title': 'جميع الإعلانات',
                      'filter': {
                        '${data.substring(0, data.indexOf('='))}[0]': data
                            .substring(data.indexOf('=') + 1),
                      },
                    },
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    url['image'],
                    width: MediaQuery.of(context).size.width - 16,
                    fit: BoxFit.fill,
                    errorBuilder: (_, __, ___) => const Icon(Icons.error),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
