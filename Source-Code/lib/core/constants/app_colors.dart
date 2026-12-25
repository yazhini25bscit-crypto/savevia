import 'package:material_ui/material_ui.dart';

/// Core Blue, White, and Green civic palette for Savevia.
abstract final class AppColors {
  // Primary Civic Blues
  static const Color deepBlue = Color(0xFF0A3D91);
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color brightBlue = Color(0xFF1E88E5);
  static const Color skyBlueTint = Color(0xFFEAF3FF);

  // Civic & Verified Greens
  static const Color deepGreen = Color(0xFF047857);
  static const Color primaryGreen = Color(0xFF0F9D58);
  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color mintTint = Color(0xFFE8F8F0);

  // Whites & Neutrals (Light)
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color snowBackground = Color(0xFFF5F8FC);
  static const Color cardBorder = Color(0xFFDCE7F3);
  static const Color textPrimary = Color(0xFF0F2138);
  static const Color textSecondary = Color(0xFF4F647E);

  // Dark Surfaces
  static const Color darkBackground = Color(0xFF081424);
  static const Color darkSurface = Color(0xFF0F2036);
  static const Color darkCardBorder = Color(0xFF1F3859);
  static const Color darkTextPrimary = Color(0xFFF1F6FC);
  static const Color darkTextSecondary = Color(0xFF9BB0C9);

  // Signature Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A3D91),
      Color(0xFF1565C0),
      Color(0xFF0D8A72),
      Color(0xFF0F9D58),
    ],
  );

  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
  );

  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF047857), Color(0xFF10B981)],
  );

  static const LinearGradient tealBlendGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F5EB8), Color(0xFF0E9476)],
  );
}
