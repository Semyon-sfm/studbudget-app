extension StringX on String {
  bool get isBlank => trim().isEmpty;
}

extension DoubleX on double {
  String get formatted => toStringAsFixed(2);
}
