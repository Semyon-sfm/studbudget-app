import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/theme_provider.dart';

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
                print("МЕНЯЕМ");
                ref.read(themeProvider.notifier).state =
                    isDark ? ThemeMode.light : ThemeMode.dark;
              },
              icon: Icon(
                isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: Colors.white,
              ),
            )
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
          child: Center(child: Text("A"),),
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 255, 199, 44),
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
        SizedBox(width: 14,),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Орехов Семен",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.0,
                fontWeight: FontWeight(700)
              ),
            ),
            Text(
              "ИТОО • 2 курс",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.0,
              ),
            )
          ],
        )
      ],
    );
  }
}


class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
