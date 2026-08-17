import 'package:flutter/material.dart';

/// Enterprise NOC Slate / SaaS Dark Design System Tokens
class AegisColors {
  // Backgrounds & Surfaces
  static const Color background = Color(0xFF0B0F17); // --bg-base: Deep Slate Base Background
  static const Color surfacePrimary = Color(0xFF0B0F17);
  static const Color surfaceCard = Color(0xFF111827); // --bg-surface: Card & Panel Surface
  static const Color surfaceElevated = Color(0xFF1E293B); // Elevated / Secondary Surface

  // Borders
  static const Color borderSubtle = Color(0x14FFFFFF); // --border-subtle: rgba(255, 255, 255, 0.08)
  static const Color borderMedium = Color(0xFF334155);

  // Brand & Accent Colors
  static const Color accentPrimary = Color(0xFF3B82F6); // --accent-primary: Electric Blue
  static const Color accentPrimaryHover = Color(0xFF2563EB); // --accent-primary-hover
  static const Color accentIndigo = Color(0xFF6366F1); // --accent-indigo

  // Legacy mappings remapped to enterprise system
  static const Color cyan = Color(0xFF3B82F6); // Remapped to Electric Blue
  static const Color cyanDark = Color(0xFF2563EB);
  static const Color cyanGlow = Color(0x1A3B82F6);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldGlow = Color(0x1A10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberGlow = Color(0x1AF59E0B);
  static const Color red = Color(0xFFEF4444);
  static const Color redGlow = Color(0x1AEF4444);
  static const Color violet = Color(0xFF6366F1);
  static const Color violetGlow = Color(0x1A6366F1);

  // Semantic Status Fills & Texts
  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusSuccessBg = Color(0x1A10B981);
  static const Color statusSuccessText = Color(0xFF34D399);
  static const Color statusSuccessBorder = Color(0x3310B981);

  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusWarningBg = Color(0x1AF59E0B);
  static const Color statusWarningText = Color(0xFFFBBF24);
  static const Color statusWarningBorder = Color(0x33F59E0B);

  static const Color statusDanger = Color(0xFFEF4444);
  static const Color statusDangerBg = Color(0x1AEF4444);
  static const Color statusDangerText = Color(0xFFF87171);
  static const Color statusDangerBorder = Color(0x33EF4444);

  // Text Color Tokens
  static const Color textPrimary = Color(0xFFF8FAFC); // --text-primary
  static const Color textSecondary = Color(0xFF94A3B8); // --text-secondary
  static const Color textMuted = Color(0xFF64748B); // --text-muted
}

class AegisTypography {
  static const String fontFamilyPrimary = 'Inter';
  static const String fontFamilyMono = 'JetBrains Mono';

  // Headings: Primary UI font, font-weight 500-600, tracking -0.02em
  static const TextStyle displayHero = TextStyle(
    fontFamily: fontFamilyPrimary,
    fontSize: 40,
    fontWeight: FontWeight.w600,
    color: AegisColors.textPrimary,
    letterSpacing: -0.8, // -0.02em
    height: 1.1,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: fontFamilyPrimary,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AegisColors.textPrimary,
    letterSpacing: -0.48, // -0.02em
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamilyPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AegisColors.textPrimary,
    letterSpacing: -0.36, // -0.02em
  );

  // Body Text & Descriptions: Primary UI font, font-weight 400, color #94A3B8
  static const TextStyle body = TextStyle(
    fontFamily: fontFamilyPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AegisColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle metadata = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AegisColors.textMuted,
    letterSpacing: 0.2,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AegisColors.accentPrimary,
    letterSpacing: 1.0,
  );

  // Monospace Telemetry & Data Elements TextStyle
  static const TextStyle telemetry = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AegisColors.textPrimary,
  );
}

