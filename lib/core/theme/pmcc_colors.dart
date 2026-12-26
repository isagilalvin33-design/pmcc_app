import 'package:flutter/material.dart';

/// PMCC Official Mobile Application Brand Colors & Design Tokens
class PMCCColors {
  PMCCColors._();

  // Core Brand Palette
  static const Color brandPurple = Color(0xFF7C3AED);    // Vibrant violet/purple brand accent (#7C3AED)
  static const Color deepAubergine = Color(0xFF1E1B4B); // Deep slate indigo for headers & dark surfaces
  static const Color cleanWhite = Color(0xFFFFFFFF);    // Card & foreground element background (#FFFFFF)
  static const Color lightBackground = Color(0xFFF5F3F7); // Main light mode background (#F5F3F7)
  static const Color softLavender = Color(0xFFEDE9FE);   // Secondary card highlight
  static const Color paleLavender = Color(0xFFF1F5F9);   // Subtle card tint
  static const Color royalMagenta = Color(0xFF8B5CF6);  // Interactive accent
  static const Color warmGold = Color(0xFFF59E0B);      // Special badges & star highlights
  static const Color red = Color(0xFFEF4444);           // Live status badge & urgent alerts

  // Typography & Text Colors (Light & Dark)
  static const Color textPrimary = Color(0xFF151221);    // High contrast primary headings (#151221)
  static const Color textBody = Color(0xFF38324A);       // Main body text & readable content
  static const Color textSecondary = Color(0xFF6E677D);  // Subtitles, metadata & muted text (#6E677D)
  static const Color textOnDark = Color(0xFFFFFFFF);     // Text on dark backgrounds
  static const Color textSubtleDark = Color(0xFFCBD5E1); // Soft text on dark backgrounds

  // Border Tokens
  static const Color borderLight = Color(0xFFE4E1EC);    // Subtle light mode borders
  static const Color borderLightEmphasis = Color(0xFF7C3AED);
  static const Color borderDark = Color(0xFF312E81);
  static const Color borderDarkEmphasis = Color(0xFF8B5CF6);

  // Backward Compatibility & Semantic Aliases
  static const Color primaryPurple = brandPurple;        
  static const Color deepPurple = deepAubergine;
  static const Color lightPurple = softLavender;
  static const Color royalBlue = royalMagenta;
  static const Color deepBlue = deepAubergine;
  static const Color gold = warmGold;
  static const Color white = cleanWhite;
  static const Color pureWhite = cleanWhite;
  static const Color goldenYellow = warmGold;
  static const Color orange = Color(0xFFF97316);
  static const Color flameOrange = Color(0xFFF97316);
  static const Color flameRed = red;
  static const Color brightCyan = royalMagenta;
  static const Color lightBlueSurface = paleLavender;
  static const Color softBlueGrey = textSecondary;
  static const Color purpleHighlight = royalMagenta;
  static const Color blueHighlight = royalMagenta;

  // Dark Mode Theme Surfaces
  static const Color darkBackground = Color(0xFF0F172A); 
  static const Color darkSurface = Color(0xFF1E1B4B);       
  static const Color darkCard = Color(0xFF312E81);          

  // Mapping text for Light & Dark mode themes
  static const Color textLightPrimary = textPrimary;     
  static const Color textLightSecondary = textSecondary; 
  static const Color textLightMuted = textSecondary;     

  static const Color textDarkPrimary = textOnDark;       
  static const Color textDarkSecondary = textSubtleDark; 
  static const Color textDarkMuted = Color(0xFF94A3B8);  
}
