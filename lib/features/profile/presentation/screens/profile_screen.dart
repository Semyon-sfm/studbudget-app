import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/theme/theme_provider.dart';
import 'package:studbudget/shared/widgets/buttons/group_buttons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:studbudget/features/category/presentation/screens/category_screen.dart';

import '../../../../shared/widgets/layout/app_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    return Column(
      children: [
        AppHeader(
          bottom: const ProfileHeader(),
          actions: [
            IconButton(
              onPressed: () {
                ref.read(themeProvider.notifier).state =
                    isDark ? ThemeMode.light : ThemeMode.dark;
              },
              icon: Icon(
                isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const Expanded(child: ProfileBody()),
      ],
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 199, 44),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Center(
            child: Text(
              'A',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Орехов Семен',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'ИТОО • 2 курс',
              style: TextStyle(color: Colors.white70, fontSize: 14.0),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '↓ УрФУ',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _StatsRow(),
          const SizedBox(height: 24),
          GroupButtons(
            groupName: 'Бюджет',
            groupButtonItems: [
              GroupButtonItem(
                icon: Icons.grid_view_rounded,
                text: 'Категории и лимиты',
                redirectTo: () => Navigator.push(
                  context, // TODO: Уточнить как это работает?
                  MaterialPageRoute(builder: (_) => const CategoryScreen()),),
              ),
              GroupButtonItem(
                icon: Icons.notifications_outlined,
                text: 'Напоминания',
                redirectTo: () => launchUrl(Uri.parse('https://urfu.ru/reminders')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GroupButtons(
            groupName: 'УрФУ',
            groupButtonItems: [
              GroupButtonItem(
                icon: Icons.school_outlined,
                text: 'Стипендия и выплаты',
                redirectTo: () => launchUrl(Uri.parse('https://urfu.ru/ru/search/?q=стипендия&searchmode=text&i=on')),
              ),
              GroupButtonItem(
                icon: Icons.link_outlined,
                text: 'Связать с ЛК УрФУ',
                redirectTo: () => launchUrl(Uri.parse('https://istudent.urfu.ru/')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GroupButtons(
            groupName: 'Прочее',
            groupButtonItems: [
              GroupButtonItem(
                icon: Icons.share_outlined,
                text: 'Поделиться приложением',
                redirectTo: () => launchUrl(Uri.parse('https://urfu.ru/share')),
              ),
              GroupButtonItem(
                icon: Icons.info_outline,
                text: 'О приложении',
                redirectTo: () => launchUrl(Uri.parse('https://urfu.ru/about')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatItem(value: '3', label: 'Месяца'),
        const SizedBox(width: 8),
        _StatItem(value: '127', label: 'Операций'),
        const SizedBox(width: 8),
        _StatItem(value: '12%', label: 'Сэкономлено'),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDDE2EC)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF7A8299),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
