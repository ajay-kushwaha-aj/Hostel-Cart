import 'package:material_ui/material_ui.dart';

import '../../features/group_orders/domain/group_order_models.dart';

/// Native brand palette for each supported quick-commerce platform.
class RetailerBrandTheme {
  const RetailerBrandTheme({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.lightBg,
    required this.darkBg,
    required this.lightText,
    required this.darkText,
    this.packageName,
  });

  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color lightBg;
  final Color darkBg;
  final Color lightText;
  final Color darkText;
  final String? packageName;

  static const Map<RetailerPlatform, RetailerBrandTheme> _palettes = {
    RetailerPlatform.zepto: RetailerBrandTheme(
      primary: Color(0xFF47008F),
      onPrimary: Colors.white,
      accent: Color(0xFFFF3269),
      lightBg: Color(0xFFF3E8FF),
      darkBg: Color(0xFF281047),
      lightText: Color(0xFF47008F),
      darkText: Color(0xFFE0C3FF),
      packageName: 'com.zeptoconsumerapp',
    ),
    RetailerPlatform.blinkit: RetailerBrandTheme(
      primary: Color(0xFFF8CB46),
      onPrimary: Color(0xFF1A1A1A),
      accent: Color(0xFF0C831F),
      lightBg: Color(0xFFFFF8DC),
      darkBg: Color(0xFF332B0E),
      lightText: Color(0xFF7A5900),
      darkText: Color(0xFFF8CB46),
      packageName: 'com.grofers.customerapp',
    ),
    RetailerPlatform.instamart: RetailerBrandTheme(
      primary: Color(0xFFFC8019),
      onPrimary: Colors.white,
      accent: Color(0xFF1A53FF),
      lightBg: Color(0xFFFFF1E6),
      darkBg: Color(0xFF331B0A),
      lightText: Color(0xFFB54E00),
      darkText: Color(0xFFFFAE6B),
      packageName: 'in.swiggy.android',
    ),
    RetailerPlatform.bigbasket: RetailerBrandTheme(
      primary: Color(0xFF689F38),
      onPrimary: Colors.white,
      accent: Color(0xFF84C225),
      lightBg: Color(0xFFF1F8E9),
      darkBg: Color(0xFF1E2E14),
      lightText: Color(0xFF33691E),
      darkText: Color(0xFFB2DF8A),
      packageName: 'com.bigbasket.mobileapp',
    ),
    RetailerPlatform.flipkartMinutes: RetailerBrandTheme(
      primary: Color(0xFF8B1538),
      onPrimary: Colors.white,
      accent: Color(0xFFFFD500),
      lightBg: Color(0xFFFDF0F2),
      darkBg: Color(0xFF3A0F1D),
      lightText: Color(0xFF8B1538),
      darkText: Color(0xFFFF9EB8),
      packageName: 'com.flipkart.android',
    ),
    RetailerPlatform.amazonNow: RetailerBrandTheme(
      primary: Color(0xFF146EB4),
      onPrimary: Colors.white,
      accent: Color(0xFFFF9900),
      lightBg: Color(0xFFEBF4FC),
      darkBg: Color(0xFF0E2A42),
      lightText: Color(0xFF0E5388),
      darkText: Color(0xFF7FC4FF),
      packageName: 'in.amazon.mShop.android.shopping',
    ),
    RetailerPlatform.other: RetailerBrandTheme(
      primary: Color(0xFF246BFD),
      onPrimary: Colors.white,
      accent: Color(0xFF19B887),
      lightBg: Color(0xFFEFF3F9),
      darkBg: Color(0xFF1C283B),
      lightText: Color(0xFF1A53CC),
      darkText: Color(0xFF8AB4FF),
    ),
  };

  static RetailerBrandTheme of(RetailerPlatform platform) =>
      _palettes[platform] ?? _palettes[RetailerPlatform.other]!;
}
