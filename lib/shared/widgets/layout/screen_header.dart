import 'package:flutter/material.dart';

class ScreenHeader extends StatelessWidget {
  final Widget? titleRight;
  final Widget? bottom;
  final String title;

  const ScreenHeader({
    super.key,
    this.titleRight,
    this.bottom, required this.title,
  });


  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white, // TODO: Заменить на ThemeData
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(title),
              if (titleRight != null) ... [
                titleRight!,
                const SizedBox(width: 6),
              ],
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: 12),
            bottom!,
          ]
        ],
      )
    );
  }
}
