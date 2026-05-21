import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/layout/app_header.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            bottom: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Создай аккаунт',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Для студентов и партнеров УрФУ - бесплатно',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  RegisterForm(),
                  BackToRegister(),
                ],
              )
          )
        ],
      ),
    );
  }
}

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
        horizontal: 8,
      ),
      child: Column(
        children: [
          AppTextField(
            label: 'Имя',
            validator: (value) {
              if (value == null || value.isEmpty) return 'Введите Имя';
              return null;
            },
          ),

          AppTextField(
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Введите Email';
              return null;
            },
          ),

          AppTextField(
            label: 'Институт',
            validator: (value) {
              if (value == null || value.isEmpty) return 'Введите наименование института';
              return null;
            },
          ),

          AppTextField(
            label: 'Пароль',
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Введите пароль';
              return null;
            },
          ),

          Row(
            children: [
              Checkbox(value: true, onChanged: (value) {}),
              Text("Согласен с условиями и политикой данных"),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 20
                  ),
                  child: const Text("Создать аккаунт"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BackToRegister extends StatelessWidget {
  const BackToRegister({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Уже есть аккаунт? "),
        InkWell(
          onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Text('Войти', style: TextStyle(color: AppColors.blue)),
        )
      ],
    );
  }
}
