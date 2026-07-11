import 'package:flutter/material.dart';
import 'package:myzoo_app/core/constants.dart';

class AppScaffoldBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const AppScaffoldBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      flexibleSpace: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          alignment: Alignment.center,
          width: MediaQuery.of(context).size.width,

          decoration: BoxDecoration(
            color: AppColors.background,
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 194, 204, 215),
                blurRadius: 5,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 30, right: 8, left: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 30, height: 30),
                Text(
                  title,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.of(context).pushReplacementNamed('/home');
                    }
                  },
                  child: Icon(Icons.chevron_right_sharp, size: 30),
                ),
              ],
            ),
          ),
        ),
      ),
      // actions: actions,
      backgroundColor: Colors.white,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
