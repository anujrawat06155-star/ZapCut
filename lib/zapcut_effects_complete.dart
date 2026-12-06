import 'package:flutter/material.dart';

class ZapCutEffectItem {
  final String id;
  final String name;
  final String category;
  final Color badgeColor;
  final List<double>? colorMatrix;
  final double scalePreview;
  final double rotationPreview;
  final String visualTag;

  const ZapCutEffectItem({
    required this.id,
    required this.name,
    required this.category,
    this.badgeColor = const Color(0xFF00ACC1),
    this.colorMatrix,
    this.scalePreview = 1.0,
    this.rotationPreview = 0.0,
    this.visualTag = 'FX',
  });
}

const List<double> _kBwMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0,      0,      0,      1, 0,
];

const List<double> _kRgbMatrix = <double>[
  1.35, 0.0,  0.2,  0, 0,
  0.0,  0.85, 0.15, 0, 0,
  0.25, 0.0,  1.4,  0, 0,
  0,    0,    0,    1, 0,
];

const List<double> _kRetroMatrix = <double>[
  1.25, 0.15, 0.0,  0, 10,
  0.05, 1.05, 0.05, 0, 5,
  0.0,  0.05, 0.75, 0, 0,
  0,    0,    0,    1, 0,
];

const List<double> _kVividMatrix = <double>[
  1.32, 0.1,  0.0,  0, 10,
  0.0,  1.32, 0.1,  0, 10,
  0.1,  0.0,  1.32, 0, 10,
  0,    0,    0,    1, 0,
];

const List<double> _kNeonMatrix = <double>[
  0.8,  0.1,  0.4,  0, 12,
  0.1,  1.15, 0.3,  0, 8,
  0.3,  0.2,  1.45, 0, 16,
  0,    0,    0,    1, 0,
];

const List<double> _kInvertMatrix = <double>[
  -1,  0,  0, 0, 255,
   0, -1,  0, 0, 255,
   0,  0, -1, 0, 255,
   0,  0,  0, 1, 0,
];

const List<String> kZapCutEffectCategories = [
  'Basic',
  'Glitch',
  'Vibrate',
  'Shake',
  'Twist',
  'Fade',
  'Film',
  'Blur',
  'Beats',
  'Analog',
  'Split',
  'Retro',
  'Retro2',
  'Lens',
  'Bling',
  'Glass',
  'Netting',
  'Weather',
  'Stylize',
  'Celebrate',
  'Style',
  'Distort',
];

/// Saare 22 Effect categories aur saare effects (100% FREE)
const List<ZapCutEffectItem> kAllInShotEffects = [
  // 1. Basic
  ZapCutEffectItem(id: 'bs_slow_zoom', name: 'SLOW ZOOM', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 1.14, visualTag: 'ZOOM+'),
  ZapCutEffectItem(id: 'bs_jump_zoom', name: 'JUMP ZOOM', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 1.25, visualTag: 'JUMP'),
  ZapCutEffectItem(id: 'bs_zoom_out', name: 'ZOOM OUT', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 0.86, visualTag: 'OUT'),
  ZapCutEffectItem(id: 'bs_tremble', name: 'TREMBLE', category: 'Basic', badgeColor: Color(0xFF00838F), rotationPreview: 0.04, visualTag: 'TRMB'),
  ZapCutEffectItem(id: 'bs_thrill', name: 'THRILL', category: 'Basic', badgeColor: Color(0xFF00838F), scalePreview: 1.18, colorMatrix: _kVividMatrix, visualTag: 'THRL'),
  ZapCutEffectItem(id: 'bs_roll', name: 'ROLL', category: 'Basic', badgeColor: Color(0xFF00838F), rotationPreview: 0.14, visualTag: 'ROLL'),

  // 2. Glitch
  ZapCutEffectItem(id: 'gl_tremble', name: 'TREMBLE', category: 'Glitch', badgeColor: Color(0xFF00838F), rotationPreview: 0.04, visualTag: 'TRMB'),
  ZapCutEffectItem(id: 'gl_thrill', name: 'THRILL', category: 'Glitch', badgeColor: Color(0xFF00838F), scalePreview: 1.16, visualTag: 'THRL'),
  ZapCutEffectItem(id: 'gl_roll', name: 'ROLL', category: 'Glitch', badgeColor: Color(0xFF00838F), rotationPreview: 0.14, visualTag: 'ROLL'),
  ZapCutEffectItem(id: 'gl_glitch', name: 'GLITCH', category: 'Glitch', badgeColor: Color(0xFF00E676), colorMatrix: _kRgbMatrix, visualTag: 'GLITCH'),
  ZapCutEffectItem(id: 'gl_noise', name: 'NOISE', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'NOISE'),
  ZapCutEffectItem(id: 'gl_tv', name: 'TV', category: 'Glitch', badgeColor: Color(0xFFC62828), colorMatrix: _kNeonMatrix, visualTag: 'TV'),
  ZapCutEffectItem(id: 'gl_rgb', name: 'RGB', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'RGB'),
  ZapCutEffectItem(id: 'gl_convex', name: 'CONVEX', category: 'Glitch', badgeColor: Color(0xFF1565C0), scalePreview: 1.24, visualTag: 'CNVX'),
  ZapCutEffectItem(id: 'gl_ghost', name: 'GHOST', category: 'Glitch', badgeColor: Color(0xFFD81B60), colorMatrix: _kNeonMatrix, visualTag: 'GHST'),
  ZapCutEffectItem(id: 'gl_jpeg', name: 'JPEG', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'JPEG'),

  // 3. Vibrate
  ZapCutEffectItem(id: 'vb_strobe', name: 'STROBE', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'STRB'),
  ZapCutEffectItem(id: 'vb_flash', name: 'FLASH', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'FLSH'),
  ZapCutEffectItem(id: 'vb_flow', name: 'FLOW', category: 'Vibrate', badgeColor: Color(0xFF00ACC1), scalePreview: 1.12, visualTag: 'FLOW'),
  ZapCutEffectItem(id: 'vb_flicker', name: 'FLICKER', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'FLCK'),
  ZapCutEffectItem(id: 'vb_flip', name: 'FLIP', category: 'Vibrate', badgeColor: Color(0xFF00838F), rotationPreview: -0.08, visualTag: 'FLIP'),
  ZapCutEffectItem(id: 'vb_multi', name: 'MULTI', category: 'Vibrate', badgeColor: Color(0xFF00838F), scalePreview: 0.9, visualTag: 'MLTI'),
  ZapCutEffectItem(id: 'vb_leap', name: 'LEAP', category: 'Vibrate', badgeColor: Color(0xFF00838F), scalePreview: 1.2, visualTag: 'LEAP'),

  // 4. Shake
  ZapCutEffectItem(id: 'sh_node', name: 'NODE', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.08, visualTag: 'NODE'),
  ZapCutEffectItem(id: 'sh_whirl', name: 'WHIRL', category: 'Shake', badgeColor: Color(0xFF00838F), rotationPreview: 0.12, visualTag: 'WHRL'),
  ZapCutEffectItem(id: 'sh_left', name: 'LEFT', category: 'Shake', badgeColor: Color(0xFF00ACC1), rotationPreview: -0.06, visualTag: 'LEFT'),
  ZapCutEffectItem(id: 'sh_flutter', name: 'FLUTTER', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.14, visualTag: 'FLTR'),
  ZapCutEffectItem(id: 'sh_bass', name: 'BASS', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.22, visualTag: 'BASS'),
  ZapCutEffectItem(id: 'sh_shake', name: 'SHAKE', category: 'Shake', badgeColor: Color(0xFF00ACC1), rotationPreview: 0.06, visualTag: 'SHKE'),
  ZapCutEffectItem(id: 'sh_cam', name: 'CAM SHAKE', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.15, visualTag: 'CAM'),

  // 5. Twist
  ZapCutEffectItem(id: 'tw_warp', name: 'WARP', category: 'Twist', badgeColor: Color(0xFF00838F), scalePreview: 1.18, visualTag: 'WARP'),
  ZapCutEffectItem(id: 'tw_soul', name: 'SOUL', category: 'Twist', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'SOUL'),
  ZapCutEffectItem(id: 'tw_choppy', name: 'CHOPPY', category: 'Twist', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'CHPY'),
  ZapCutEffectItem(id: 'tw_elastic', name: 'ELASTIC', category: 'Twist', badgeColor: Color(0xFF00ACC1), scalePreview: 1.2, visualTag: 'ELST'),
  ZapCutEffectItem(id: 'tw_sway', name: 'SWAY', category: 'Twist', badgeColor: Color(0xFF00838F), rotationPreview: 0.08, visualTag: 'SWAY'),
  ZapCutEffectItem(id: 'tw_circle', name: 'CIRCLE', category: 'Twist', badgeColor: Color(0xFF1565C0), scalePreview: 1.12, visualTag: 'CRCL'),
  ZapCutEffectItem(id: 'tw_raindrop', name: 'RAINDROP', category: 'Twist', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'DROP'),
  ZapCutEffectItem(id: 'tw_tilt_x', name: 'TILT X', category: 'Twist', badgeColor: Color(0xFF00838F), rotationPreview: 0.05, visualTag: 'TLTX'),
  ZapCutEffectItem(id: 'tw_tilt_y', name: 'TILT Y', category: 'Twist', badgeColor: Color(0xFF00838F), rotationPreview: -0.05, visualTag: 'TLTY'),

  // 6. Fade
  ZapCutEffectItem(id: 'fd_white', name: 'WHITE', category: 'Fade', badgeColor: Color(0xFF455A64), colorMatrix: _kVividMatrix, visualTag: 'WHT'),
  ZapCutEffectItem(id: 'fd_black', name: 'BLACK', category: 'Fade', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'BLK'),
  ZapCutEffectItem(id: 'fd_blur', name: 'BLUR', category: 'Fade', badgeColor: Color(0xFF00ACC1), visualTag: 'BLUR'),
  ZapCutEffectItem(id: 'fd_glass', name: 'GLASS', category: 'Fade', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'GLSS'),
  ZapCutEffectItem(id: 'fd_mosaic', name: 'MOSAIC', category: 'Fade', badgeColor: Color(0xFF00838F), visualTag: 'MOSC'),

  // 7. Film
  ZapCutEffectItem(id: 'fm_bw', name: 'B&W', category: 'Film', badgeColor: Color(0xFF00ACC1), colorMatrix: _kBwMatrix, visualTag: 'B&W'),
  ZapCutEffectItem(id: 'fm_focus', name: 'FOCUS', category: 'Film', badgeColor: Color(0xFF00838F), scalePreview: 1.14, visualTag: 'FOCS'),
  ZapCutEffectItem(id: 'fm_zoom', name: 'ZOOM', category: 'Film', badgeColor: Color(0xFF00838F), scalePreview: 1.2, visualTag: 'ZOOM'),
  ZapCutEffectItem(id: 'fm_shutter', name: 'SHUTTER', category: 'Film', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'SHTR'),
  ZapCutEffectItem(id: 'fm_moment', name: 'MOMENT', category: 'Film', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'MMNT'),
  ZapCutEffectItem(id: 'fm_darken', name: 'DARKEN', category: 'Film', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'DARK'),

  // 8. Blur
  ZapCutEffectItem(id: 'bl_bass', name: 'BASS', category: 'Blur', badgeColor: Color(0xFF00838F), scalePreview: 1.16, visualTag: 'BASS'),
  ZapCutEffectItem(id: 'bl_circle', name: 'CIRCLE', category: 'Blur', badgeColor: Color(0xFF00838F), visualTag: 'CRCL'),
  ZapCutEffectItem(id: 'bl_diamond', name: 'DIAMOND', category: 'Blur', badgeColor: Color(0xFF00ACC1), rotationPreview: 0.05, visualTag: 'DMND'),
  ZapCutEffectItem(id: 'bl_hexagon', name: 'HEXAGON', category: 'Blur', badgeColor: Color(0xFF1565C0), visualTag: 'HEXA'),
  ZapCutEffectItem(id: 'bl_heart', name: 'HEART', category: 'Blur', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'HART'),

  // 9. Beats
  ZapCutEffectItem(id: 'bt_zoom', name: 'ZOOM', category: 'Beats', badgeColor: Color(0xFF00ACC1), scalePreview: 1.22, visualTag: 'ZOOM'),
  ZapCutEffectItem(id: 'bt_soul', name: 'SOUL', category: 'Beats', badgeColor: Color(0xFF1565C0), colorMatrix: _kRetroMatrix, visualTag: 'SOUL'),
  ZapCutEffectItem(id: 'bt_shake', name: 'SHAKE', category: 'Beats', badgeColor: Color(0xFF00838F), rotationPreview: 0.06, visualTag: 'SHKE'),
  ZapCutEffectItem(id: 'bt_white', name: 'WHITE', category: 'Beats', badgeColor: Color(0xFF455A64), colorMatrix: _kVividMatrix, visualTag: 'WHT'),
  ZapCutEffectItem(id: 'bt_black', name: 'BLACK', category: 'Beats', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'BLK'),
  ZapCutEffectItem(id: 'bt_bright', name: 'BRIGHT', category: 'Beats', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'BRGT'),
  ZapCutEffectItem(id: 'bt_rgb', name: 'RGB', category: 'Beats', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'RGB'),
  ZapCutEffectItem(id: 'bt_noise', name: 'NOISE', category: 'Beats', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'NOIS'),

  // 10. Analog
  ZapCutEffectItem(id: 'an_date', name: 'DATE', category: 'Analog', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'DATE'),
  ZapCutEffectItem(id: 'an_shorts', name: 'SHORTS', category: 'Analog', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'SHRT'),
  ZapCutEffectItem(id: 'an_split', name: 'SPLIT', category: 'Analog', badgeColor: Color(0xFF00838F), visualTag: 'SPLT'),
  ZapCutEffectItem(id: 'an_super8', name: 'SUPER 8', category: 'Analog', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRetroMatrix, visualTag: 'SUP8'),
  ZapCutEffectItem(id: 'an_flicker', name: 'FLICKER', category: 'Analog', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'FLCK'),
  ZapCutEffectItem(id: 'an_classic', name: 'CLASSIC', category: 'Analog', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'CLSC'),

  // 11. Split
  ZapCutEffectItem(id: 'sp_two', name: 'TWO', category: 'Split', badgeColor: Color(0xFF1565C0), visualTag: '2X'),
  ZapCutEffectItem(id: 'sp_four', name: 'FOUR', category: 'Split', badgeColor: Color(0xFF00838F), visualTag: '4X'),
  ZapCutEffectItem(id: 'sp_nine', name: 'NINE', category: 'Split', badgeColor: Color(0xFF00838F), visualTag: '9X'),
  ZapCutEffectItem(id: 'sp_multi', name: 'MULTI', category: 'Split', badgeColor: Color(0xFF00838F), visualTag: 'MLTI'),
  ZapCutEffectItem(id: 'sp_kaleido', name: 'KALEIDO', category: 'Split', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'KALD'),

  // 12. Retro
  ZapCutEffectItem(id: 'rt_noise', name: 'NOISE', category: 'Retro', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'NOIS'),
  ZapCutEffectItem(id: 'rt_bw', name: 'BW', category: 'Retro', badgeColor: Color(0xFF1565C0), colorMatrix: _kBwMatrix, visualTag: 'BW'),
  ZapCutEffectItem(id: 'rt_light', name: 'LIGHT', category: 'Retro', badgeColor: Color(0xFFD84315), colorMatrix: _kRetroMatrix, visualTag: 'LGHT'),
  ZapCutEffectItem(id: 'rt_rec', name: 'REC', category: 'Retro', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'REC'),
  ZapCutEffectItem(id: 'rt_vhs', name: 'VHS', category: 'Retro', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRgbMatrix, visualTag: 'VHS'),

  // 13. Retro2
  ZapCutEffectItem(id: 'r2_noise', name: 'NOISE', category: 'Retro2', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'NOIS'),
  ZapCutEffectItem(id: 'r2_line', name: 'LINE', category: 'Retro2', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'LINE'),
  ZapCutEffectItem(id: 'r2_grain', name: 'GRAIN', category: 'Retro2', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'GRIN'),
  ZapCutEffectItem(id: 'r2_flash', name: 'FLASH', category: 'Retro2', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'FLSH'),
  ZapCutEffectItem(id: 'r2_light', name: 'LIGHT', category: 'Retro2', badgeColor: Color(0xFF1565C0), colorMatrix: _kRetroMatrix, visualTag: 'LGHT'),

  // 14. Lens
  ZapCutEffectItem(id: 'ln_light', name: 'LIGHT', category: 'Lens', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'LGHT'),
  ZapCutEffectItem(id: 'ln_number', name: 'NUMBER', category: 'Lens', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'NUMB'),
  ZapCutEffectItem(id: 'ln_invert', name: 'INVERT', category: 'Lens', badgeColor: Color(0xFF00ACC1), colorMatrix: _kInvertMatrix, visualTag: 'INVT'),
  ZapCutEffectItem(id: 'ln_leakage', name: 'LEAKAGE', category: 'Lens', badgeColor: Color(0xFFD84315), colorMatrix: _kRetroMatrix, visualTag: 'LEAK'),
  ZapCutEffectItem(id: 'ln_convex', name: 'CONVEX', category: 'Lens', badgeColor: Color(0xFF00838F), scalePreview: 1.22, visualTag: 'CNVX'),
  ZapCutEffectItem(id: 'ln_concave', name: 'CONCAVE', category: 'Lens', badgeColor: Color(0xFFD81B60), scalePreview: 0.85, visualTag: 'CNCV'),
  ZapCutEffectItem(id: 'ln_nvg', name: 'NVG', category: 'Lens', badgeColor: Color(0xFF2E7D32), colorMatrix: _kNeonMatrix, visualTag: 'NVG'),

  // 15. Bling
  ZapCutEffectItem(id: 'bg_spark', name: 'SPARK', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'SPRK'),
  ZapCutEffectItem(id: 'bg_shimmer', name: 'SHIMMER', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'SHMR'),
  ZapCutEffectItem(id: 'bg_glow', name: 'GLOW', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'GLOW'),
  ZapCutEffectItem(id: 'bg_pink', name: 'PINK', category: 'Bling', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'PINK'),
  ZapCutEffectItem(id: 'bg_violet', name: 'VIOLET', category: 'Bling', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'VIOL'),
  ZapCutEffectItem(id: 'bg_mixed', name: 'MIXED', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'MIXD'),
  ZapCutEffectItem(id: 'bg_shine', name: 'SHINE', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'SHNE'),
  ZapCutEffectItem(id: 'bg_twinkle', name: 'TWINKLE', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'TWNK'),
  ZapCutEffectItem(id: 'bg_glimmer', name: 'GLIMMER', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'GLMR'),
  ZapCutEffectItem(id: 'bg_love', name: 'LOVE', category: 'Bling', badgeColor: Color(0xFFD81B60), colorMatrix: _kVividMatrix, visualTag: 'LOVE'),
  ZapCutEffectItem(id: 'bg_star', name: 'STAR', category: 'Bling', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'STAR'),

  // 16. Glass
  ZapCutEffectItem(id: 'gs_shatter', name: 'SHATTER', category: 'Glass', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'SHTR'),
  ZapCutEffectItem(id: 'gs_crack', name: 'CRACK', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'CRCK'),
  ZapCutEffectItem(id: 'gs_fracture', name: 'FRACTURE', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'FRCT'),
  ZapCutEffectItem(id: 'gs_shard', name: 'SHARD', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'SHRD'),
  ZapCutEffectItem(id: 'gs_stripe', name: 'STRIPE', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'STRP'),
  ZapCutEffectItem(id: 'gs_grid', name: 'GRID', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'GRID'),
  ZapCutEffectItem(id: 'gs_ripple', name: 'RIPPLE', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'RPPL'),
  ZapCutEffectItem(id: 'gs_ring', name: 'RING', category: 'Glass', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRetroMatrix, visualTag: 'RING'),

  // 17. Netting
  ZapCutEffectItem(id: 'nt_twill', name: 'TWILL', category: 'Netting', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'TWIL'),
  ZapCutEffectItem(id: 'nt_wave', name: 'WAVE', category: 'Netting', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'WAVE'),
  ZapCutEffectItem(id: 'nt_dot', name: 'DOT', category: 'Netting', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'DOT'),
  ZapCutEffectItem(id: 'nt_arc', name: 'ARC', category: 'Netting', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'ARC'),
  ZapCutEffectItem(id: 'nt_moire', name: 'MOIRE', category: 'Netting', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'MOIR'),
  ZapCutEffectItem(id: 'nt_bandhnu', name: 'BANDHNU', category: 'Netting', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRgbMatrix, visualTag: 'BNDH'),

  // 18. Weather
  ZapCutEffectItem(id: 'wt_rain', name: 'RAIN', category: 'Weather', badgeColor: Color(0xFF00ACC1), colorMatrix: _kNeonMatrix, visualTag: 'RAIN'),
  ZapCutEffectItem(id: 'wt_drip', name: 'DRIP', category: 'Weather', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'DRIP'),
  ZapCutEffectItem(id: 'wt_flashdrip', name: 'FLASHDRIP', category: 'Weather', badgeColor: Color(0xFFD81B60), colorMatrix: _kRgbMatrix, visualTag: 'FLSH'),
  ZapCutEffectItem(id: 'wt_snow', name: 'SNOW', category: 'Weather', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'SNOW'),
  ZapCutEffectItem(id: 'wt_ripple', name: 'RIPPLE', category: 'Weather', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'RPPL'),
  ZapCutEffectItem(id: 'wt_lightning', name: 'LIGHTNING', category: 'Weather', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'LGHT'),
  ZapCutEffectItem(id: 'wt_sunlight', name: 'SUNLIGHT', category: 'Weather', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'SUN'),

  // 19. Stylize
  ZapCutEffectItem(id: 'sz_glow', name: 'GLOW', category: 'Stylize', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'GLOW'),
  ZapCutEffectItem(id: 'sz_dreamy', name: 'DREAMY', category: 'Stylize', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'DRMY'),
  ZapCutEffectItem(id: 'sz_hdr', name: 'HDR', category: 'Stylize', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividMatrix, visualTag: 'HDR'),
  ZapCutEffectItem(id: 'sz_brighten', name: 'BRIGHTEN', category: 'Stylize', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'BRGT'),
  ZapCutEffectItem(id: 'sz_scan', name: 'SCAN', category: 'Stylize', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'SCAN'),
  ZapCutEffectItem(id: 'sz_colorama', name: 'COLORAMA', category: 'Stylize', badgeColor: Color(0xFF00E676), colorMatrix: _kRgbMatrix, visualTag: 'CLRM'),

  // 20. Celebrate
  ZapCutEffectItem(id: 'cb_neon', name: 'NEON', category: 'Celebrate', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'NEON'),
  ZapCutEffectItem(id: 'cb_flash', name: 'FLASH', category: 'Celebrate', badgeColor: Color(0xFFD81B60), colorMatrix: _kVividMatrix, visualTag: 'FLSH'),
  ZapCutEffectItem(id: 'cb_snow', name: 'SNOW', category: 'Celebrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'SNOW'),
  ZapCutEffectItem(id: 'cb_star', name: 'STAR', category: 'Celebrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'STAR'),
  ZapCutEffectItem(id: 'cb_firework', name: 'FIREWORK', category: 'Celebrate', badgeColor: Color(0xFF1565C0), colorMatrix: _kRgbMatrix, visualTag: 'FRWK'),
  ZapCutEffectItem(id: 'cb_interstellar', name: 'INTERSTELLAR', category: 'Celebrate', badgeColor: Color(0xFF00ACC1), colorMatrix: _kNeonMatrix, visualTag: 'INTR'),
  ZapCutEffectItem(id: 'cb_fire', name: 'FIRE', category: 'Celebrate', badgeColor: Color(0xFFFF6D00), colorMatrix: _kRetroMatrix, visualTag: 'FIRE'),

  // 21. Style
  ZapCutEffectItem(id: 'sy_ribbon', name: 'RIBBON', category: 'Style', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbMatrix, visualTag: 'RBBN'),
  ZapCutEffectItem(id: 'sy_bubble', name: 'BUBBLE', category: 'Style', badgeColor: Color(0xFF00ACC1), colorMatrix: _kNeonMatrix, visualTag: 'BBBL'),
  ZapCutEffectItem(id: 'sy_mosaic', name: 'MOSAIC', category: 'Style', badgeColor: Color(0xFF00838F), visualTag: 'MOSC'),
  ZapCutEffectItem(id: 'sy_triangle', name: 'TRIANGLE', category: 'Style', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'TRNG'),
  ZapCutEffectItem(id: 'sy_dot', name: 'DOT', category: 'Style', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroMatrix, visualTag: 'DOT'),
  ZapCutEffectItem(id: 'sy_motion_h', name: 'MOTION H', category: 'Style', badgeColor: Color(0xFF1565C0), visualTag: 'MT-H'),
  ZapCutEffectItem(id: 'sy_motion_v', name: 'MOTION V', category: 'Style', badgeColor: Color(0xFF00838F), visualTag: 'MT-V'),
  ZapCutEffectItem(id: 'sy_motion_z', name: 'MOTION Z', category: 'Style', badgeColor: Color(0xFF00838F), scalePreview: 1.15, visualTag: 'MT-Z'),
  ZapCutEffectItem(id: 'sy_blur', name: 'BLUR', category: 'Style', badgeColor: Color(0xFF00838F), visualTag: 'BLUR'),
  ZapCutEffectItem(id: 'sy_glass', name: 'GLASS', category: 'Style', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonMatrix, visualTag: 'GLSS'),
  ZapCutEffectItem(id: 'sy_depth', name: 'DEPTH', category: 'Style', badgeColor: Color(0xFF00838F), scalePreview: 1.1, visualTag: 'DPTH'),
  ZapCutEffectItem(id: 'sy_tilt_shift', name: 'TILT-SHIFT', category: 'Style', badgeColor: Color(0xFF00ACC1), visualTag: 'TILT'),

  // 22. Distort
  ZapCutEffectItem(id: 'ds_print', name: 'PRINT', category: 'Distort', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'PRNT'),
  ZapCutEffectItem(id: 'ds_comic', name: 'COMIC', category: 'Distort', badgeColor: Color(0xFF00838F), colorMatrix: _kVividMatrix, visualTag: 'COMC'),
  ZapCutEffectItem(id: 'ds_flip', name: 'FLIP', category: 'Distort', badgeColor: Color(0xFF00838F), rotationPreview: -0.08, visualTag: 'FLIP'),
  ZapCutEffectItem(id: 'ds_mirror', name: 'MIRROR', category: 'Distort', badgeColor: Color(0xFF00838F), visualTag: 'MIRR'),
  ZapCutEffectItem(id: 'ds_scan_v', name: 'SCAN V', category: 'Distort', badgeColor: Color(0xFFD81B60), colorMatrix: _kRgbMatrix, visualTag: 'SCNV'),
  ZapCutEffectItem(id: 'ds_scan_h', name: 'SCAN H', category: 'Distort', badgeColor: Color(0xFF1565C0), colorMatrix: _kRgbMatrix, visualTag: 'SCNH'),
  ZapCutEffectItem(id: 'ds_fisheye', name: 'FISHEYE', category: 'Distort', badgeColor: Color(0xFF00ACC1), scalePreview: 1.24, visualTag: 'FISH'),
  ZapCutEffectItem(id: 'ds_swirl', name: 'SWIRL', category: 'Distort', badgeColor: Color(0xFF00838F), rotationPreview: 0.14, visualTag: 'SWRL'),
  ZapCutEffectItem(id: 'ds_wave', name: 'WAVE', category: 'Distort', badgeColor: Color(0xFF1565C0), colorMatrix: _kNeonMatrix, visualTag: 'WAVE'),
];

Widget _buildEffectCardPicture(
  ZapCutEffectItem item,
  ImageProvider? previewImageProvider,
) {
  Widget visual;
  if (previewImageProvider != null) {
    visual = Image(
      image: previewImageProvider,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  } else {
    visual = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF00838F), Color(0xFFD81B60)],
        ),
      ),
      child: Center(
        child: Text(
          item.visualTag,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  if (item.scalePreview != 1.0 || item.rotationPreview != 0.0) {
    visual = Transform.scale(
      scale: item.scalePreview,
      child: Transform.rotate(angle: item.rotationPreview, child: visual),
    );
  }

  if (item.colorMatrix != null) {
    visual = ColorFiltered(
      colorFilter: ColorFilter.matrix(item.colorMatrix!),
      child: visual,
    );
  }

  return ClipRect(child: visual);
}

/// Bottom sheet version of Effect picker
class InShotFilterSheet extends StatefulWidget {
  final ZapCutEffectItem? initialEffect;
  final double initialStrength;
  final ImageProvider? previewImageProvider;
  final void Function(ZapCutEffectItem? effect, double strength) onSelectEffect;
  final void Function(ZapCutEffectItem? effect, double strength) onConfirm;

  const InShotFilterSheet({
    super.key,
    this.initialEffect,
    this.initialStrength = 0.8,
    this.previewImageProvider,
    required this.onSelectEffect,
    required this.onConfirm,
  });

  static Future<void> show({
    required BuildContext context,
    ZapCutEffectItem? initialEffect,
    double initialStrength = 0.8,
    ImageProvider? previewImageProvider,
    required void Function(ZapCutEffectItem? effect, double strength) onSelectEffect,
    required void Function(ZapCutEffectItem? effect, double strength) onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141518),
      isScrollControlled: true,
      builder: (_) => InShotFilterSheet(
        initialEffect: initialEffect,
        initialStrength: initialStrength,
        previewImageProvider: previewImageProvider,
        onSelectEffect: onSelectEffect,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<InShotFilterSheet> createState() => _InShotFilterSheetState();
}

class _InShotFilterSheetState extends State<InShotFilterSheet> {
  late String _selectedCategory;
  ZapCutEffectItem? _selectedEffect;
  late double _strength;

  @override
  void initState() {
    super.initState();
    _selectedEffect = widget.initialEffect;
    _strength = widget.initialStrength;
    _selectedCategory = (_selectedEffect != null &&
            kZapCutEffectCategories.contains(_selectedEffect!.category))
        ? _selectedEffect!.category
        : 'Basic';
  }

  List<ZapCutEffectItem> get _categoryItems =>
      kAllInShotEffects.where((e) => e.category == _selectedCategory).toList();

  @override
  Widget build(BuildContext context) {
    final items = _categoryItems;

    return Container(
      color: const Color(0xFF141518),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 42,
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12, right: 6),
                  child: Text(
                    'Effect',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    itemCount: kZapCutEffectCategories.length,
                    itemBuilder: (context, index) {
                      final cat = kZapCutEffectCategories[index];
                      final active = cat == _selectedCategory;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: active ? Colors.white : Colors.white60,
                              fontWeight:
                                  active ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E676).withOpacity(0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '100% FREE',
                    style: TextStyle(
                      color: Color(0xFF00E676),
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    widget.onConfirm(_selectedEffect, _strength);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 92,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  final isOriginal = _selectedEffect == null;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedEffect = null);
                      widget.onSelectEffect(null, _strength);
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
                          Icon(Icons.not_interested,
                              color: Colors.white, size: 28),
                          SizedBox(height: 6),
                          Text(
                            'ORIGINAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final item = items[index - 1];
                final isSelected = _selectedEffect?.id == item.id;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedEffect = item);
                    widget.onSelectEffect(item, _strength);
                  },
                  child: Container(
                    width: 72,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF00E5FF)
                            : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Column(
                        children: [
                          Expanded(
                            child: _buildEffectCardPicture(
                              item,
                              widget.previewImageProvider,
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            color: item.badgeColor,
                            padding: const EdgeInsets.symmetric(
                                vertical: 3, horizontal: 2),
                            child: Text(
                              item.name,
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
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Row(
              children: [
                const Text(
                  'Effect',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Expanded(
                  child: Slider(
                    value: _strength,
                    min: 0.0,
                    max: 1.0,
                    activeColor: const Color(0xFFFF4081),
                    inactiveColor: Colors.white24,
                    onChanged: (val) {
                      setState(() => _strength = val);
                      widget.onSelectEffect(_selectedEffect, val);
                    },
                  ),
                ),
                Text(
                  '${(_strength * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFFFF4081),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline panel version for editor screen
class ZapCutInlineEffectPanel extends StatefulWidget {
  final ZapCutEffectItem? selectedEffect;
  final double strength;
  final ImageProvider? previewImageProvider;
  final void Function(ZapCutEffectItem? effect, double strength) onChanged;
  final VoidCallback onClose;

  const ZapCutInlineEffectPanel({
    super.key,
    required this.selectedEffect,
    required this.strength,
    this.previewImageProvider,
    required this.onChanged,
    required this.onClose,
  });

  @override
  State<ZapCutInlineEffectPanel> createState() => _ZapCutInlineEffectPanelState();
}

class _ZapCutInlineEffectPanelState extends State<ZapCutInlineEffectPanel> {
  String _selectedCategory = 'Basic';
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    if (widget.selectedEffect != null &&
        kZapCutEffectCategories.contains(widget.selectedEffect!.category)) {
      _selectedCategory = widget.selectedEffect!.category;
    }
  }

  List<ZapCutEffectItem> get _items =>
      kAllInShotEffects.where((e) => e.category == _selectedCategory).toList();

  @override
  Widget build(BuildContext context) {
    final activeName = widget.selectedEffect?.name ?? 'Original';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1E24),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome,
                  color: Color(0xFFEA80FC), size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Effects: $activeName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFEA80FC),
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '100% FREE',
                  style: TextStyle(
                    color: Color(0xFF00E676),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => widget.onChanged(null, widget.strength),
                child: const Text(
                  'Clear',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: widget.onClose,
                child: const Icon(Icons.close, color: Colors.white70, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kZapCutEffectCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = kZapCutEffectCategories[index];
                      final isSelected = cat == _selectedCategory;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedCategory = cat;
                          _isExpanded = true;
                        }),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFE1BEE7)
                                : const Color(0xFF2A2C35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.black87 : Colors.white,
                              fontSize: 12,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2C35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 86,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final isOrig = widget.selectedEffect == null;
                    return GestureDetector(
                      onTap: () => widget.onChanged(null, widget.strength),
                      child: Container(
                        width: 64,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2C35),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isOrig ? Colors.white : Colors.white12,
                            width: isOrig ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.block, color: Colors.white, size: 22),
                            SizedBox(height: 4),
                            Text(
                              'Original',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final item = _items[index - 1];
                  final isSelected = widget.selectedEffect?.id == item.id;
                  return GestureDetector(
                    onTap: () => widget.onChanged(item, widget.strength),
                    child: Container(
                      width: 68,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF00E5FF)
                              : Colors.white12,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Column(
                          children: [
                            Expanded(
                              child: _buildEffectCardPicture(
                                item,
                                widget.previewImageProvider,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              color: item.badgeColor,
                              padding: const EdgeInsets.symmetric(
                                vertical: 2,
                                horizontal: 2,
                              ),
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                'Strength',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Expanded(
                child: Slider(
                  value: widget.strength,
                  min: 0.0,
                  max: 1.0,
                  activeColor: const Color(0xFFCE93D8),
                  inactiveColor: Colors.white24,
                  onChanged: (v) => widget.onChanged(widget.selectedEffect, v),
                ),
              ),
              Text(
                '${(widget.strength * 100).round()}%',
                style: const TextStyle(
                  color: Color(0xFFCE93D8),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
