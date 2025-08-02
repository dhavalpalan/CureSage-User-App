import 'package:flutter/material.dart';

import '../../../../utils/constants/colors.dart';

class RoundedContainer extends StatelessWidget {
  const RoundedContainer(
      {super.key,
      this.width,
      this.height,
      this.radius= 16,
      this.child,
      this.showBorder = false,
      this.borderColor = CColors.borderPrimary,
      this.backgroundColor = Colors.white,
      this.padding,
      this.margin, required this.onTap,});

  final double? width;
  final double? height;
  final double radius;
  final Widget? child;
  final bool showBorder;
  final Color borderColor;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: padding,
        margin: margin,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          border: showBorder? Border.all(color: borderColor):null,
        ),
        child: child,
      ),
    );
  }
}
