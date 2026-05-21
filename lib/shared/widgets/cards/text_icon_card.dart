import 'package:flutter/material.dart';

class IconTextCard extends StatelessWidget {
  final String text;
  final Icon icon;
  final Color backgroundColor;

  const IconTextCard({super.key, required this.text, required this.icon, required this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(12))
              ),
              child: icon,
            ),
            SizedBox(height: 8,),
            Text(text)
          ],
        ),
      ),
    );
  }
}
