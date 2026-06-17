import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/theme/theme_provider.dart';
import 'package:studbudget/shared/widgets/buttons/group_buttons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:studbudget/features/category/presentation/screens/category_screen.dart';
import 'package:studbudget/shared/widgets/layout/app_header.dart';
import '../providers/profile_stats_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    return Column(
      children: [
        AppHeader(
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
        const Expanded(child: _ProfileBody()),
      ],
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const _StatsRow(),
          const SizedBox(height: 24),
          GroupButtons(
            groupName: 'Бюджет',
            groupButtonItems: [
              GroupButtonItem(
                icon: Icons.grid_view_rounded,
                text: 'Категории и лимиты',
                redirectTo: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryScreen()),
                ),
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
                redirectTo: () => launchUrl(Uri.parse(
                    'https://urfu.ru/ru/search/?q=стипендия&searchmode=text&i=on')),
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

class _StatsRow extends ConsumerWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(profileStatsProvider);

    return statsAsync.when(
      loading: () => Row(
        children: const [
          _StatItem(value: '—', label: 'Месяца'),
          SizedBox(width: 8),
          _StatItem(value: '—', label: 'Операций'),
          SizedBox(width: 8),
          _StatItem(value: '—', label: 'Сэкономлено'),
        ],
      ),
      error: (_, __) => Row(
        children: const [
          _StatItem(value: '!', label: 'Месяца'),
          SizedBox(width: 8),
          _StatItem(value: '!', label: 'Операций'),
          SizedBox(width: 8),
          _StatItem(value: '!', label: 'Сэкономлено'),
        ],
      ),
      data: (stats) => Row(
        children: [
          _StatItem(value: '${stats.months}', label: 'Месяца'),
          const SizedBox(width: 8),
          _StatItem(value: '${stats.operations}', label: 'Операций'),
          const SizedBox(width: 8),
          _StatItem(
            value: '${stats.savedPct.toStringAsFixed(0)}%',
            label: 'Сэкономлено',
            valueColor: stats.savedPct >= 0 ? AppColors.blue : AppColors.red,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label, this.valueColor});

  final String value;
  final String label;
  final Color? valueColor;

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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.blue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF7A8299)),
            ),
          ],
        ),
      ),
    );
  }
}
