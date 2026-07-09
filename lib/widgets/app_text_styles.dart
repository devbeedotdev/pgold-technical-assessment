import 'package:flutter/material.dart';

class AppTextStyles {
  static TextStyle screenTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!;
  }

  static TextStyle sectionTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!;
  }

  static TextStyle body(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge!;
  }

  static TextStyle bodySecondary(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!;
  }

  static TextStyle label(BuildContext context) {
    return Theme.of(context).textTheme.labelMedium!;
  }

  static TextStyle amount(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium!;
  }

  static TextStyle caption(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall!;
  }

  static TextStyle error(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: Theme.of(context).colorScheme.error,
        );
  }
}
