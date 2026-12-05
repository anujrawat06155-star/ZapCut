import 'package:flutter/material.dart';

enum TextSubTab { keyboard, special, color, font, format }
enum ColorPropertyTab { text, border, shadow, glow, label, opacity }
enum SpecialCategoryTab { special, captions, label, title }

class ZapCutTextStyle {
  final String text;
  final String fontFamily;
  final double fontSize;
  final FontWeight fontWeight;
  final FontStyle fontStyle;
  final TextDecoration decoration;
  final bool uppercase;
  final TextAlign textAlign;
  final double letterSpacing;
  final double height;
  final double bend; // -1.0 to 1.0 curve/bend
  final double opacity;
  final Color textColor;
  final Color borderColor;
  final double borderWidth;
  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;
  final Color glowColor;
  final double glowBlur;
  final Color labelColor;
  final String? specialPreset;
  final Offset position;
  final double scale;
  final double rotation;

  const ZapCutTextStyle({
    this.text = '',
    this.fontFamily = 'Roboto',
    this.fontSize = 32,
    this.fontWeight = FontWeight.w700,
    this.fontStyle = FontStyle.normal,
    this.decoration = TextDecoration.none,
    this.uppercase = false,
    this.textAlign = TextAlign.center,
    this.letterSpacing = 0.0,
    this.height = 1.2,
    this.bend = 0.0,
    this.opacity = 1.0,
    this.textColor = const Color(0xFFFFD600),
    this.borderColor = Colors.black,
    this.borderWidth = 0.0,
    this.shadowColor = Colors.black87,
    this.shadowBlur = 4.0,
    this.shadowOffset = const Offset(1.5, 1.5),
    this.glowColor = Colors.transparent,
    this.glowBlur = 0.0,
    this.labelColor = Colors.transparent,
    this.specialPreset,
    this.position = const Offset(110, 140),
    this.scale = 1.0,
    this.rotation = 0.0,
  });

  ZapCutTextStyle copyWith({
    String? text,
    String? fontFamily,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    TextDecoration? decoration,
    bool? uppercase,
    TextAlign? textAlign,
    double? letterSpacing,
    double? height,
    double? bend,
    double? opacity,
    Color? textColor,
    Color? borderColor,
    double? borderWidth,
    Color? shadowColor,
    double? shadowBlur,
    Offset? shadowOffset,
    Color? glowColor,
    double? glowBlur,
    Color? labelColor,
    String? specialPreset,
    bool clearSpecialPreset = false,
    Offset? position,
    double? scale,
    double? rotation,
  }) {
    return ZapCutTextStyle(
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      decoration: decoration ?? this.decoration,
      uppercase: uppercase ?? this.uppercase,
      textAlign: textAlign ?? this.textAlign,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      height: height ?? this.height,
      bend: bend ?? this.bend,
      opacity: opacity ?? this.opacity,
      textColor: textColor ?? this.textColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      glowColor: glowColor ?? this.glowColor,
      glowBlur: glowBlur ?? this.glowBlur,
      labelColor: labelColor ?? this.labelColor,
      specialPreset: clearSpecialPreset ? null : (specialPreset ?? this.specialPreset),
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
    );
  }
}

class InShotTextSheet extends StatefulWidget {
  final ZapCutTextStyle initialStyle;
  final ValueChanged<ZapCutTextStyle> onChanged;
  final ValueChanged<ZapCutTextStyle> onDone;

  const InShotTextSheet({
    super.key,
    required this.initialStyle,
    required this.onChanged,
    required this.onDone,
  });

  @override
  State<InShotTextSheet> createState() => _InShotTextSheetState();
}

class _InShotTextSheetState extends State<InShotTextSheet> {
  late ZapCutTextStyle _style;
  late TextEditingController _textController;
  final TextEditingController _specialSearchController = TextEditingController();

  TextSubTab _activeTab = TextSubTab.keyboard;
  ColorPropertyTab _colorTab = ColorPropertyTab.text;
  SpecialCategoryTab _specialCategoryTab = SpecialCategoryTab.special;
  String _specialSearch = '';
  bool _showBendPanel = false;

  // Video mein dikhe fonts + popular display/body fonts
  final List<String> _fonts = const [
    'Roboto',
    'MOLOT',
    'Rowdies',
    'BEBASNEUE_BOLD',
    'CREEPSTER',
    'Lobster',
    'ZenDots',
    'Bagel Fat One',
    'PERMANENTMARKER',
    'BEBAS',
    'Aileron',
    'CaviarDreams',
    'Aleo',
    'AmaticSC',
    'Daniel',
    'PUSAB',
    'BLACKOUT-2AM',
    'BLACKOUT-MIDNIGHT',
  ];

  // Video mein dikhe Special presets + captions/labels
  final List<String> _specialPresets = const [
    'None',
    'BLUR',
    'GOLDEN TIME',
    'CARTOON',
    'RIBBED GLASS',
    'RAINBOW',
    'The End',
    'REFLECTION',
    'GHOSTED',
    'NEON LIGHTS',
    'Printing',
    'MAGNIFIER',
    'Glitch',
    'Colorful',
    'NO SIGNAL',
    'BREAKING NEWS',
    'ERROR',
    'Dancing Curve',
    'Doodle',
    'Clouds',
    'Scrolling',
    'GRUNGY',
    'Golden',
    'Pink Glitter',
  ];

  final List<Color> _paletteColors = const [
    Colors.white,
    Color(0xFFE0E0E0),
    Color(0xFF9E9E9E),
    Color(0xFF424242),
    Colors.black,
    Color(0xFFFF1744),
    Color(0xFFFF5252),
    Color(0xFFFF6D00),
    Color(0xFFFFAB00),
    Color(0xFFFFD600),
    Color(0xFFC6FF00),
    Color(0xFF00E676),
    Color(0xFF00E5FF),
    Color(0xFF2979FF),
    Color(0xFF651FFF),
    Color(0xFFD500F9),
    Color(0xFFFF4081),
    Color(0xFF8D6E63),
  ];

  @override
  void initState() {
    super.initState();
    _style = widget.initialStyle;
    _textController = TextEditingController(text: _style.text);
  }

  void _emit(ZapCutTextStyle updated) {
    setState(() => _style = updated);
    widget.onChanged(updated);
  }

  void _resetAll() {
    const fresh = ZapCutTextStyle();
    _textController.text = fresh.text;
    _showBendPanel = false;
    _emit(fresh);
  }

  void _applyColorToActiveProperty(Color c) {
    switch (_colorTab) {
      case ColorPropertyTab.text:
        _emit(_style.copyWith(textColor: c));
        break;
      case ColorPropertyTab.border:
        _emit(_style.copyWith(borderColor: c, borderWidth: _style.borderWidth == 0 ? 2.0 : _style.borderWidth));
        break;
      case ColorPropertyTab.shadow:
        _emit(_style.copyWith(shadowColor: c));
        break;
      case ColorPropertyTab.glow:
        _emit(_style.copyWith(glowColor: c, glowBlur: _style.glowBlur == 0 ? 12.0 : _style.glowBlur));
        break;
      case ColorPropertyTab.label:
        _emit(_style.copyWith(labelColor: c));
        break;
      case ColorPropertyTab.opacity:
        _emit(_style.copyWith(textColor: c));
        break;
    }
  }

  List<String> get _filteredSpecials {
    return _specialPresets.where((item) {
      if (_specialSearch.trim().isEmpty) return true;
      return item.toLowerCase().contains(_specialSearch.toLowerCase());
    }).toList();
  }

  Widget _buildTopToolBar() {
    return Container(
      color: const Color(0xFF141518),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
          _TopIconButton(
            icon: Icons.keyboard,
            active: _activeTab == TextSubTab.keyboard,
            onTap: () => setState(() => _activeTab = TextSubTab.keyboard),
          ),
          _TopIconButton(
            icon: Icons.auto_awesome,
            active: _activeTab == TextSubTab.special,
            accentColor: const Color(0xFFFF6D00),
            onTap: () => setState(() => _activeTab = TextSubTab.special),
          ),
          _TopIconButton(
            icon: Icons.palette,
            active: _activeTab == TextSubTab.color,
            onTap: () => setState(() => _activeTab = TextSubTab.color),
          ),
          _TopIconButton(
            icon: Icons.font_download,
            active: _activeTab == TextSubTab.font,
            onTap: () => setState(() => _activeTab = TextSubTab.font),
          ),
          _TopIconButton(
            icon: Icons.format_align_left,
            active: _activeTab == TextSubTab.format,
            onTap: () => setState(() => _activeTab = TextSubTab.format),
          ),
          const Spacer(),
          IconButton(
            onPressed: _resetAll,
            tooltip: 'Reset',
            icon: const Icon(Icons.refresh, color: Colors.white70),
          ),
          IconButton(
            onPressed: () {
              widget.onDone(_style);
              Navigator.pop(context);
            },
            tooltip: 'Done',
            icon: const Icon(Icons.check, color: Color(0xFFFFD600)),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboardBody() {
    return Container(
      color: const Color(0xFF1C1D22),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            controller: _textController,
            autofocus: true,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Yahan text likhein...',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF282A30),
              suffixIcon: _textController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.white54),
                      onPressed: () {
                        _textController.clear();
                        _emit(_style.copyWith(text: ''));
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) => _emit(_style.copyWith(text: val)),
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tip: Style, Font, Color aur Bend ke liye upar ke icons tap karein.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialBody() {
    final items = _filteredSpecials;
    return Container(
      color: const Color(0xFF1C1D22),
      child: Column(
        children: [
          // SPECIAL / CAPTIONS / LABEL / TITLE row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(width: 14),
                for (final entry in const [
                  (SpecialCategoryTab.special, 'SPECIAL'),
                  (SpecialCategoryTab.captions, 'CAPTIONS'),
                  (SpecialCategoryTab.label, 'LABEL'),
                  (SpecialCategoryTab.title, 'TITLE'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: GestureDetector(
                      onTap: () => setState(() => _specialCategoryTab = entry.$1),
                      child: Text(
                        entry.$2,
                        style: TextStyle(
                          color: _specialCategoryTab == entry.$1 ? Colors.white : Colors.white54,
                          fontWeight: _specialCategoryTab == entry.$1 ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Search box inside Special
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: SizedBox(
              height: 34,
              child: TextField(
                controller: _specialSearchController,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search style (Blur, Neon, Glitch, Golden)...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                  prefixIcon: const Icon(Icons.search, size: 16, color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF282A30),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _specialSearch = v),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.9,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final preset = items[index];
                final isNone = preset == 'None';
                final selected = isNone ? _style.specialPreset == null : _style.specialPreset == preset;
                return GestureDetector(
                  onTap: () {
                    if (isNone) {
                      _emit(_style.copyWith(clearSpecialPreset: true));
                    } else {
                      _emit(_style.copyWith(specialPreset: preset));
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF282A30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? Colors.white : Colors.white12,
                        width: selected ? 1.8 : 1.0,
                      ),
                    ),
                    child: isNone
                        ? const Icon(Icons.block, color: Colors.white70)
                        : Text(
                            preset,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorBody() {
    return Container(
      color: const Color(0xFF1C1D22),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // TEXT | BORDER | SHADOW | GLOW | LABEL | OPACITY
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final t in const [
                  (ColorPropertyTab.text, 'TEXT'),
                  (ColorPropertyTab.border, 'BORDER'),
                  (ColorPropertyTab.shadow, 'SHADOW'),
                  (ColorPropertyTab.glow, 'GLOW'),
                  (ColorPropertyTab.label, 'LABEL'),
                  (ColorPropertyTab.opacity, 'OPACITY'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () => setState(() => _colorTab = t.$1),
                      child: Text(
                        t.$2,
                        style: TextStyle(
                          color: _colorTab == t.$1 ? Colors.white : Colors.white54,
                          fontWeight: _colorTab == t.$1 ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_colorTab == ColorPropertyTab.opacity)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Opacity', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _style.opacity,
                      min: 0.05,
                      max: 1.0,
                      onChanged: (v) => _emit(_style.copyWith(opacity: v)),
                    ),
                  ),
                  Text('${(_style.opacity * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
            )
          else
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: _paletteColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = _paletteColors[i];
                  return GestureDetector(
                    onTap: () => _applyColorToActiveProperty(c),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white24),
                      ),
                    ),
                  );
                },
              ),
            ),
          if (_colorTab == ColorPropertyTab.border)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Border', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _style.borderWidth,
                      min: 0,
                      max: 6,
                      onChanged: (v) => _emit(_style.copyWith(borderWidth: v)),
                    ),
                  ),
                ],
              ),
            ),
          if (_colorTab == ColorPropertyTab.glow)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Glow', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _style.glowBlur,
                      min: 0,
                      max: 24,
                      onChanged: (v) => _emit(_style.copyWith(glowBlur: v)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFontBody() {
    return Container(
      color: const Color(0xFF1C1D22),
      child: ListView.builder(
        itemCount: _fonts.length,
        itemBuilder: (context, index) {
          final font = _fonts[index];
          final selected = _style.fontFamily == font;
          return ListTile(
            dense: true,
            title: Text(
              font == 'Roboto' ? 'Roboto-Medium (Default)' : font,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? const Color(0xFF00E5FF) : Colors.white,
                fontFamily: font,
                fontSize: 18,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            onTap: () => _emit(_style.copyWith(fontFamily: font)),
          );
        },
      ),
    );
  }

  Widget _buildFormatBody() {
    if (_showBendPanel) {
      return Container(
        color: const Color(0xFF1C1D22),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showBendPanel = false),
                  icon: const Icon(Icons.arrow_back, color: Colors.white70, size: 18),
                  label: const Text('Back', style: TextStyle(color: Colors.white70)),
                ),
                const Text('Text Bend', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => _emit(_style.copyWith(bend: 0.0)),
                  child: const Text('Reset', style: TextStyle(color: Color(0xFFFFD600))),
                ),
              ],
            ),
            Row(
              children: [
                const Text('Curve', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: _style.bend,
                    min: -1.0,
                    max: 1.0,
                    onChanged: (v) => _emit(_style.copyWith(bend: v)),
                  ),
                ),
                Text(
                  '${(_style.bend * 100).round()}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFF1C1D22),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Letter spacing (Tr)
            Row(
              children: [
                const SizedBox(width: 28, child: Text('Tr', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                Expanded(
                  child: Slider(
                    value: _style.letterSpacing,
                    min: -2,
                    max: 16,
                    onChanged: (v) => _emit(_style.copyWith(letterSpacing: v)),
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: Text(_style.letterSpacing.round().toString(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ],
            ),
            // Line height
            Row(
              children: [
                const SizedBox(width: 28, child: Icon(Icons.format_line_spacing, color: Colors.white, size: 18)),
                Expanded(
                  child: Slider(
                    value: _style.height,
                    min: 0.8,
                    max: 2.2,
                    onChanged: (v) => _emit(_style.copyWith(height: v)),
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: Text(_style.height.toStringAsFixed(1), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ],
            ),
            // Alignment, Bold, Italic, Underline, Uppercase, Bend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: Icon(
                    _style.textAlign == TextAlign.center
                        ? Icons.format_align_center
                        : _style.textAlign == TextAlign.right
                            ? Icons.format_align_right
                            : Icons.format_align_left,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    final next = _style.textAlign == TextAlign.left
                        ? TextAlign.center
                        : _style.textAlign == TextAlign.center
                            ? TextAlign.right
                            : TextAlign.left;
                    _emit(_style.copyWith(textAlign: next));
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_bold,
                    color: _style.fontWeight == FontWeight.bold ? const Color(0xFFFFD600) : Colors.white70,
                  ),
                  onPressed: () => _emit(
                    _style.copyWith(
                      fontWeight: _style.fontWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_italic,
                    color: _style.fontStyle == FontStyle.italic ? const Color(0xFFFFD600) : Colors.white70,
                  ),
                  onPressed: () => _emit(
                    _style.copyWith(
                      fontStyle: _style.fontStyle == FontStyle.italic ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_underline,
                    color: _style.decoration == TextDecoration.underline ? const Color(0xFFFFD600) : Colors.white70,
                  ),
                  onPressed: () => _emit(
                    _style.copyWith(
                      decoration: _style.decoration == TextDecoration.underline ? TextDecoration.none : TextDecoration.underline,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _emit(_style.copyWith(uppercase: !_style.uppercase)),
                  child: Text(
                    'AA',
                    style: TextStyle(
                      color: _style.uppercase ? const Color(0xFFFFD600) : Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _showBendPanel = true),
                  child: const Text('Bend', style: TextStyle(color: Color(0xFF00E5FF))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _specialSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_activeTab) {
      case TextSubTab.keyboard:
        body = _buildKeyboardBody();
        break;
      case TextSubTab.special:
        body = _buildSpecialBody();
        break;
      case TextSubTab.color:
        body = _buildColorBody();
        break;
      case TextSubTab.font:
        body = _buildFontBody();
        break;
      case TextSubTab.format:
        body = _buildFormatBody();
        break;
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.46,
      color: const Color(0xFF1C1D22),
      child: Column(
        children: [
          _buildTopToolBar(),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color accentColor;

  const _TopIconButton({
    required this.icon,
    required this.active,
    required this.onTap,
    this.accentColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: active ? Colors.white.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? accentColor : Colors.white70,
        ),
      ),
    );
  }
}
