/// Theme tokens for Guardian Vault.
///
/// Seed color: Deep Indigo #3F51B5 (PRD §1).
/// Uses Material 3 `ColorScheme.fromSeed` for full M3 token generation.
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  /// PRD-mandated seed color.
  static const Color seed = Color(0xFF3F51B5);

  /// Semantic surface overrides (optional, kept for later phases).
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFB00020);
  static const Color info = Color(0xFF0288D1);
}
