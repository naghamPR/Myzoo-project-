import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoBackground extends StatelessWidget {
  final EdgeInsets padding;
  final Widget? child;

  const LogoBackground({
    super.key,
    this.padding = const EdgeInsets.all(0),
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        SizedBox(
          width: size.width,
          height: size.height,
          child: SvgPicture.asset('assets/splash1.svg', fit: BoxFit.cover),
        ),
        if (child != null) child!,
      ],
    );
  }
}
