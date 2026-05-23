import 'package:flutter/material.dart';

extension StringX on String {
  bool get isBlank => trim().isEmpty;

  Color toColor() {
    final hex = replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

extension DoubleX on double {
  String get formatted => toStringAsFixed(2);
}
