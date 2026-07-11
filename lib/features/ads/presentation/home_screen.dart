// lib/features/ads/presentation/home_screen.dart
import 'package:flutter/material.dart';
import 'package:myzoo_app/core/constants.dart';
import 'package:myzoo_app/features/ads/presentation/all_categories_page.dart';
import '../../../core/widgets/bottom_nav_bar.dart';
import 'ads_list_page.dart';
import 'categories_page.dart';

import 'profile_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<Widget> pages = const [
    AdsListPage(),
    AllCategoriesPage(title: 'الأقسام'),
    CategoriesPage(id: 2, title: 'الخدمات'),
    ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      if (index == 2) return;
      if (index < 2) {
        _index = index;
      } else {
        _index = index - 1;
      }
    });
  }

  void _onAddPressed() {
    // open Add Ad page (checks auth in routes)
    Navigator.pushNamed(context, '/add-ad');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_index],
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(top: 30),
        child: FloatingActionButton(
          onPressed: _onAddPressed,
          shape: CircleBorder(),
          backgroundColor: Theme.of(context).primaryColor,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.all(Radius.circular(100)),

              boxShadow: [
                BoxShadow(
                  color: AppColors.primary,
                  spreadRadius: 7,
                  blurRadius: 7,
                  offset: Offset(3, 10),
                ),
              ],
            ),
            child: Icon(Icons.add, color: Colors.white, size: 32),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex:
            _index + (_index >= 1 ? 1 : 0), // internal mapping to bar indexes
        onTap: _onNavTap,
        onAdd: () {},
      ),
    );
  }
}
