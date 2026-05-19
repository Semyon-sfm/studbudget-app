import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  final List<Widget>? actions;
  final Widget? bottom;

  const AppHeader({
    super.key,
    this.actions,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    return Stack(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.blue,
          padding: EdgeInsets.fromLTRB(16, statusBarHeight + 16, 8, 24),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Center(
                        child: Text(
                          'Y',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'УрФУ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'СтудБюджет',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                    if (actions != null) ...[
                      const Spacer(),
                      ...actions!,
                    ],
                  ],
                ),
                if (bottom != null) ...[ // TODO: уточнить
                  const SizedBox(height: 16),
                  bottom!,
                ],
              ],
            ),
          ),
        ),
        Positioned(
          right: -40,
          top: -40,
          child: IgnorePointer(
            child: Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 199, 44, 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
