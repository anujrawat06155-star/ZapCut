import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class ZapCutColorFilter {
  final String id;
  final String name;
  final String category;
  final Color labelColor;
  final List<double> matrix;

  const ZapCutColorFilter({
    required this.id,
    required this.name,
    required this.category,
    required this.labelColor,
    required this.matrix,
  });

  /// Intensity (0.0 to 1.0) ke hisaab se Identity matrix aur Filter matrix ko blend karta hai
  List<double> blendedMatrix(double intensity) {
    const identity = <double>[
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ];
    final t = intensity.clamp(0.0, 1.0);
    return List<double>.generate(
      20,
      (i) => ui.lerpDouble(identity[i], matrix[i], t) ?? identity[i],
    );
  }
}

/// Helper to build clean, fast 4x5 color matrices
List<double> _tintMatrix({
  double r = 1.0,
  double g = 1.0,
  double b = 1.0,
  double rAdd = 0.0,
  double gAdd = 0.0,
  double bAdd = 0.0,
  double sat = 1.0,
}) {
  final invSat = 1.0 - sat;
  final lr = 0.2126 * invSat;
  final lg = 0.7152 * invSat;
  final lb = 0.0722 * invSat;

  return <double>[
    (lr + sat) * r, lg * r,         lb * r,         0, rAdd,
    lr * g,         (lg + sat) * g, lb * g,         0, gAdd,
    lr * b,         lg * b,         (lb + sat) * b, 0, bAdd,
    0,              0,              0,              1, 0,
  ];
}

final List<ZapCutColorFilter> kAllFreeColorFilters = [
  // Feature
  ZapCutColorFilter(id: 'ft_bright', name: 'BRIGHT', category: 'Feature', labelColor: const Color(0xFFFF8F00), matrix: _tintMatrix(r: 1.12, g: 1.1, b: 1.08, rAdd: 14, gAdd: 14, bAdd: 12, sat: 1.15)),
  ZapCutColorFilter(id: 'ft_pink', name: 'PINK', category: 'Feature', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.18, g: 0.96, b: 1.12, rAdd: 16, bAdd: 10, sat: 1.1)),
  ZapCutColorFilter(id: 'ft_latte', name: 'LATTE', category: 'Feature', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.14, g: 1.04, b: 0.88, rAdd: 10, gAdd: 6, sat: 0.9)),
  ZapCutColorFilter(id: 'ft_vintage', name: 'VINTAGE', category: 'Feature', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 1.15, g: 1.05, b: 0.82, rAdd: 12, gAdd: 8, sat: 0.8)),
  ZapCutColorFilter(id: 'ft_moody01', name: 'MOODY 01', category: 'Feature', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.86, g: 0.95, b: 1.05, sat: 0.72)),
  ZapCutColorFilter(id: 'ft_duo01', name: 'DUO 01', category: 'Feature', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.72, g: 1.25, b: 1.18, gAdd: 12, bAdd: 12, sat: 1.35)),

  // Lunar
  ZapCutColorFilter(id: 'ln_memo', name: 'MEMO', category: 'Lunar', labelColor: const Color(0xFF546E7A), matrix: _tintMatrix(sat: 0.0, rAdd: 8, gAdd: 8, bAdd: 8)),
  ZapCutColorFilter(id: 'ln_dark', name: 'DARK', category: 'Lunar', labelColor: const Color(0xFF37474F), matrix: _tintMatrix(r: 0.88, g: 0.88, b: 0.92, sat: 0.0)),
  ZapCutColorFilter(id: 'ln_antique', name: 'ANTIQUE', category: 'Lunar', labelColor: const Color(0xFF6D4C41), matrix: _tintMatrix(r: 1.05, g: 1.0, b: 0.9, sat: 0.12)),
  ZapCutColorFilter(id: 'ln_cocoa', name: 'COCOA', category: 'Lunar', labelColor: const Color(0xFF5D4037), matrix: _tintMatrix(r: 1.1, g: 0.98, b: 0.88, rAdd: 6, sat: 0.25)),

  // Jade
  ZapCutColorFilter(id: 'jd_01', name: 'JADE 01', category: 'Jade', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.92, g: 1.12, b: 1.08, gAdd: 8, sat: 1.1)),
  ZapCutColorFilter(id: 'jd_02', name: 'JADE 02', category: 'Jade', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.9, g: 1.16, b: 1.12, bAdd: 10, sat: 1.15)),
  ZapCutColorFilter(id: 'jd_03', name: 'JADE 03', category: 'Jade', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.95, g: 1.1, b: 1.02, gAdd: 6, sat: 0.95)),
  ZapCutColorFilter(id: 'jd_04', name: 'JADE 04', category: 'Jade', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.88, g: 1.14, b: 1.15, sat: 1.2)),

  // Foodie
  ZapCutColorFilter(id: 'fd_01', name: 'FOODIE 01', category: 'Foodie', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.18, g: 1.08, b: 0.9, rAdd: 12, gAdd: 6, sat: 1.28)),
  ZapCutColorFilter(id: 'fd_02', name: 'FOODIE 02', category: 'Foodie', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.22, g: 1.05, b: 0.88, rAdd: 14, sat: 1.32)),
  ZapCutColorFilter(id: 'fd_03', name: 'FOODIE 03', category: 'Foodie', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.15, g: 1.1, b: 0.95, gAdd: 8, sat: 1.22)),
  ZapCutColorFilter(id: 'fd_04', name: 'FOODIE 04', category: 'Foodie', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.2, g: 1.02, b: 0.85, rAdd: 10, sat: 1.35)),
  ZapCutColorFilter(id: 'fd_05', name: 'FOODIE 05', category: 'Foodie', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.14, g: 1.06, b: 0.92, rAdd: 8, sat: 1.18)),

  // Clear
  ZapCutColorFilter(id: 'cl_01', name: 'CLEAR 01', category: 'Clear', labelColor: const Color(0xFF0288D1), matrix: _tintMatrix(r: 1.06, g: 1.08, b: 1.14, bAdd: 10, sat: 1.12)),
  ZapCutColorFilter(id: 'cl_02', name: 'CLEAR 02', category: 'Clear', labelColor: const Color(0xFF0288D1), matrix: _tintMatrix(r: 1.08, g: 1.1, b: 1.16, rAdd: 8, gAdd: 8, bAdd: 12, sat: 1.18)),
  ZapCutColorFilter(id: 'cl_03', name: 'CLEAR 03', category: 'Clear', labelColor: const Color(0xFF0288D1), matrix: _tintMatrix(r: 1.04, g: 1.09, b: 1.15, bAdd: 12, sat: 1.15)),
  ZapCutColorFilter(id: 'cl_04', name: 'CLEAR 04', category: 'Clear', labelColor: const Color(0xFF0288D1), matrix: _tintMatrix(r: 1.1, g: 1.1, b: 1.12, rAdd: 10, gAdd: 10, bAdd: 10, sat: 1.1)),
  ZapCutColorFilter(id: 'cl_05', name: 'CLEAR 05', category: 'Clear', labelColor: const Color(0xFF0288D1), matrix: _tintMatrix(r: 1.05, g: 1.07, b: 1.18, bAdd: 14, sat: 1.2)),

  // Bright
  ZapCutColorFilter(id: 'br_01', name: 'BRIGHT 01', category: 'Bright', labelColor: const Color(0xFF5C6BC0), matrix: _tintMatrix(r: 1.14, g: 1.14, b: 1.16, rAdd: 16, gAdd: 16, bAdd: 18, sat: 1.05)),
  ZapCutColorFilter(id: 'br_02', name: 'BRIGHT 02', category: 'Bright', labelColor: const Color(0xFF5C6BC0), matrix: _tintMatrix(r: 1.18, g: 1.15, b: 1.14, rAdd: 20, gAdd: 18, bAdd: 16, sat: 1.08)),
  ZapCutColorFilter(id: 'br_03', name: 'BRIGHT 03', category: 'Bright', labelColor: const Color(0xFF5C6BC0), matrix: _tintMatrix(r: 1.12, g: 1.14, b: 1.2, rAdd: 14, gAdd: 16, bAdd: 20, sat: 1.06)),
  ZapCutColorFilter(id: 'br_04', name: 'BRIGHT 04', category: 'Bright', labelColor: const Color(0xFF5C6BC0), matrix: _tintMatrix(r: 1.16, g: 1.16, b: 1.16, rAdd: 22, gAdd: 22, bAdd: 22, sat: 1.02)),

  // Retro
  ZapCutColorFilter(id: 'rt_01', name: 'RETRO 01', category: 'Retro', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.24, g: 1.02, b: 0.76, rAdd: 16, gAdd: 6, sat: 1.15)),
  ZapCutColorFilter(id: 'rt_02', name: 'RETRO 02', category: 'Retro', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.28, g: 1.05, b: 0.72, rAdd: 18, gAdd: 8, sat: 1.2)),
  ZapCutColorFilter(id: 'rt_03', name: 'RETRO 03', category: 'Retro', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.2, g: 0.98, b: 0.78, rAdd: 14, sat: 1.05)),
  ZapCutColorFilter(id: 'rt_04', name: 'RETRO 04', category: 'Retro', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.22, g: 1.06, b: 0.8, rAdd: 12, gAdd: 8, sat: 1.1)),
  ZapCutColorFilter(id: 'rt_05', name: 'RETRO 05', category: 'Retro', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.26, g: 1.0, b: 0.74, rAdd: 15, sat: 1.18)),

  // Festive
  ZapCutColorFilter(id: 'fs_01', name: 'FESTIVE 01', category: 'Festive', labelColor: const Color(0xFFC62828), matrix: _tintMatrix(r: 1.24, g: 0.98, b: 0.95, rAdd: 16, sat: 1.25)),
  ZapCutColorFilter(id: 'fs_02', name: 'FESTIVE 02', category: 'Festive', labelColor: const Color(0xFFC62828), matrix: _tintMatrix(r: 1.22, g: 1.04, b: 0.9, rAdd: 14, gAdd: 6, sat: 1.22)),
  ZapCutColorFilter(id: 'fs_03', name: 'FESTIVE 03', category: 'Festive', labelColor: const Color(0xFFC62828), matrix: _tintMatrix(r: 1.26, g: 0.96, b: 0.92, rAdd: 18, sat: 1.3)),
  ZapCutColorFilter(id: 'fs_04', name: 'FESTIVE 04', category: 'Festive', labelColor: const Color(0xFFC62828), matrix: _tintMatrix(r: 1.18, g: 1.06, b: 0.94, rAdd: 12, gAdd: 6, sat: 1.18)),
  ZapCutColorFilter(id: 'fs_05', name: 'FESTIVE 05', category: 'Festive', labelColor: const Color(0xFFC62828), matrix: _tintMatrix(r: 1.2, g: 1.0, b: 0.88, rAdd: 15, sat: 1.24)),

  // Mint
  ZapCutColorFilter(id: 'mt_01', name: 'MINT 01', category: 'Mint', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.9, g: 1.14, b: 1.15, gAdd: 8, bAdd: 10, sat: 1.12)),
  ZapCutColorFilter(id: 'mt_02', name: 'MINT 02', category: 'Mint', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.88, g: 1.16, b: 1.18, gAdd: 10, bAdd: 12, sat: 1.16)),
  ZapCutColorFilter(id: 'mt_03', name: 'MINT 03', category: 'Mint', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.92, g: 1.12, b: 1.12, gAdd: 6, bAdd: 8, sat: 1.08)),
  ZapCutColorFilter(id: 'mt_04', name: 'MINT 04', category: 'Mint', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.86, g: 1.15, b: 1.2, bAdd: 14, sat: 1.18)),

  // Dreamy
  ZapCutColorFilter(id: 'dr_01', name: 'DREAMY 01', category: 'Dreamy', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.14, g: 1.1, b: 1.16, rAdd: 14, gAdd: 12, bAdd: 16, sat: 0.92)),
  ZapCutColorFilter(id: 'dr_02', name: 'DREAMY 02', category: 'Dreamy', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.16, g: 1.08, b: 1.14, rAdd: 16, bAdd: 14, sat: 0.88)),
  ZapCutColorFilter(id: 'dr_03', name: 'DREAMY 03', category: 'Dreamy', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.12, g: 1.12, b: 1.18, rAdd: 12, gAdd: 12, bAdd: 18, sat: 0.9)),
  ZapCutColorFilter(id: 'dr_04', name: 'DREAMY 04', category: 'Dreamy', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.18, g: 1.12, b: 1.1, rAdd: 16, gAdd: 12, sat: 0.94)),
  ZapCutColorFilter(id: 'dr_05', name: 'DREAMY 05', category: 'Dreamy', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.15, g: 1.09, b: 1.17, rAdd: 14, bAdd: 16, sat: 0.86)),

  // Aura
  ZapCutColorFilter(id: 'au_01', name: 'AURA 01', category: 'Aura', labelColor: const Color(0xFF7E57C2), matrix: _tintMatrix(r: 1.14, g: 0.94, b: 1.24, rAdd: 12, bAdd: 18, sat: 1.25)),
  ZapCutColorFilter(id: 'au_02', name: 'AURA 02', category: 'Aura', labelColor: const Color(0xFF7E57C2), matrix: _tintMatrix(r: 1.18, g: 0.92, b: 1.22, rAdd: 14, bAdd: 16, sat: 1.28)),
  ZapCutColorFilter(id: 'au_03', name: 'AURA 03', category: 'Aura', labelColor: const Color(0xFF7E57C2), matrix: _tintMatrix(r: 1.1, g: 0.96, b: 1.26, bAdd: 20, sat: 1.22)),
  ZapCutColorFilter(id: 'au_04', name: 'AURA 04', category: 'Aura', labelColor: const Color(0xFF7E57C2), matrix: _tintMatrix(r: 1.2, g: 0.95, b: 1.18, rAdd: 16, bAdd: 14, sat: 1.3)),
  ZapCutColorFilter(id: 'au_05', name: 'AURA 05', category: 'Aura', labelColor: const Color(0xFF7E57C2), matrix: _tintMatrix(r: 1.12, g: 0.94, b: 1.25, rAdd: 10, bAdd: 18, sat: 1.24)),

  // Breeze
  ZapCutColorFilter(id: 'bz_01', name: 'BREEZE 01', category: 'Breeze', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.08, g: 1.12, b: 1.04, gAdd: 10, sat: 1.12)),
  ZapCutColorFilter(id: 'bz_02', name: 'BREEZE 02', category: 'Breeze', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.06, g: 1.14, b: 1.08, gAdd: 12, bAdd: 6, sat: 1.15)),
  ZapCutColorFilter(id: 'bz_03', name: 'BREEZE 03', category: 'Breeze', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.1, g: 1.12, b: 1.02, rAdd: 8, gAdd: 8, sat: 1.1)),
  ZapCutColorFilter(id: 'bz_04', name: 'BREEZE 04', category: 'Breeze', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.05, g: 1.13, b: 1.1, gAdd: 10, bAdd: 8, sat: 1.14)),

  // Skin
  ZapCutColorFilter(id: 'sk_01', name: 'SKIN 01', category: 'Skin', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.12, g: 1.06, b: 1.04, rAdd: 12, gAdd: 8, bAdd: 8, sat: 1.04)),
  ZapCutColorFilter(id: 'sk_02', name: 'SKIN 02', category: 'Skin', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.14, g: 1.05, b: 1.06, rAdd: 14, gAdd: 8, bAdd: 10, sat: 1.06)),
  ZapCutColorFilter(id: 'sk_03', name: 'SKIN 03', category: 'Skin', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.1, g: 1.06, b: 1.02, rAdd: 10, gAdd: 8, sat: 1.02)),
  ZapCutColorFilter(id: 'sk_04', name: 'SKIN 04', category: 'Skin', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.15, g: 1.07, b: 1.05, rAdd: 14, gAdd: 10, bAdd: 8, sat: 1.05)),
  ZapCutColorFilter(id: 'sk_05', name: 'SKIN 05', category: 'Skin', labelColor: const Color(0xFFEC407A), matrix: _tintMatrix(r: 1.12, g: 1.04, b: 1.06, rAdd: 12, bAdd: 10, sat: 1.04)),

  // Moss
  ZapCutColorFilter(id: 'ms_01', name: 'MOSS 01', category: 'Moss', labelColor: const Color(0xFF2E7D32), matrix: _tintMatrix(r: 0.9, g: 1.14, b: 0.92, gAdd: 8, sat: 0.95)),
  ZapCutColorFilter(id: 'ms_02', name: 'MOSS 02', category: 'Moss', labelColor: const Color(0xFF2E7D32), matrix: _tintMatrix(r: 0.88, g: 1.16, b: 0.9, gAdd: 10, sat: 0.9)),
  ZapCutColorFilter(id: 'ms_03', name: 'MOSS 03', category: 'Moss', labelColor: const Color(0xFF2E7D32), matrix: _tintMatrix(r: 0.92, g: 1.12, b: 0.94, gAdd: 6, sat: 0.88)),

  // Barn
  ZapCutColorFilter(id: 'bn_gold', name: 'GOLD', category: 'Barn', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.24, g: 1.1, b: 0.78, rAdd: 16, gAdd: 10, sat: 1.2)),
  ZapCutColorFilter(id: 'bn_grape', name: 'GRAPE', category: 'Barn', labelColor: const Color(0xFF7B1FA2), matrix: _tintMatrix(r: 1.14, g: 0.92, b: 1.18, rAdd: 10, bAdd: 14, sat: 1.15)),
  ZapCutColorFilter(id: 'bn_vintage', name: 'VINTAGE', category: 'Barn', labelColor: const Color(0xFF6D4C41), matrix: _tintMatrix(r: 1.16, g: 1.04, b: 0.84, rAdd: 12, gAdd: 6, sat: 0.82)),
  ZapCutColorFilter(id: 'bn_harvest', name: 'HARVEST', category: 'Barn', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.22, g: 1.06, b: 0.8, rAdd: 14, gAdd: 8, sat: 1.18)),

  // Moody
  ZapCutColorFilter(id: 'md_01', name: 'MOODY 01', category: 'Moody', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.86, g: 0.96, b: 1.06, sat: 0.72)),
  ZapCutColorFilter(id: 'md_02', name: 'MOODY 02', category: 'Moody', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.84, g: 0.94, b: 1.08, sat: 0.68)),
  ZapCutColorFilter(id: 'md_03', name: 'MOODY 03', category: 'Moody', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.88, g: 0.98, b: 1.02, sat: 0.75)),
  ZapCutColorFilter(id: 'md_04', name: 'MOODY 04', category: 'Moody', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.82, g: 0.95, b: 1.05, sat: 0.65)),
  ZapCutColorFilter(id: 'md_05', name: 'MOODY 05', category: 'Moody', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 0.9, g: 0.95, b: 1.04, sat: 0.7)),

  // Cream
  ZapCutColorFilter(id: 'cr_01', name: 'CREAM 01', category: 'Cream', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.14, g: 1.1, b: 0.98, rAdd: 14, gAdd: 12, bAdd: 8, sat: 0.94)),
  ZapCutColorFilter(id: 'cr_02', name: 'CREAM 02', category: 'Cream', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.16, g: 1.12, b: 0.96, rAdd: 16, gAdd: 14, bAdd: 6, sat: 0.92)),
  ZapCutColorFilter(id: 'cr_03', name: 'CREAM 03', category: 'Cream', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.12, g: 1.08, b: 1.0, rAdd: 12, gAdd: 10, bAdd: 8, sat: 0.95)),
  ZapCutColorFilter(id: 'cr_04', name: 'CREAM 04', category: 'Cream', labelColor: const Color(0xFFF9A825), matrix: _tintMatrix(r: 1.15, g: 1.11, b: 0.95, rAdd: 15, gAdd: 12, sat: 0.9)),

  // Amber
  ZapCutColorFilter(id: 'am_ginkgo', name: 'GINKGO', category: 'Amber', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.24, g: 1.12, b: 0.78, rAdd: 14, gAdd: 10, sat: 1.22)),
  ZapCutColorFilter(id: 'am_lomo', name: 'LOMO', category: 'Amber', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.2, g: 1.05, b: 0.85, rAdd: 10, sat: 1.25)),
  ZapCutColorFilter(id: 'am_natural', name: 'NATURAL', category: 'Amber', labelColor: const Color(0xFF8D6E63), matrix: _tintMatrix(r: 1.1, g: 1.05, b: 0.94, rAdd: 8, sat: 1.04)),
  ZapCutColorFilter(id: 'am_cocoa', name: 'COCOA', category: 'Amber', labelColor: const Color(0xFF5D4037), matrix: _tintMatrix(r: 1.12, g: 1.0, b: 0.88, rAdd: 8, sat: 0.82)),
  ZapCutColorFilter(id: 'am_memo', name: 'MEMO', category: 'Amber', labelColor: const Color(0xFF6D4C41), matrix: _tintMatrix(r: 1.08, g: 1.02, b: 0.92, sat: 0.75)),

  // Duo
  ZapCutColorFilter(id: 'du_01', name: 'DUO 01', category: 'Duo', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.72, g: 1.26, b: 1.18, gAdd: 12, bAdd: 12, sat: 1.35)),
  ZapCutColorFilter(id: 'du_02', name: 'DUO 02', category: 'Duo', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 1.28, g: 0.86, b: 1.16, rAdd: 16, bAdd: 12, sat: 1.38)),
  ZapCutColorFilter(id: 'du_03', name: 'DUO 03', category: 'Duo', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 1.26, g: 1.12, b: 0.74, rAdd: 16, gAdd: 10, sat: 1.4)),
  ZapCutColorFilter(id: 'du_04', name: 'DUO 04', category: 'Duo', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 0.78, g: 1.18, b: 1.28, gAdd: 10, bAdd: 16, sat: 1.36)),
  ZapCutColorFilter(id: 'du_05', name: 'DUO 05', category: 'Duo', labelColor: const Color(0xFF00897B), matrix: _tintMatrix(r: 1.24, g: 0.82, b: 1.24, rAdd: 14, bAdd: 16, sat: 1.42)),

  // Fresh
  ZapCutColorFilter(id: 'fr_01', name: 'FRESH 01', category: 'Fresh', labelColor: const Color(0xFF43A047), matrix: _tintMatrix(r: 0.98, g: 1.14, b: 1.04, gAdd: 10, sat: 1.16)),
  ZapCutColorFilter(id: 'fr_02', name: 'FRESH 02', category: 'Fresh', labelColor: const Color(0xFF43A047), matrix: _tintMatrix(r: 0.96, g: 1.16, b: 1.06, gAdd: 12, sat: 1.18)),
  ZapCutColorFilter(id: 'fr_03', name: 'FRESH 03', category: 'Fresh', labelColor: const Color(0xFF43A047), matrix: _tintMatrix(r: 1.0, g: 1.12, b: 1.02, gAdd: 8, sat: 1.14)),
  ZapCutColorFilter(id: 'fr_04', name: 'FRESH 04', category: 'Fresh', labelColor: const Color(0xFF43A047), matrix: _tintMatrix(r: 0.95, g: 1.15, b: 1.08, gAdd: 10, bAdd: 6, sat: 1.2)),
  ZapCutColorFilter(id: 'fr_05', name: 'FRESH 05', category: 'Fresh', labelColor: const Color(0xFF43A047), matrix: _tintMatrix(r: 1.02, g: 1.13, b: 1.04, gAdd: 10, sat: 1.15)),

  // Film
  ZapCutColorFilter(id: 'fl_01', name: 'FILM 01', category: 'Film', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.14, g: 1.06, b: 0.9, rAdd: 10, gAdd: 6, sat: 0.92)),
  ZapCutColorFilter(id: 'fl_02', name: 'FILM 02', category: 'Film', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.16, g: 1.04, b: 0.88, rAdd: 12, sat: 0.88)),
  ZapCutColorFilter(id: 'fl_03', name: 'FILM 03', category: 'Film', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.1, g: 1.08, b: 0.94, gAdd: 8, sat: 0.9)),
  ZapCutColorFilter(id: 'fl_04', name: 'FILM 04', category: 'Film', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.12, g: 1.04, b: 0.92, rAdd: 8, sat: 0.85)),
  ZapCutColorFilter(id: 'fl_05', name: 'FILM 05', category: 'Film', labelColor: const Color(0xFFD84315), matrix: _tintMatrix(r: 1.18, g: 1.06, b: 0.86, rAdd: 14, gAdd: 6, sat: 0.94)),

  // Plum
  ZapCutColorFilter(id: 'pl_bright', name: 'BRIGHT', category: 'Plum', labelColor: const Color(0xFFC2185B), matrix: _tintMatrix(r: 1.16, g: 1.04, b: 1.14, rAdd: 14, bAdd: 12, sat: 1.14)),
  ZapCutColorFilter(id: 'pl_story', name: 'STORY', category: 'Plum', labelColor: const Color(0xFFC2185B), matrix: _tintMatrix(r: 1.14, g: 0.98, b: 1.12, rAdd: 10, bAdd: 10, sat: 1.06)),
  ZapCutColorFilter(id: 'pl_dew', name: 'DEW', category: 'Plum', labelColor: const Color(0xFFC2185B), matrix: _tintMatrix(r: 1.1, g: 1.02, b: 1.16, bAdd: 14, sat: 1.1)),
  ZapCutColorFilter(id: 'pl_pink', name: 'PINK', category: 'Plum', labelColor: const Color(0xFFC2185B), matrix: _tintMatrix(r: 1.2, g: 0.96, b: 1.14, rAdd: 16, bAdd: 12, sat: 1.18)),

  // Spot
  ZapCutColorFilter(id: 'sp_red', name: 'RED', category: 'Spot', labelColor: const Color(0xFFD32F2F), matrix: _tintMatrix(r: 1.32, g: 0.88, b: 0.88, rAdd: 18, sat: 1.25)),
  ZapCutColorFilter(id: 'sp_orange', name: 'ORANGE', category: 'Spot', labelColor: const Color(0xFFF57C00), matrix: _tintMatrix(r: 1.28, g: 1.06, b: 0.82, rAdd: 16, gAdd: 8, sat: 1.24)),
  ZapCutColorFilter(id: 'sp_yellow', name: 'YELLOW', category: 'Spot', labelColor: const Color(0xFFFBC02D), matrix: _tintMatrix(r: 1.24, g: 1.2, b: 0.78, rAdd: 14, gAdd: 14, sat: 1.22)),
  ZapCutColorFilter(id: 'sp_green', name: 'GREEN', category: 'Spot', labelColor: const Color(0xFF388E3C), matrix: _tintMatrix(r: 0.86, g: 1.28, b: 0.9, gAdd: 16, sat: 1.24)),
  ZapCutColorFilter(id: 'sp_cyan', name: 'CYAN', category: 'Spot', labelColor: const Color(0xFF0097A7), matrix: _tintMatrix(r: 0.84, g: 1.2, b: 1.26, gAdd: 12, bAdd: 16, sat: 1.24)),
  ZapCutColorFilter(id: 'sp_blue', name: 'BLUE', category: 'Spot', labelColor: const Color(0xFF1976D2), matrix: _tintMatrix(r: 0.86, g: 0.96, b: 1.32, bAdd: 18, sat: 1.25)),
  ZapCutColorFilter(id: 'sp_magenta', name: 'MAGENTA', category: 'Spot', labelColor: const Color(0xFFC2185B), matrix: _tintMatrix(r: 1.26, g: 0.86, b: 1.24, rAdd: 14, bAdd: 14, sat: 1.26)),

  // Cosy
  ZapCutColorFilter(id: 'cs_latte', name: 'LATTE', category: 'Cosy', labelColor: const Color(0xFF8D6E63), matrix: _tintMatrix(r: 1.14, g: 1.05, b: 0.9, rAdd: 10, gAdd: 6, sat: 0.92)),
  ZapCutColorFilter(id: 'cs_time', name: 'TIME', category: 'Cosy', labelColor: const Color(0xFF8D6E63), matrix: _tintMatrix(r: 1.16, g: 1.06, b: 0.88, rAdd: 12, gAdd: 6, sat: 0.88)),
  ZapCutColorFilter(id: 'cs_circus', name: 'CIRCUS', category: 'Cosy', labelColor: const Color(0xFF00838F), matrix: _tintMatrix(r: 1.18, g: 1.08, b: 0.94, rAdd: 10, sat: 1.22)),
  ZapCutColorFilter(id: 'cs_warm', name: 'WARM', category: 'Cosy', labelColor: const Color(0xFFEF6C00), matrix: _tintMatrix(r: 1.22, g: 1.08, b: 0.86, rAdd: 14, gAdd: 8, sat: 1.12)),

  // Neon
  ZapCutColorFilter(id: 'nn_01', name: 'NEON 01', category: 'Neon', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.9, g: 1.1, b: 1.25, sat: 0.15)),
  ZapCutColorFilter(id: 'nn_02', name: 'NEON 02', category: 'Neon', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 1.32, g: 0.82, b: 1.34, rAdd: 18, bAdd: 22, sat: 1.45)),
  ZapCutColorFilter(id: 'nn_03', name: 'NEON 03', category: 'Neon', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 0.78, g: 1.3, b: 1.28, gAdd: 18, bAdd: 18, sat: 1.45)),
  ZapCutColorFilter(id: 'nn_04', name: 'NEON 04', category: 'Neon', labelColor: const Color(0xFF00ACC1), matrix: _tintMatrix(r: 1.28, g: 1.16, b: 0.74, rAdd: 18, gAdd: 14, sat: 1.45)),

  // Cinema
  ZapCutColorFilter(id: 'cn_01', name: 'CINEMA 01', category: 'Cinema', labelColor: const Color(0xFF1565C0), matrix: _tintMatrix(r: 0.94, g: 1.06, b: 1.16, bAdd: 10, sat: 1.08)),
  ZapCutColorFilter(id: 'cn_02', name: 'CINEMA 02', category: 'Cinema', labelColor: const Color(0xFF1565C0), matrix: _tintMatrix(r: 1.12, g: 1.04, b: 0.92, rAdd: 8, sat: 1.1)),
  ZapCutColorFilter(id: 'cn_03', name: 'CINEMA 03', category: 'Cinema', labelColor: const Color(0xFF1565C0), matrix: _tintMatrix(r: 0.9, g: 1.05, b: 1.18, bAdd: 12, sat: 1.04)),
  ZapCutColorFilter(id: 'cn_04', name: 'CINEMA 04', category: 'Cinema', labelColor: const Color(0xFF1565C0), matrix: _tintMatrix(r: 1.08, g: 1.06, b: 0.96, rAdd: 6, sat: 1.06)),
  ZapCutColorFilter(id: 'cn_05', name: 'CINEMA 05', category: 'Cinema', labelColor: const Color(0xFF1565C0), matrix: _tintMatrix(r: 0.92, g: 1.08, b: 1.14, gAdd: 6, bAdd: 10, sat: 1.12)),
];

class InShotColorFilterSheet extends StatefulWidget {
  final ZapCutColorFilter? initialFilter;
  final double initialIntensity;
  final ImageProvider? videoFrameImage;
  final void Function(ZapCutColorFilter? filter, double intensity) onChanged;
  final void Function(ZapCutColorFilter? filter, double intensity) onConfirm;

  const InShotColorFilterSheet({
    super.key,
    this.initialFilter,
    this.initialIntensity = 1.0,
    this.videoFrameImage,
    required this.onChanged,
    required this.onConfirm,
  });

  @override
  State<InShotColorFilterSheet> createState() => _InShotColorFilterSheetState();
}

class _InShotColorFilterSheetState extends State<InShotColorFilterSheet> {
  final List<String> _allCategories = [
    'Feature',
    'Lunar',
    'Jade',
    'Foodie',
    'Clear',
    'Bright',
    'Retro',
    'Festive',
    'Mint',
    'Dreamy',
    'Aura',
    'Breeze',
    'Skin',
    'Moss',
    'Barn',
    'Moody',
    'Cream',
    'Amber',
    'Duo',
    'Fresh',
    'Film',
    'Plum',
    'Spot',
    'Cosy',
    'Neon',
    'Cinema',
  ];

  final Set<String> _hiddenCategories = {};
  late String _selectedCategory;
  ZapCutColorFilter? _selectedFilter;
  late double _intensity;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
    _intensity = widget.initialIntensity;
    _selectedCategory = _selectedFilter?.category ?? 'Feature';
  }

  List<String> get _visibleCategories =>
      _allCategories.where((c) => !_hiddenCategories.contains(c)).toList();

  List<ZapCutColorFilter> get _filtersInSelectedCategory =>
      kAllFreeColorFilters.where((f) => f.category == _selectedCategory).toList();

  void _openFilterManage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141518),
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.78,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Manage (100% Free)',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.check, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ReorderableListView.builder(
                      itemCount: _allCategories.length,
                      onReorder: (oldIndex, newIndex) {
                        setModalState(() {
                          if (newIndex > oldIndex) newIndex -= 1;
                          final item = _allCategories.removeAt(oldIndex);
                          _allCategories.insert(newIndex, item);
                        });
                        setState(() {});
                      },
                      itemBuilder: (_, index) {
                        final cat = _allCategories[index];
                        final visible = !_hiddenCategories.contains(cat);
                        return ListTile(
                          key: ValueKey(cat),
                          leading: IconButton(
                            icon: Icon(
                              visible ? Icons.visibility : Icons.visibility_off,
                              color: visible ? const Color(0xFF00ACC1) : Colors.white38,
                            ),
                            onPressed: () {
                              setModalState(() {
                                if (visible && _visibleCategories.length > 1) {
                                  _hiddenCategories.add(cat);
                                } else {
                                  _hiddenCategories.remove(cat);
                                }
                              });
                              setState(() {
                                if (_hiddenCategories.contains(_selectedCategory)) {
                                  _selectedCategory = _visibleCategories.first;
                                }
                              });
                            },
                          ),
                          title: Text(
                            cat,
                            style: TextStyle(
                              color: visible ? Colors.white : Colors.white38,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: const Icon(Icons.menu, color: Colors.white38),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardThumbnail(List<double>? matrix) {
    Widget base;
    if (widget.videoFrameImage != null) {
      base = Image(
        image: widget.videoFrameImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      // Crisp portrait gradient fallback agar video frame abhi pass nahi hua hai
      base = Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1565C0), Color(0xFF8D6E63), Color(0xFF3E2723)],
          ),
        ),
        child: const Center(
          child: Icon(Icons.person, color: Colors.white70, size: 32),
        ),
      );
    }

    if (matrix == null) return base;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(matrix),
      child: base,
    );
  }

  Widget _buildOriginalCard() {
    final isOriginal = _selectedFilter == null;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = null);
        widget.onChanged(null, _intensity);
      },
      child: Container(
        width: 68,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF23252B),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isOriginal ? Colors.white : Colors.white12,
            width: isOriginal ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.not_interested, color: Colors.white, size: 28),
            SizedBox(height: 6),
            Text(
              'ORIGINAL',
              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard(ZapCutColorFilter filter) {
    final isSelected = _selectedFilter?.id == filter.id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = filter);
        widget.onChanged(filter, _intensity);
      },
      child: Container(
        width: 72,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Column(
            children: [
              Expanded(
                child: _buildCardThumbnail(filter.blendedMatrix(_intensity)),
              ),
              Container(
                width: double.infinity,
                color: filter.labelColor,
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                child: Text(
                  filter.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleCats = _visibleCategories;
    final filters = _filtersInSelectedCategory;

    return Container(
      color: const Color(0xFF141518),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Header: Filter | Free badge | Check
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Text(
                  'Filter',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E676).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'ALL 100% FREE',
                    style: TextStyle(color: Color(0xFF00E676), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    widget.onConfirm(_selectedFilter, _intensity);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check, color: Colors.white),
                ),
              ],
            ),
          ),

          // Category Row (Feature, Lunar, Jade, Foodie, Clear, Bright, ...)
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: visibleCats.length,
              itemBuilder: (context, index) {
                final cat = visibleCats[index];
                final active = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: active ? Colors.white : Colors.white54,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Intensity Slider (0 - 100)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${(_intensity * 100).round()}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _intensity,
                    min: 0.0,
                    max: 1.0,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white24,
                    onChanged: _selectedFilter == null
                        ? null
                        : (val) {
                            setState(() => _intensity = val);
                            widget.onChanged(_selectedFilter, val);
                          },
                  ),
                ),
              ],
            ),
          ),

          // Picture Preview Cards + Settings (Filter Manage) button at the end
          SizedBox(
            height: 92,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: filters.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) return _buildOriginalCard();
                if (index == filters.length + 1) {
                  return GestureDetector(
                    onTap: _openFilterManage,
                    child: Container(
                      width: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFF23252B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Icon(Icons.settings, color: Colors.white70, size: 26),
                    ),
                  );
                }
                return _buildFilterCard(filters[index - 1]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
