// lib/features/onboarding/presentation/onboarding_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pc = PageController();
  int _index = 0;

  final List<_OnboardItem> items = [
    _OnboardItem(
      title: 'اكتشف حيوانات أليفة من بائعين موثوقين بالقرب منك.',
      subtitle:
          'تصفح مجموعة متنوعة من الحيوانات الأليفة بسهولة واعثر على الحيوان المثالي لك في منطقتك.',
      asset: 'assets/Cat and dog-amico 1.png',
    ),
    _OnboardItem(
      title: 'تواصل بسهولة مع البائع وأتمم عملية الشراء بأمان.',
      subtitle:
          'ادخل في محادثة مباشرة مع البائع، واتفق على التفاصيل بأمان وشفافية.',
      asset: 'assets/Online Review-cuate 1.png',
    ),
    _OnboardItem(
      title: 'اعرض حيوانك الأليف للبيع ووصل للمشتري المناسب بسرعة.',
      subtitle: 'أنشئ إعلانك بخطوات بسيطة وشاهد كيف يصل لمشترين مهتمين فورًا.',
      asset: 'assets/Adopt a pet-rafiki 1.png',
    ),
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  void _onSkip() => _completeOnboarding();

  void _onNext() {
    if (_index < items.length - 1) {
      _pc.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Widget _buildPage(_OnboardItem item) {
    return Padding(
      padding: const EdgeInsets.only(right: 12, left: 12, top: 50),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(item.asset, width: 300, height: 300, fit: BoxFit.contain),
          const SizedBox(height: 24),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.almarai(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.subtitle,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(items.length, (i) {
        final bool active = i == _index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 18 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? Theme.of(context).primaryColor : Colors.grey[400],
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // skip button aligned to top-left (because rtl)
            SizedBox(
              height: MediaQuery.of(context).size.height / 1.5,
              child: PageView.builder(
                controller: _pc,
                itemCount: items.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _buildPage(items[i]),
              ),
            ),
            Expanded(child: Center(child: _buildDots())),
            Column(
              children: [
                // Dots

                // Next button
                ElevatedButton(
                  onPressed: _onNext,
                  child: Text(
                    _index == items.length - 1
                        ? 'ابحث عن أليفك الجديد'
                        : 'التالي',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _index == items.length - 1
                      ? ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.background,
                            foregroundColor: AppColors.textSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: AppColors.textSecondary,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Text('تسجيل الدخول'),
                        )
                      : Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: _onSkip,
                            child: const Text('تخطي'),
                          ),
                        ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardItem {
  final String title;
  final String subtitle;
  final String asset;
  const _OnboardItem({
    required this.title,
    required this.subtitle,
    required this.asset,
  });
}
