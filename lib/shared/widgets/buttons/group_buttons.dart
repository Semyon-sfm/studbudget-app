import 'package:flutter/material.dart';
import 'package:studbudget/core/theme/app_colors.dart';

class GroupButtons extends StatelessWidget {
  const GroupButtons({
    super.key,
    required this.groupButtonItems,
    required this.groupName,
  });

  final List<GroupButtonItem> groupButtonItems;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          groupName.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFADB5BD),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFDDE2EC)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (int i = 0; i < groupButtonItems.length; i++) ...[
                groupButtonItems[i],
                if (i < groupButtonItems.length - 1)
                  const Divider(height: 1, indent: 64, endIndent: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class GroupButtonItem extends StatelessWidget {
  const GroupButtonItem({
    super.key,
    required this.icon,
    required this.text,
    required this.redirectTo,
  });

  final IconData icon;
  final String text;
  final VoidCallback redirectTo;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: redirectTo,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Color(0xFFADB5BD),
            ),
          ],
        ),
      ),
    );
  }
}
