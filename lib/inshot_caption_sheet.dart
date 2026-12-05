import 'package:flutter/material.dart';

enum CaptionAudioSource { video, record }

class CaptionTemplateStyle {
  final String id;
  final String name;
  final Color textColor;
  final Color? boxColor;
  final Gradient? boxGradient;
  final double borderRadius;
  final List<Shadow> shadows;
  final bool isMonospace;

  const CaptionTemplateStyle({
    required this.id,
    required this.name,
    this.textColor = Colors.white,
    this.boxColor,
    this.boxGradient,
    this.borderRadius = 6,
    this.shadows = const [],
    this.isMonospace = false,
  });
}

class ZapCutCaptionConfig {
  final CaptionAudioSource audioSource;
  final String language;
  final bool bilingual;
  final String? secondaryLanguage;
  final String templateId;
  final bool removeExisting;
  final int selectedClipCount;
  final int totalClipCount;

  const ZapCutCaptionConfig({
    this.audioSource = CaptionAudioSource.video,
    this.language = 'Auto-detect',
    this.bilingual = false,
    this.secondaryLanguage = 'English',
    this.templateId = 'shadow',
    this.removeExisting = false,
    this.selectedClipCount = 1,
    this.totalClipCount = 1,
  });

  ZapCutCaptionConfig copyWith({
    CaptionAudioSource? audioSource,
    String? language,
    bool? bilingual,
    String? secondaryLanguage,
    String? templateId,
    bool? removeExisting,
    int? selectedClipCount,
    int? totalClipCount,
  }) {
    return ZapCutCaptionConfig(
      audioSource: audioSource ?? this.audioSource,
      language: language ?? this.language,
      bilingual: bilingual ?? this.bilingual,
      secondaryLanguage: secondaryLanguage ?? this.secondaryLanguage,
      templateId: templateId ?? this.templateId,
      removeExisting: removeExisting ?? this.removeExisting,
      selectedClipCount: selectedClipCount ?? this.selectedClipCount,
      totalClipCount: totalClipCount ?? this.totalClipCount,
    );
  }
}

/// Sabhi templates ZapCut mein 100% FREE hain (koi lock / paid tag nahi)
const List<CaptionTemplateStyle> kFreeCaptionTemplates = [
  CaptionTemplateStyle(
    id: 'shadow',
    name: 'Shadow',
    textColor: Colors.white,
    shadows: [Shadow(color: Colors.black, blurRadius: 6, offset: Offset(1.5, 1.5))],
  ),
  CaptionTemplateStyle(
    id: 'classic',
    name: 'Classic',
    textColor: Colors.white,
    boxColor: Color(0xCC000000),
    borderRadius: 4,
  ),
  CaptionTemplateStyle(
    id: 'light_yellow',
    name: 'Light yellow',
    textColor: Colors.black,
    boxColor: Color(0xFFFFEB3B),
    borderRadius: 6,
  ),
  CaptionTemplateStyle(
    id: 'chalky',
    name: 'Chalky',
    textColor: Color(0xFFFFF8E1),
    boxColor: Color(0x99263238),
    borderRadius: 10,
    shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
  ),
  CaptionTemplateStyle(
    id: 'trans_paper',
    name: 'Trans paper',
    textColor: Colors.white,
    boxColor: Color(0x55FFFFFF),
    borderRadius: 8,
  ),
  CaptionTemplateStyle(
    id: 'unique',
    name: 'Unique',
    textColor: Colors.white,
    boxColor: Color(0xFF1E88E5),
    borderRadius: 12,
  ),
  CaptionTemplateStyle(
    id: 'purple_blue',
    name: 'PURPLE BLUE',
    textColor: Colors.white,
    boxGradient: LinearGradient(
      colors: [Color(0xFF7B1FA2), Color(0xFF1976D2)],
    ),
    borderRadius: 8,
  ),
  CaptionTemplateStyle(
    id: 'gradient',
    name: 'Gradient',
    textColor: Colors.white,
    boxGradient: LinearGradient(
      colors: [Color(0xFFFF512F), Color(0xFFDD2476)],
    ),
    borderRadius: 8,
  ),
  CaptionTemplateStyle(
    id: 'torn_paper',
    name: 'TORN PAPER',
    textColor: Colors.black87,
    boxColor: Color(0xFFF5F5DC),
    borderRadius: 2,
  ),
  CaptionTemplateStyle(
    id: 'typewriter',
    name: 'Typewriter',
    textColor: Color(0xFF00E5FF),
    boxColor: Color(0xDD111317),
    borderRadius: 6,
    isMonospace: true,
  ),
];

const List<String> kCaptionLanguages = [
  'Auto-detect',
  'English',
  'Hindi',
  'Bengali',
  'Tamil',
  'Telugu',
  'Kannada',
  'Marathi',
  'Gujarati',
  'Urdu',
  'Nepali',
  'Arabic',
  'Portuguese',
  'Spanish',
  'French',
  'Italian',
  'Russian',
  'Turkish',
  'Indonesian',
  'German',
  'Japanese',
  'Korean',
  'Ukrainian',
  'Chinese (Simplified)',
  'Chinese (Traditional)',
  'Thai',
  'Vietnamese',
  'Azerbaijani',
  'Persian',
  'Polish',
  'Dutch',
  'Greek',
  'Bulgarian',
  'Czech',
  'Malay',
  'Filipino',
  'Finnish',
  'Danish',
  'Hungarian',
  'Macedonian',
  'Norwegian',
  'Romanian',
  'Slovak',
  'Armenian',
  'Serbian',
  'Swahili',
];

class InShotCaptionSheet extends StatefulWidget {
  final ZapCutCaptionConfig initialConfig;
  final ValueChanged<ZapCutCaptionConfig> onGenerate;

  const InShotCaptionSheet({
    super.key,
    required this.initialConfig,
    required this.onGenerate,
  });

  @override
  State<InShotCaptionSheet> createState() => _InShotCaptionSheetState();
}

class _InShotCaptionSheetState extends State<InShotCaptionSheet> {
  late ZapCutCaptionConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
  }

  CaptionTemplateStyle get _currentTemplate {
    return kFreeCaptionTemplates.firstWhere(
      (t) => t.id == _config.templateId,
      orElse: () => kFreeCaptionTemplates.first,
    );
  }

  String get _previewSampleText {
    if (_config.language == 'Hindi') {
      return 'मूल सबटाइटल यहाँ दिखाया गया है';
    }
    return 'Original subtitle shown here';
  }

  Future<void> _openLanguagePicker({required bool isSecondary}) async {
    final current = isSecondary
        ? (_config.secondaryLanguage ?? 'English')
        : _config.language;

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF18191D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isSecondary ? 'Second Language' : 'Original Language',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    '100% FREE',
                    style: TextStyle(
                      color: Color(0xFF00E676),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: kCaptionLanguages.length,
                itemBuilder: (_, index) {
                  final lang = kCaptionLanguages[index];
                  final selected = lang == current;
                  return ListTile(
                    title: Text(
                      lang,
                      style: TextStyle(
                        color: selected ? const Color(0xFF00E676) : Colors.white,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check, color: Color(0xFF00E676))
                        : null,
                    onTap: () => Navigator.pop(ctx, lang),
                  );
                },
              ),
            ),
          ],
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isSecondary) {
          _config = _config.copyWith(secondaryLanguage: picked);
        } else {
          _config = _config.copyWith(language: picked);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tpl = _currentTemplate;

    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: const BoxDecoration(
        color: Color(0xFF18191D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: [
          // Top live subtitle preview bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: const Color(0xFF101114),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676).withOpacity(0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ALL TEMPLATES FREE',
                        style: TextStyle(
                          color: Color(0xFF00E676),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tpl.boxGradient == null ? tpl.boxColor : null,
                    gradient: tpl.boxGradient,
                    borderRadius: BorderRadius.circular(tpl.borderRadius),
                  ),
                  child: Text(
                    _previewSampleText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tpl.textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: tpl.isMonospace ? 'monospace' : null,
                      shadows: tpl.shadows,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Auto Captions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // AUDIO SOURCE
                  const Text(
                    'AUDIO SOURCE',
                    style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _SourceTile(
                          icon: Icons.check_circle,
                          label: 'Video',
                          selected: _config.audioSource == CaptionAudioSource.video,
                          showArrow: true,
                          onTap: () => setState(() {
                            _config = _config.copyWith(audioSource: CaptionAudioSource.video);
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SourceTile(
                          icon: Icons.mic_none,
                          label: 'Record',
                          selected: _config.audioSource == CaptionAudioSource.record,
                          showArrow: false,
                          onTap: () => setState(() {
                            _config = _config.copyWith(audioSource: CaptionAudioSource.record);
                          }),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // LANGUAGE + Bilingual
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'LANGUAGE',
                        style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          const Text(
                            'Bilingual',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Switch(
                            value: _config.bilingual,
                            activeColor: const Color(0xFF00E676),
                            onChanged: (v) => setState(() {
                              _config = _config.copyWith(bilingual: v);
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _SelectorBox(
                    value: _config.language,
                    onTap: () => _openLanguagePicker(isSecondary: false),
                  ),
                  if (_config.bilingual) ...[
                    const SizedBox(height: 8),
                    _SelectorBox(
                      value: _config.secondaryLanguage ?? 'English',
                      onTap: () => _openLanguagePicker(isSecondary: true),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // TEMPLATE
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TEMPLATE',
                        style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Free • No Watermark Lock',
                        style: TextStyle(color: Color(0xFF00E676), fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kFreeCaptionTemplates.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = kFreeCaptionTemplates[index];
                        final isSelected = item.id == _config.templateId;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _config = _config.copyWith(templateId: item.id);
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: item.boxGradient == null
                                  ? (item.boxColor ?? const Color(0xFF26282E))
                                  : null,
                              gradient: item.boxGradient,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF00E676) : Colors.white24,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              item.name,
                              style: TextStyle(
                                color: item.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                shadows: item.shadows,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Remove all existing captions
                  InkWell(
                    onTap: () => setState(() {
                      _config = _config.copyWith(removeExisting: !_config.removeExisting);
                    }),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _config.removeExisting,
                          activeColor: const Color(0xFF00E676),
                          onChanged: (v) => setState(() {
                            _config = _config.copyWith(removeExisting: v ?? false);
                          }),
                        ),
                        const Text(
                          'Remove all existing captions',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 100% Free Start/Generate Button (No Sign-in required)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: () {
                        widget.onGenerate(_config);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Generate Captions (100% Free)',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool showArrow;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showArrow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF25272D),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF00E676) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? const Color(0xFF00E676) : Colors.white54,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (showArrow) ...[
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.white54, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectorBox extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _SelectorBox({
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF25272D),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
