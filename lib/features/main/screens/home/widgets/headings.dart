import 'package:flutter/material.dart';

class Headings extends StatelessWidget {
  const Headings({
    super.key, required this.SectionHeading,
  });

  final String SectionHeading;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft, // Align the text to the left
      child: Padding(
        padding: const EdgeInsets.only(left: 34.0),
        child: Text(
          SectionHeading,
          style: Theme
              .of(context)
              .textTheme
              .headlineMedium,
        ),
      ),
    );
  }
}