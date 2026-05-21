import 'package:flutter/material.dart';
import 'package:studbudget/shared/widgets/layout/screen_header.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScreenHeader(title: "Категория"),
        Expanded(child: Column(
          children: [
            Placeholder()
          ],
        ))
      ],
    );
  }
}
