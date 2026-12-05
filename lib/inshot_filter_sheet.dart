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
    this.badgeColor = const Color(0xFF00BCD4),
    this.colorMatrix,
    this.scalePreview = 1.0,
    this.rotationPreview = 0.0,
    this.visualTag = 'FX',
  });
}

/// Fast & clear ColorMatrices for instant visual filter/effect preview
const List<double> _kBwMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0,      0,      0,      1, 0,
];

const List<double> _kRgbShiftMatrix = <double>[
  1.35, 0.0,  0.2,  0, 0,
  0.0,  0.85, 0.15, 0, 0,
  0.25, 0.0,  1.4,  0, 0,
  0,    0,    0,    1, 0,
];

const List<double> _kRetroWarmMatrix = <double>[
  1.25, 0.15, 0.0,  0, 10,
  0.05, 1.05, 0.05, 0, 5,
  0.0,  0.05, 0.75, 0, 0,
  0,    0,    0,    1, 0,
];

const List<double> _kVividPopMatrix = <double>[
  1.3,  0.1,  0.0,  0, 8,
  0.0,  1.3,  0.1,  0, 8,
  0.1,  0.0,  1.3,  0, 8,
  0,    0,    0,    1, 0,
];

const List<double> _kNeonCoolMatrix = <double>[
  0.8,  0.1,  0.4,  0, 10,
  0.1,  1.1,  0.3,  0, 5,
  0.3,  0.2,  1.45, 0, 15,
  0,    0,    0,    1, 0,
];

const List<ZapCutEffectItem> kFreeZapCutEffects = [
  // Basic
  ZapCutEffectItem(id: 'b_slow_zoom', name: 'SLOW ZOOM', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 1.12, visualTag: 'ZOOM+'),
  ZapCutEffectItem(id: 'b_jump_zoom', name: 'JUMP ZOOM', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 1.24, visualTag: 'POP'),
  ZapCutEffectItem(id: 'b_zoom_out', name: 'ZOOM OUT', category: 'Basic', badgeColor: Color(0xFF00ACC1), scalePreview: 0.88, visualTag: 'WIDE'),

  // Glitch
  ZapCutEffectItem(id: 'g_treble', name: 'TREBLE', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbShiftMatrix, visualTag: 'RGB'),
  ZapCutEffectItem(id: 'g_thrill', name: 'THRILL', category: 'Glitch', badgeColor: Color(0xFF00838F), scalePreview: 1.15, colorMatrix: _kVividPopMatrix, visualTag: 'PULSE'),
  ZapCutEffectItem(id: 'g_roll', name: 'ROLL', category: 'Glitch', badgeColor: Color(0xFF00838F), rotationPreview: 0.08, visualTag: 'ROLL'),
  ZapCutEffectItem(id: 'g_glitch', name: 'GLITCH', category: 'Glitch', badgeColor: Color(0xFF00E676), colorMatrix: _kRgbShiftMatrix, visualTag: 'GLITCH'),
  ZapCutEffectItem(id: 'g_noise', name: 'NOISE', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'GRAIN'),
  ZapCutEffectItem(id: 'g_tv', name: 'TV', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonCoolMatrix, visualTag: 'CRT'),
  ZapCutEffectItem(id: 'g_rgb', name: 'RGB', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbShiftMatrix, visualTag: 'SPLIT'),
  ZapCutEffectItem(id: 'g_ghost', name: 'GHOST', category: 'Glitch', badgeColor: Color(0xFFD81B60), colorMatrix: _kNeonCoolMatrix, visualTag: 'ECHO'),
  ZapCutEffectItem(id: 'g_jpeg', name: 'JPEG', category: 'Glitch', badgeColor: Color(0xFF00838F), colorMatrix: _kVividPopMatrix, visualTag: 'COMP'),

  // Vibrate
  ZapCutEffectItem(id: 'v_strobe', name: 'STROBE', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividPopMatrix, visualTag: 'FLASH'),
  ZapCutEffectItem(id: 'v_flash', name: 'FLASH', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kVividPopMatrix, visualTag: 'LIGHT'),
  ZapCutEffectItem(id: 'v_flow', name: 'FLOW', category: 'Vibrate', badgeColor: Color(0xFF00ACC1), scalePreview: 1.1, visualTag: 'FLOW'),
  ZapCutEffectItem(id: 'v_flicker', name: 'FLICKER', category: 'Vibrate', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroWarmMatrix, visualTag: 'FLICK'),
  ZapCutEffectItem(id: 'v_flip', name: 'FLIP', category: 'Vibrate', badgeColor: Color(0xFF00838F), rotationPreview: -0.06, visualTag: 'FLIP'),
  ZapCutEffectItem(id: 'v_multi', name: 'MULTI', category: 'Vibrate', badgeColor: Color(0xFF00838F), scalePreview: 0.92, visualTag: 'MULTI'),
  ZapCutEffectItem(id: 'v_leap', name: 'LEAP', category: 'Vibrate', badgeColor: Color(0xFF00838F), scalePreview: 1.18, visualTag: 'LEAP'),

  // Shake
  ZapCutEffectItem(id: 'sh_node', name: 'NODE', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.08, visualTag: 'NODE'),
  ZapCutEffectItem(id: 'sh_whirl', name: 'WHIRL', category: 'Shake', badgeColor: Color(0xFF00838F), rotationPreview: 0.1, visualTag: 'SPIN'),
  ZapCutEffectItem(id: 'sh_left', name: 'LEFT', category: 'Shake', badgeColor: Color(0xFF00ACC1), rotationPreview: -0.05, visualTag: 'LEFT'),
  ZapCutEffectItem(id: 'sh_flutter', name: 'FLUTTER', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.12, visualTag: 'FLUT'),
  ZapCutEffectItem(id: 'sh_bass', name: 'BASS', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.2, visualTag: 'BASS'),
  ZapCutEffectItem(id: 'sh_shake', name: 'SHAKE', category: 'Shake', badgeColor: Color(0xFF00ACC1), rotationPreview: 0.05, visualTag: 'SHAKE'),
  ZapCutEffectItem(id: 'sh_cam', name: 'CAM SHAKE', category: 'Shake', badgeColor: Color(0xFF00838F), scalePreview: 1.14, visualTag: 'CAM'),

  // Twist
  ZapCutEffectItem(id: 't_warp', name: 'WARP', category: 'Twist', badgeColor: Color(0xFF00838F), scalePreview: 1.16, visualTag: 'WARP'),
  ZapCutEffectItem(id: 't_soul', name: 'SOUL', category: 'Twist', badgeColor: Color(0xFF1E88E5), colorMatrix: _kNeonCoolMatrix, visualTag: 'SOUL'),
  ZapCutEffectItem(id: 't_choppy', name: 'CHOPPY', category: 'Twist', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbShiftMatrix, visualTag: 'CHOP'),
  ZapCutEffectItem(id: 't_elastic', name: 'ELASTIC', category: 'Twist', badgeColor: Color(0xFF00ACC1), scalePreview: 1.2, visualTag: 'BOING'),
  ZapCutEffectItem(id: 't_sway', name: 'SWAY', category: 'Twist', badgeColor: Color(0xFF00838F), rotationPreview: 0.07, visualTag: 'SWAY'),
  ZapCutEffectItem(id: 't_circle', name: 'CIRCLE', category: 'Twist', badgeColor: Color(0xFF1E88E5), scalePreview: 1.1, visualTag: 'CIRC'),
  ZapCutEffectItem(id: 't_raindrop', name: 'RAINDROP', category: 'Twist', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonCoolMatrix, visualTag: 'DROP'),

  // Fade & Film & Blur
  ZapCutEffectItem(id: 'f_white', name: 'WHITE', category: 'Fade', badgeColor: Color(0xFF455A64), colorMatrix: _kVividPopMatrix, visualTag: 'WHT'),
  ZapCutEffectItem(id: 'f_black', name: 'BLACK', category: 'Fade', badgeColor: Color(0xFF00838F), colorMatrix: _kBwMatrix, visualTag: 'BLK'),
  ZapCutEffectItem(id: 'f_blur', name: 'BLUR', category: 'Fade', badgeColor: Color(0xFF00ACC1), visualTag: 'BLUR'),
  ZapCutEffectItem(id: 'f_glass', name: 'GLASS', category: 'Fade', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonCoolMatrix, visualTag: 'GLS'),
  ZapCutEffectItem(id: 'f_mosaic', name: 'MOSAIC', category: 'Fade', badgeColor: Color(0xFF00838F), visualTag: 'PIX'),
  ZapCutEffectItem(id: 'fl_bw', name: 'B&W', category: 'Film', badgeColor: Color(0xFF00ACC1), colorMatrix: _kBwMatrix, visualTag: 'MONO'),
  ZapCutEffectItem(id: 'bl_bass', name: 'BASS', category: 'Blur', badgeColor: Color(0xFF00838F), scalePreview: 1.15, visualTag: 'BLUR+'),
  ZapCutEffectItem(id: 'bl_diamond', name: 'DIAMOND', category: 'Blur', badgeColor: Color(0xFF00ACC1), rotationPreview: 0.05, visualTag: 'DMND'),

  // Beats, Analog, Split, Retro, Lens, Bling, Glass, Weather, Stylize, Celebrate, Style, Distort
  ZapCutEffectItem(id: 'bt_zoom', name: 'ZOOM', category: 'Beats', badgeColor: Color(0xFF00ACC1), scalePreview: 1.22, visualTag: 'BEAT'),
  ZapCutEffectItem(id: 'bt_soul', name: 'SOUL', category: 'Beats', badgeColor: Color(0xFF1E88E5), colorMatrix: _kRetroWarmMatrix, visualTag: 'SOUL'),
  ZapCutEffectItem(id: 'bt_rgb', name: 'RGB', category: 'Beats', badgeColor: Color(0xFF00838F), colorMatrix: _kRgbShiftMatrix, visualTag: 'RGB'),
  ZapCutEffectItem(id: 'an_date', name: 'DATE', category: 'Analog', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroWarmMatrix, visualTag: '98'),
  ZapCutEffectItem(id: 'an_super8', name: 'SUPER 8', category: 'Analog', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRetroWarmMatrix, visualTag: 'S8'),
  ZapCutEffectItem(id: 'sp_two', name: 'TWO', category: 'Split', badgeColor: Color(0xFF1E88E5), visualTag: '2X'),
  ZapCutEffectItem(id: 'sp_four', name: 'FOUR', category: 'Split', badgeColor: Color(0xFF00838F), visualTag: '4X'),
  ZapCutEffectItem(id: 'sp_kaleido', name: 'KALEIDO', category: 'Split', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividPopMatrix, visualTag: 'KAL'),
  ZapCutEffectItem(id: 'rt_bw', name: 'BW', category: 'Retro', badgeColor: Color(0xFF1E88E5), colorMatrix: _kBwMatrix, visualTag: 'B&W'),
  ZapCutEffectItem(id: 'rt_vhs', name: 'VHS', category: 'Retro', badgeColor: Color(0xFF00ACC1), colorMatrix: _kRgbShiftMatrix, visualTag: 'VHS'),
  ZapCutEffectItem(id: 'ln_convex', name: 'CONVEX', category: 'Lens', badgeColor: Color(0xFF00838F), scalePreview: 1.2, visualTag: 'LENS'),
  ZapCutEffectItem(id: 'blg_spark', name: 'SPARK', category: 'Bling', badgeColor: Color(0xFF00838F), colorMatrix: _kVividPopMatrix, visualTag: 'SPARK'),
  ZapCutEffectItem(id: 'gl_shatter', name: 'SHATTER', category: 'Glass', badgeColor: Color(0xFF1E88E5), colorMatrix: _kNeonCoolMatrix, visualTag: 'SHAT'),
  ZapCutEffectItem(id: 'gl_ripple', name: 'RIPPLE', category: 'Glass', badgeColor: Color(0xFF00838F), colorMatrix: _kRetroWarmMatrix, visualTag: 'WAVE'),
  ZapCutEffectItem(id: 'w_rain', name: 'RAIN', category: 'Weather', badgeColor: Color(0xFF00ACC1), colorMatrix: _kNeonCoolMatrix, visualTag: 'RAIN'),
  ZapCutEffectItem(id: 'w_snow', name: 'SNOW', category: 'Weather', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividPopMatrix, visualTag: 'SNOW'),
  ZapCutEffectItem(id: 'st_hdr', name: 'HDR', category: 'Stylize', badgeColor: Color(0xFF00ACC1), colorMatrix: _kVividPopMatrix, visualTag: 'HDR'),
  ZapCutEffectItem(id: 'st_colorama', name: 'COLORAMA', category: 'Stylize', badgeColor: Color(0xFF00E676), colorMatrix: _kRgbShiftMatrix, visualTag: 'POP'),
  ZapCutEffectItem(id: 'cb_neon', name: 'NEON', category: 'Celebrate', badgeColor: Color(0xFF00838F), colorMatrix: _kNeonCoolMatrix, visualTag: 'NEON'),
  ZapCutEffectItem(id: 'cb_fire', name: 'FIRE', category: 'Celebrate', badgeColor: Color(0xFFFF6D00), colorMatrix: _kRetroWarmMatrix, visualTag: 'FIRE'),
  ZapCutEffectItem(id: 'sy_mosaic', name: 'MOSAIC', category: 'Style', badgeColor: Color(0xFF00838F), visualTag: 'MOS'),
  ZapCutEffectItem(id: 'sy_motion_h', name: 'MOTION H', category: 'Style', badgeColor: Color(0xFF1E88E5), visualTag: 'M-H'),
  ZapCutEffectItem(id: 'ds_fisheye', name: 'FISHEYE', category: 'Distort', badgeColor: Color(0xFF00ACC1), scalePreview: 1.24, visualTag: 'FISH'),
  ZapCutEffectItem(id: 'ds_swirl', name: 'SWIRL', category: 'Distort', badgeColor: Color(0xFF00838F), rotationPreview: 0.12, visualTag: 'SWRL'),
  ZapCutEffectItem(id: 'ds_wave', name: 'WAVE', category: 'Distort', badgeColor: Color(0xFF1E88E5), colorMatrix: _kNeonCoolMatrix, visualTag: 'WAVE'),
];

class InShotFilterSheet extends StatefulWidget {
  final ZapCutEffectItem? initialEffect;
  final ImageProvider? previewImageProvider;
  final ValueChanged<ZapCutEffectItem?> onSelectEffect;
  final ValueChanged<ZapCutEffectItem?> onConfirm;

  const InShotFilterSheet({
    super.key,
    this.initialEffect,
    this.previewImageProvider,
    required this.onSelectEffect,
    required this.onConfirm,
  });

  @override
  State<InShotFilterSheet> createState() => _InShotFilterSheetState();
}

class _InShotFilterSheetState extends State<InShotFilterSheet> {
  final List<String> _categories = const [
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
    'Lens',
    'Bling',
    'Glass',
    'Weather',
    'Stylize',
    'Celebrate',
    'Style',
    'Distort',
  ];

  String _selectedCategory = 'Basic';
  ZapCutEffectItem? _selectedEffect;

  @override
  void initState() {
    super.initState();
    _selectedEffect = widget.initialEffect;
    if (_selectedEffect != null && _categories.contains(_selectedEffect!.category)) {
      _selectedCategory = _selectedEffect!.category;
    }
  }

  List<ZapCutEffectItem> get _categoryItems {
    return kFreeZapCutEffects
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  Widget _buildSamplePicture({
    List<double>? matrix,
    double scale = 1.0,
    double rotation = 0.0,
    String tag = '',
  }) {
    Widget visual;
    if (widget.previewImageProvider != null) {
      visual = Image(
        image: widget.previewImageProvider!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else {
      // Fast, crisp built-in picture card so previews never look blank even before video frame loads
      visual = Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF283593),
              Color(0xFF00838F),
              Color(0xFFD81B60),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.portrait, color: Colors.white, size: 28),
              if (tag.isNotEmpty)
                Text(
                  tag,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (scale != 1.0 || rotation != 0.0) {
      visual = Transform.scale(
        scale: scale,
        child: Transform.rotate(angle: rotation, child: visual),
      );
    }

    if (matrix != null) {
      visual = ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: visual,
      );
    }

    return ClipRect(child: visual);
  }

  Widget _buildOriginalCard() {
    final isOriginal = _selectedEffect == null;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedEffect = null);
        widget.onSelectEffect(null);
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

  Widget _buildEffectPictureCard(ZapCutEffectItem item) {
    final isSelected = _selectedEffect?.id == item.id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedEffect = item);
        widget.onSelectEffect(item);
      },
      child: Container(
        width: 72,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Column(
            children: [
              Expanded(
                child: _buildSamplePicture(
                  matrix: item.colorMatrix,
                  scale: item.scalePreview,
                  rotation: item.rotationPreview,
                  tag: item.visualTag,
                ),
              ),
              Container(
                width: double.infinity,
                color: item.badgeColor,
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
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
  }

  @override
  Widget build(BuildContext context) {
    final items = _categoryItems;

    return Container(
      color: const Color(0xFF141518),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Category tabs bar (Basic, Glitch, Vibrate, Shake, Twist, ...)
          SizedBox(
            height: 42,
            child: Row(
              children: [
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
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
                              fontWeight: active ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'FREE',
                    style: TextStyle(
                      color: Color(0xFF00E676),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    widget.onConfirm(_selectedEffect);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Picture preview strip (ORIGINAL + category picture cards)
          SizedBox(
            height: 92,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return _buildOriginalCard();
                return _buildEffectPictureCard(items[index - 1]);
              },
            ),
          ),

          const SizedBox(height: 8),

          // Active effect timeline bar preview
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF22242A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _selectedEffect?.badgeColor ?? const Color(0xFF3949AB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _selectedEffect?.name ?? 'ORIGINAL',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedEffect == null
                        ? 'No effect applied • 100% Free'
                        : '${_selectedEffect!.category} • Ready (100% Free)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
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
