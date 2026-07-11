// lib/routes/routes.dart
import 'package:flutter/material.dart';
import 'package:myzoo_app/features/ads/presentation/all_ads_page.dart';
import 'package:myzoo_app/features/ads/presentation/change_password_page.dart';
import 'package:myzoo_app/features/ads/presentation/edit_profile_page.dart';
import 'package:myzoo_app/features/ads/presentation/my_ads_page.dart';
import 'package:myzoo_app/features/ads/presentation/wishlist.dart';
import 'package:myzoo_app/features/auth/presentation/code_screen.dart';
import 'package:myzoo_app/features/auth/presentation/email_screen.dart';
import 'package:myzoo_app/features/onboarding/presentation/onboarding_page.dart';
import 'package:myzoo_app/features/splash/presentation/splash_page.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/ads/presentation/home_screen.dart';
import '../features/ads/presentation/add_ad_page.dart';

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const allAds = '/all-ads';
  static const myAds = '/my-ads';
  static const wishlists = '/wishlists';
  static const addAd = '/add-ad';
  static const editAd = '/edit-ad';
  static const categories = '/categories';
  static const code = '/code';
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const edit = '/edit';
  static const changePassword = '/change-password';
  static const forgetPassword = '/forget-password';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case wishlists:
        return MaterialPageRoute(builder: (_) => const WishlistPage());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case myAds:
        return MaterialPageRoute(builder: (_) => const MyAdsPage());
      case edit:
        return MaterialPageRoute(builder: (_) => const EditProfilePage());
      case changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordPage());
      case forgetPassword:
        return MaterialPageRoute(builder: (_) => const EmailScreen());
      case allAds:
        return MaterialPageRoute(
          builder: (_) => AllAdsPage(args: settings.arguments),
        );
      case code:
        return MaterialPageRoute(builder: (_) => CodeScreen());

      // case categories:
      //   return MaterialPageRoute(builder: (_) => const CategoriesPage(id: 0));
      case addAd:
        return MaterialPageRoute(
          builder: (_) {
            return const AddAdPage();
          },
        );

      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
