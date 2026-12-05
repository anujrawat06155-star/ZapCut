import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_video/return_code.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

enum _StudioMode { hub, video, photo, collage }

class _RatioOption {
  final String label;
  final String shortTag;
  final double ratio;
  final int exportWidth;
  final int exportHeight;
  final IconData platformIcon;
  final Color platformColor;

  const _RatioOption({
    required this.label,
    required this.shortTag,
    required this.ratio,
    required this.exportWidth,
    required this.exportHeight,
    this.platformIcon = Icons.aspect_ratio,
    this.platformColor = Colors.amber,
  });
}

class _FilterPreset {
  final String name;
  final List<double>? matrix;

  const _FilterPreset({required this.name, this.matrix});
}

class _EffectPreset {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color color;

  const _EffectPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _BackgroundPreset {
  final String name;
  final List<Color> colors;

  const _BackgroundPreset({required this.name, required this.colors});
}

class _VoicePreset {
  final String id;
  final String name;
  final String tag;
  final IconData icon;
  final Color color;
  final double pitchScale;
  final double brightnessShift;

  const _VoicePreset({
    required this.id,
    required this.name,
    required this.tag,
    required this.icon,
    required this.color,
    this.pitchScale = 1.0,
    this.brightnessShift = 0.0,
  });
}

class _AnimPreset {
  final String id;
  final String name;
  final String category;
  final IconData icon;

  const _AnimPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
  });
}

class _StickerItem {
  final String id;
  final String label;
  final String category;
  final IconData icon;
  final Color color;

  const _StickerItem({
    required this.id,
    required this.label,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _ToolButtonSpec {
  final String id;
  final String label;
  final IconData icon;
  final Color? accentColor;

  const _ToolButtonSpec({
    required this.id,
    required this.label,
    required this.icon,
    this.accentColor,
  });
}

class _SongTrackSpec {
  final String title;
  final String artist;
  final String language;
  final String mood;
  final String durationText;
  final Color accent;

  const _SongTrackSpec({
    required this.title,
    required this.artist,
    required this.language,
    required this.mood,
    required this.durationText,
    required this.accent,
  });
}

class _SfxItemSpec {
  final String name;
  final String category;
  final IconData icon;
  final Color color;

  const _SfxItemSpec({
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _ClipSegment {
  final String id;
  final File file;
  final double sourceDurationMs;
  double startMs;
  double endMs;
  String storyRole;
  bool isFreeze;
  double? freezeAtMs;
  bool isMuted;

  _ClipSegment({
    required this.id,
    required this.file,
    required this.sourceDurationMs,
    required this.startMs,
    required this.endMs,
    this.storyRole = 'Middle',
    this.isFreeze = false,
    this.freezeAtMs,
    this.isMuted = false,
  });

  double get durationMs => (endMs - startMs).clamp(100.0, sourceDurationMs);

  _ClipSegment clone({String? newId}) {
    return _ClipSegment(
      id: newId ?? '${id}_copy_${DateTime.now().microsecondsSinceEpoch}',
      file: file,
      sourceDurationMs: sourceDurationMs,
      startMs: startMs,
      endMs: endMs,
      storyRole: storyRole,
      isFreeze: isFreeze,
      freezeAtMs: freezeAtMs,
      isMuted: isMuted,
    );
  }
}

class _DirectorPlanItem {
  final String actionType;
  final String title;
  final String detail;
  final double targetGlobalMs;
  final IconData icon;
  final Color color;

  const _DirectorPlanItem({
    required this.actionType,
    required this.title,
    required this.detail,
    required this.targetGlobalMs,
    required this.icon,
    required this.color,
  });
}

class _MistakeIssue {
  final String id;
  final String category;
  final String title;
  final String fixLabel;
  final double targetGlobalMs;
  final IconData icon;
  final Color color;

  const _MistakeIssue({
    required this.id,
    required this.category,
    required this.title,
    required this.fixLabel,
    required this.targetGlobalMs,
    required this.icon,
    required this.color,
  });
}

class _EmotionSoundOption {
  final String id;
  final String emotionLabel;
  final String soundTitle;
  final String fxNote;
  final IconData icon;
  final Color color;

  const _EmotionSoundOption({
    required this.id,
    required this.emotionLabel,
    required this.soundTitle,
    required this.fxNote,
    required this.icon,
    required this.color,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();

  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final GlobalKey _photoBoundaryKey = GlobalKey();
  final GlobalKey _collageBoundaryKey = GlobalKey();

  final TextEditingController _textInputController =
      TextEditingController(text: 'ZapCut Pro');
  final TextEditingController _thumbnailTitleController =
      TextEditingController(text: 'BIG REVEAL!');

  _StudioMode _mode = _StudioMode.hub;

  // Video Studio state
  VideoPlayerController? _controller;
  String? _loadedFilePath;
  bool _isSwitchingController = false;
  bool _isDraggingTimeline = false;

  Uint8List? _lastCapturedBytes;
  bool _isCapturing = false;
  String _lastCaptureInfo = '';

  VideoPlayerController? _pipVideoController;
  File? _pipMediaFile;
  bool _pipIsVideo = false;
  Offset _pipOffset = const Offset(70, -60);
  double _pipScale = 0.34;
  bool _pipShowBorder = true;

  // Effects state
  String _effectCategory = 'Basic';
  String _selectedEffectId = 'none';
  double _effectIntensity = 0.8;

  // Stickers state (position + individual scale)
  String _stickerCategory = 'All';
  String? _selectedStickerId;
  final Set<String> _addedStickers = {};
  final Map<String, Offset> _stickerOffsets = {};
  final Map<String, double> _stickerScales = {};

  String _animTab = 'In';
  String _selectedInAnim = 'Fade In';
  String _selectedOutAnim = 'Fade Out';
  String _selectedComboAnim = 'Zoom Pop';
  String _selectedLoopAnim = 'Pulse';

  double _cropZoomScale = 1.0;
  String _cropPresetTag = 'Auto';
  int _quarterTurns = 0;
  bool _flipHorizontal = false;
  bool _flipVertical = false;

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;
  bool _expandPreview = false;

  bool _thumbnailModeActive = false;
  bool _showThumbnailBanner = true;
  String _thumbnailBadge = 'CLICKBAIT';
  Alignment _thumbnailTitleAlign = Alignment.topLeft;
  double _thumbnailFontSize = 15.0;
  bool _thumbnailHighlightBox = true;
  bool _isSavingThumbnail = false;

  double _previewZoomScale = 1.0;
  String _activeEmotionSoundTag = '';
  final Set<String> _fixedIssueIds = {};

  String _selectedExportRes = '1080p';
  int _selectedExportFps = 30;

  // Pro Audio Studio state
  String _audioSubTab = 'Songs';
  String _songLangFilter = 'Hindi';
  String _sfxCategoryFilter = 'Popular';
  File? _attachedAudioFile;
  String? _selectedAudioLabel;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 75.0;
  bool _isRecordingMic = false;
  int _countdownSec = 0;
  Timer? _countdownTimer;

  // Photo Studio state
  File? _photoFile;
  int _photoFilterIndex = 0;
  int _photoBlendIndex = 0;
  double _photoBrightness = 0.0;
  int _photoQuarterTurns = 0;
  bool _photoFlipH = false;
  bool _photoShowText = false;
  Color _photoTextColor = Colors.white;
  Offset _photoTextOffset = Offset.zero;
  double _photoFrameBorder = 0.0;
  int _photoRatioIndex = 3;
  bool _isSavingPhoto = false;

  // Collage Studio state
  List<File> _collageFiles = [];
  String _collageLayoutType = 'Grid';
  int _collageBlendIndex = 0;
  int _selectedCollageSlot = 0;
  bool _collageSmartFit = true;
  double _collageGap = 6.0;
  double _collageRadius = 10.0;
  int _collageBgIndex = 0;
  int _collageRatioIndex = 2;
  final List<Offset> _freestyleOffsets = [];
  bool _isSavingCollage = false;

  static const List<({String name, Color tint, IconData icon})>
      _blendModesList = [
    (name: 'Basic', tint: Colors.transparent, icon: Icons.auto_awesome),
    (name: 'Comic', tint: Color(0x33FFD54F), icon: Icons.bolt),
    (name: 'RGB Pop', tint: Color(0x2E00E5FF), icon: Icons.gradient),
    (name: 'Rose Glow', tint: Color(0x33FF4081), icon: Icons.favorite),
    (name: 'Starlight', tint: Color(0x33FFE082), icon: Icons.star),
    (name: 'Dreamy', tint: Color(0x33CE93D8), icon: Icons.cloud),
    (name: 'Frosted', tint: Color(0x2EB2EBF2), icon: Icons.ac_unit),
  ];

  static const List<_EffectPreset> _effectsList = [
    _EffectPreset(id: 'none', name: 'Original', category: 'Basic', icon: Icons.block, color: Colors.white54),
    _EffectPreset(id: 'jump_zoom', name: 'Jump Zoom', category: 'Basic', icon: Icons.zoom_in, color: Colors.amber),
    _EffectPreset(id: 'slow_zoom', name: 'Slow Zoom', category: 'Basic', icon: Icons.motion_photos_on, color: Colors.cyanAccent),
    _EffectPreset(id: 'zoom_out', name: 'Zoom Out', category: 'Basic', icon: Icons.zoom_out, color: Colors.orangeAccent),
    _EffectPreset(id: 'tremble', name: 'Tremble', category: 'Basic', icon: Icons.vibration, color: Colors.pinkAccent),
    _EffectPreset(id: 'glitch_rgb', name: 'RGB Glitch', category: 'Glitch', icon: Icons.bolt, color: Colors.redAccent),
    _EffectPreset(id: 'scan_flash', name: 'Flash Pulse', category: 'Glitch', icon: Icons.flash_on, color: Colors.yellowAccent),
    _EffectPreset(id: 'vibrate_fast', name: 'Vibrate', category: 'Vibrate', icon: Icons.sensors, color: Colors.greenAccent),
    _EffectPreset(id: 'shake_pro', name: 'Shake Pro', category: 'Shake', icon: Icons.waves, color: Colors.purpleAccent),
    _EffectPreset(id: 'twist_wave', name: 'Twist Wave', category: 'Twist', icon: Icons.sync, color: Colors.lightBlueAccent),
  ];

  static const List<_SongTrackSpec> _curatedSongs = [
    _SongTrackSpec(
      title: 'Desi Energetic Beat',
      artist: 'ZapCut Hindi Studio',
      language: 'Hindi',
      mood: 'जोश / रील',
      durationText: '01:12',
      accent: Colors.amber,
    ),
    _SongTrackSpec(
      title: 'Emotional Kahani',
      artist: 'Desi Acoustic',
      language: 'Hindi',
      mood: 'भावनात्मक / स्टोरी',
      durationText: '01:38',
      accent: Colors.cyanAccent,
    ),
    _SongTrackSpec(
      title: 'Sufi Lo-Fi Raat',
      artist: 'Mehfil Chill',
      language: 'Hindi',
      mood: 'रोमांटिक / सुकून',
      durationText: '01:50',
      accent: Colors.pinkAccent,
    ),
    _SongTrackSpec(
      title: 'Dhol Dhamaka Hook',
      artist: 'Desi Groove',
      language: 'Hindi',
      mood: 'पार्टी / धमाका',
      durationText: '00:58',
      accent: Colors.orangeAccent,
    ),
    _SongTrackSpec(
      title: 'Dil Se Baat Lo-Fi',
      artist: 'Shayari Beat',
      language: 'Hindi',
      mood: 'सैड / डीप',
      durationText: '01:24',
      accent: Colors.purpleAccent,
    ),
    _SongTrackSpec(
      title: 'Slip And Slide',
      artist: 'Pro Groove Lab',
      language: 'English',
      mood: 'Trendy / Vlog',
      durationText: '01:15',
      accent: Colors.greenAccent,
    ),
    _SongTrackSpec(
      title: 'Rise (Epic Trailer)',
      artist: 'Cinema Score',
      language: 'English',
      mood: 'Dramatic / Action',
      durationText: '01:42',
      accent: Colors.redAccent,
    ),
    _SongTrackSpec(
      title: 'Voyage (Cityscape)',
      artist: 'Night Synth',
      language: 'English',
      mood: 'Travel / Aesthetic',
      durationText: '01:30',
      accent: Colors.lightBlueAccent,
    ),
    _SongTrackSpec(
      title: 'Spitfire Lo-Fi Beat',
      artist: 'Urban Chill',
      language: 'English',
      mood: 'Focus / Reel',
      durationText: '01:18',
      accent: Colors.tealAccent,
    ),
    _SongTrackSpec(
      title: 'Can You Feel My Love',
      artist: 'Pop Pulse',
      language: 'English',
      mood: 'Upbeat / Love',
      durationText: '01:35',
      accent: Colors.amberAccent,
    ),
  ];

  static const List<_SfxItemSpec> _sfxItems = [
    _SfxItemSpec(name: 'Whoosh Fast', category: 'Popular', icon: Icons.air, color: Colors.cyanAccent),
    _SfxItemSpec(name: 'Success Chime', category: 'Popular', icon: Icons.check_circle, color: Colors.greenAccent),
    _SfxItemSpec(name: 'Pop Click', category: 'Popular', icon: Icons.touch_app, color: Colors.amber),
    _SfxItemSpec(name: 'Cash Register', category: 'Popular', icon: Icons.attach_money, color: Colors.lightGreenAccent),
    _SfxItemSpec(name: 'Transition 01', category: 'Transition', icon: Icons.swap_horiz, color: Colors.purpleAccent),
    _SfxItemSpec(name: 'Rewind Tape', category: 'Transition', icon: Icons.fast_rewind, color: Colors.orangeAccent),
    _SfxItemSpec(name: 'Dun Dun Dun', category: 'Dramatic', icon: Icons.campaign, color: Colors.redAccent),
    _SfxItemSpec(name: 'Heartbeat Pulse', category: 'Dramatic', icon: Icons.favorite, color: Colors.pinkAccent),
    _SfxItemSpec(name: 'Coin Collect', category: 'Game', icon: Icons.monetization_on, color: Colors.amber),
    _SfxItemSpec(name: 'Level Up', category: 'Game', icon: Icons.sports_esports, color: Colors.cyanAccent),
  ];

  static const List<_RatioOption> _thumbnailSizes = [
    _RatioOption(
      label: '16:9 YouTube',
      shortTag: '16:9',
      ratio: 16 / 9,
      exportWidth: 1280,
      exportHeight: 720,
      platformIcon: Icons.smart_display,
      platformColor: Colors.redAccent,
    ),
    _RatioOption(
      label: '9:16 Reels/Shorts',
      shortTag: '9:16',
      ratio: 9 / 16,
      exportWidth: 720,
      exportHeight: 1280,
      platformIcon: Icons.play_circle_fill,
      platformColor: Colors.pinkAccent,
    ),
    _RatioOption(
      label: '4:5 Post',
      shortTag: '4:5',
      ratio: 4 / 5,
      exportWidth: 864,
      exportHeight: 1080,
      platformIcon: Icons.view_agenda,
      platformColor: Colors.cyanAccent,
    ),
    _RatioOption(
      label: '1:1 Square',
      shortTag: '1:1',
      ratio: 1 / 1,
      exportWidth: 1080,
      exportHeight: 1080,
      platformIcon: Icons.crop_square,
      platformColor: Colors.greenAccent,
    ),
    _RatioOption(
      label: '3:4 Portrait',
      shortTag: '3:4',
      ratio: 3 / 4,
      exportWidth: 810,
      exportHeight: 1080,
      platformIcon: Icons.portrait,
      platformColor: Colors.purpleAccent,
    ),
    _RatioOption(
      label: '2.35:1 Cinema',
      shortTag: '2.35:1',
      ratio: 2.35 / 1,
      exportWidth: 1410,
      exportHeight: 600,
      platformIcon: Icons.movie_filter,
      platformColor: Colors.amber,
    ),
  ];

  static const List<_RatioOption> _allRatios = [
    _RatioOption(
      label: '16:9',
      shortTag: '16:9',
      ratio: 16 / 9,
      exportWidth: 1280,
      exportHeight: 720,
      platformIcon: Icons.smart_display,
      platformColor: Colors.redAccent,
    ),
    _RatioOption(
      label: '9:16',
      shortTag: '9:16',
      ratio: 9 / 16,
      exportWidth: 720,
      exportHeight: 1280,
      platformIcon: Icons.play_circle_fill,
      platformColor: Colors.pinkAccent,
    ),
    _RatioOption(
      label: '1:1',
      shortTag: '1:1',
      ratio: 1 / 1,
      exportWidth: 1080,
      exportHeight: 1080,
      platformIcon: Icons.crop_square,
      platformColor: Colors.greenAccent,
    ),
    _RatioOption(
      label: '4:5',
      shortTag: '4:5',
      ratio: 4 / 5,
      exportWidth: 864,
      exportHeight: 1080,
      platformIcon: Icons.view_agenda,
      platformColor: Colors.cyanAccent,
    ),
    _RatioOption(
      label: '3:4',
      shortTag: '3:4',
      ratio: 3 / 4,
      exportWidth: 810,
      exportHeight: 1080,
      platformIcon: Icons.portrait,
      platformColor: Colors.purpleAccent,
    ),
    _RatioOption(
      label: '4:3',
      shortTag: '4:3',
      ratio: 4 / 3,
      exportWidth: 960,
      exportHeight: 720,
      platformIcon: Icons.tv,
      platformColor: Colors.lightBlueAccent,
    ),
    _RatioOption(
      label: '2:3',
      shortTag: '2:3',
      ratio: 2 / 3,
      exportWidth: 720,
      exportHeight: 1080,
      platformIcon: Icons.photo,
      platformColor: Colors.orangeAccent,
    ),
    _RatioOption(
      label: '3:2',
      shortTag: '3:2',
      ratio: 3 / 2,
      exportWidth: 1080,
      exportHeight: 720,
      platformIcon: Icons.camera_alt,
      platformColor: Colors.tealAccent,
    ),
    _RatioOption(
      label: '2.35:1',
      shortTag: '2.35:1',
      ratio: 2.35 / 1,
      exportWidth: 1410,
      exportHeight: 600,
      platformIcon: Icons.movie_filter,
      platformColor: Colors.amber,
    ),
  ];

  static const List<_AnimPreset> _animPresets = [
    _AnimPreset(id: 'Fade In', name: 'Fade In', category: 'In', icon: Icons.blur_on),
    _AnimPreset(id: 'Slide Up', name: 'Slide Up', category: 'In', icon: Icons.arrow_upward),
    _AnimPreset(id: 'Zoom In', name: 'Zoom In', category: 'In', icon: Icons.zoom_in),
    _AnimPreset(id: 'Pop In', name: 'Pop In', category: 'In', icon: Icons.open_in_full),
    _AnimPreset(id: 'Fade Out', name: 'Fade Out', category: 'Out', icon: Icons.blur_off),
    _AnimPreset(id: 'Slide Down', name: 'Slide Down', category: 'Out', icon: Icons.arrow_downward),
    _AnimPreset(id: 'Zoom Out', name: 'Zoom Out', category: 'Out', icon: Icons.zoom_out),
    _AnimPreset(id: 'Shrink Out', name: 'Shrink Out', category: 'Out', icon: Icons.close_fullscreen),
    _AnimPreset(id: 'Zoom Pop', name: 'Zoom Pop', category: 'Combo', icon: Icons.auto_awesome),
    _AnimPreset(id: 'Swing Combo', name: 'Swing Combo', category: 'Combo', icon: Icons.swap_horiz),
    _AnimPreset(id: 'Dramatic Push', name: 'Dramatic Push', category: 'Combo', icon: Icons.trending_up),
    _AnimPreset(id: 'Smooth Wave', name: 'Smooth Wave', category: 'Combo', icon: Icons.waves),
    _AnimPreset(id: 'Pulse', name: 'Pulse', category: 'Loop', icon: Icons.favorite_border),
    _AnimPreset(id: 'Shake', name: 'Shake', category: 'Loop', icon: Icons.vibration),
    _AnimPreset(id: 'Float', name: 'Float', category: 'Loop', icon: Icons.air),
    _AnimPreset(id: 'Heartbeat', name: 'Heartbeat', category: 'Loop', icon: Icons.monitor_heart),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
    _FilterPreset(
      name: 'Pink Glow',
      matrix: [
        1.25, 0.04, 0.14, 0, 8,
        0.02, 0.96, 0.06, 0, 2,
        0.16, 0.04, 1.18, 0, 8,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Crisp Pop',
      matrix: [
        1.22, 0, 0, 0, 8,
        0, 1.18, 0, 0, 8,
        0, 0, 1.22, 0, 8,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Warm Reel',
      matrix: [
        1.26, 0.05, 0, 0, 10,
        0, 1.08, 0, 0, 5,
        0, 0, 0.86, 0, -5,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Moody',
      matrix: [
        0.88, 0, 0, 0, -8,
        0, 0.90, 0, 0, -6,
        0, 0, 1.10, 0, 5,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Golden Flash',
      matrix: [
        1.30, 0.08, 0, 0, 12,
        0, 1.15, 0, 0, 6,
        0, 0, 0.80, 0, -8,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Cyber Neon',
      matrix: [
        1.20, 0, 0.25, 0, 4,
        0, 0.95, 0.15, 0, 0,
        0.22, 0, 1.35, 0, 12,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Vintage Film',
      matrix: [
        1.12, 0.06, 0.02, 0, 12,
        0.04, 1.02, 0.02, 0, 8,
        0.02, 0.02, 0.82, 0, -6,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Emerald Lush',
      matrix: [
        0.92, 0.05, 0, 0, -2,
        0.05, 1.28, 0.04, 0, 8,
        0, 0.04, 0.94, 0, 0,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Sunset Glow',
      matrix: [
        1.35, 0.10, 0, 0, 10,
        0.05, 1.02, 0, 0, 2,
        0, 0, 0.84, 0, -4,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Ice Blue',
      matrix: [
        0.84, 0, 0.05, 0, -4,
        0, 1.02, 0.08, 0, 4,
        0.05, 0.10, 1.32, 0, 14,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Sepia Story',
      matrix: [
        0.393, 0.769, 0.189, 0, 6,
        0.349, 0.686, 0.168, 0, 4,
        0.272, 0.534, 0.131, 0, 0,
        0, 0, 0, 1, 0,
      ],
    ),
    _FilterPreset(
      name: 'Dramatic B&W',
      matrix: [
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
        0, 0, 0, 1, 0,
      ],
    ),
  ];

  static final List<_BackgroundPreset> _backgrounds = List.generate(45, (idx) {
    final num = (idx + 1).toString().padLeft(2, '0');
    const palettes = [
      [Color(0xFF141824), Color(0xFF28324B)],
      [Color(0xFFFF512F), Color(0xFFDD2476)],
      [Color(0xFF1FA2FF), Color(0xFF12D8FA)],
      [Color(0xFF833AB4), Color(0xFFFD1D1D)],
      [Color(0xFF11998E), Color(0xFF38EF7D)],
      [Color(0xFFF7971E), Color(0xFFFFD200)],
      [Color(0xFF654EA3), Color(0xFFEAAFC8)],
      [Color(0xFF00B4DB), Color(0xFF0083B0)],
      [Color(0xFFFF758C), Color(0xFFFF7EB3)],
      [Color(0xFF2B5876), Color(0xFF4E4376)],
      [Color(0xFF43C6AC), Color(0xFFF8FFAE)],
      [Color(0xFFDA22FF), Color(0xFF9733EE)],
      [Color(0xFFFF8008), Color(0xFFFFC837)],
      [Color(0xFF0F2027), Color(0xFF2C5364)],
      [Color(0xFFEC008C), Color(0xFFFC6767)],
    ];
    final pair = palettes[idx % palettes.length];
    return _BackgroundPreset(
      name: 'BG $num',
      colors: [pair[0], pair[1]],
    );
  });

  static const List<_VoicePreset> _voicePresets = [
    _VoicePreset(id: 'original', name: 'Clean Raw', tag: 'Natural', icon: Icons.graphic_eq, color: Colors.white, pitchScale: 1.0, brightnessShift: 0.0),
    _VoicePreset(id: 'studio', name: 'Studio Mic', tag: 'Crystal Vocal', icon: Icons.mic, color: Colors.amber, pitchScale: 1.03, brightnessShift: 4.0),
    _VoicePreset(id: 'radio', name: 'Deep Radio', tag: 'Rich Bass', icon: Icons.radio, color: Colors.cyanAccent, pitchScale: 0.90, brightnessShift: -2.0),
    _VoicePreset(id: 'chipmunk', name: 'High Cute', tag: 'Bright High', icon: Icons.face_retouching_natural, color: Colors.pinkAccent, pitchScale: 1.28, brightnessShift: 6.0),
    _VoicePreset(id: 'monster', name: 'Heavy Bass', tag: 'Deep Low', icon: Icons.speaker, color: Colors.deepOrangeAccent, pitchScale: 0.78, brightnessShift: -4.0),
    _VoicePreset(id: 'echo', name: 'Echo Hall', tag: 'Spacious', icon: Icons.surround_sound, color: Colors.purpleAccent, pitchScale: 1.0, brightnessShift: 2.0),
    _VoicePreset(id: 'podcast', name: 'Podcast Pro', tag: 'Warm Clear', icon: Icons.podcasts, color: Colors.greenAccent, pitchScale: 0.96, brightnessShift: 3.0),
    _VoicePreset(id: 'robot', name: 'Tech Voice', tag: 'Sharp Clean', icon: Icons.smart_toy, color: Colors.lightBlueAccent, pitchScale: 1.08, brightnessShift: 5.0),
  ];

  static const List<_EmotionSoundOption> _emotionSoundOptions = [
    _EmotionSoundOption(
      id: 'victory',
      emotionLabel: 'जीत / जोश',
      soundTitle: 'Desi Energetic Beat',
      fxNote: 'High-Energy Rise + Punch',
      icon: Icons.emoji_events,
      color: Colors.amber,
    ),
    _EmotionSoundOption(
      id: 'sad',
      emotionLabel: 'दुख / हल्का',
      soundTitle: 'Emotional Kahani',
      fxNote: 'Soft Piano + Calm Pad',
      icon: Icons.sentiment_dissatisfied,
      color: Colors.lightBlueAccent,
    ),
    _EmotionSoundOption(
      id: 'slowmo',
      emotionLabel: 'स्लो मोशन',
      soundTitle: 'Spitfire Lo-Fi Beat',
      fxNote: 'Deep Slow-Mo Whoosh + Bass Drop',
      icon: Icons.slow_motion_video,
      color: Colors.purpleAccent,
    ),
    _EmotionSoundOption(
      id: 'happy',
      emotionLabel: 'खुशी / व्लॉग',
      soundTitle: 'Slip And Slide',
      fxNote: 'Bright Pop + Tap SFX',
      icon: Icons.sentiment_very_satisfied,
      color: Colors.greenAccent,
    ),
  ];

  static const List<Color> _textColors = [
    Colors.white,
    Colors.amber,
    Colors.redAccent,
    Colors.greenAccent,
    Colors.cyanAccent,
    Colors.pinkAccent,
    Colors.orangeAccent,
    Colors.black,
  ];

  static const List<_StickerItem> _stickersList = [
    _StickerItem(id: 'fire', label: 'Fire', category: 'Emoji', icon: Icons.local_fire_department, color: Colors.deepOrange),
    _StickerItem(id: 'angry', label: 'Angry', category: 'Emoji', icon: Icons.sentiment_very_dissatisfied, color: Colors.redAccent),
    _StickerItem(id: 'clap', label: 'Clap', category: 'Emoji', icon: Icons.front_hand, color: Color(0xFFFFCCBC)),
    _StickerItem(id: 'eyes', label: 'Eyes', category: 'Emoji', icon: Icons.visibility, color: Colors.lightBlueAccent),
    _StickerItem(id: 'love', label: 'Love', category: 'Emoji', icon: Icons.favorite, color: Colors.pinkAccent),
    _StickerItem(id: 'crown', label: 'Crown', category: 'Badges', icon: Icons.workspace_premium, color: Colors.amber),
    _StickerItem(id: 'share', label: 'Share', category: 'Badges', icon: Icons.share, color: Colors.greenAccent),
    _StickerItem(id: 'rec', label: 'REC', category: 'Badges', icon: Icons.fiber_manual_record, color: Colors.redAccent),
    _StickerItem(id: 'news', label: 'NEWS', category: 'Badges', icon: Icons.campaign, color: Colors.amber),
    _StickerItem(id: 'pro', label: 'PRO', category: 'Badges', icon: Icons.verified, color: Colors.cyanAccent),
    _StickerItem(id: 'cam', label: 'Cam', category: 'Icons', icon: Icons.photo_camera, color: Colors.purpleAccent),
    _StickerItem(id: 'time', label: 'Time', category: 'Icons', icon: Icons.schedule, color: Colors.cyanAccent),
    _StickerItem(id: 'star', label: 'Star', category: 'Icons', icon: Icons.star, color: Colors.yellowAccent),
    _StickerItem(id: 'bolt', label: 'Bolt', category: 'Icons', icon: Icons.bolt, color: Colors.orangeAccent),
    _StickerItem(id: 'mic', label: 'Mic', category: 'Icons', icon: Icons.mic, color: Colors.tealAccent),
    _StickerItem(id: 'music', label: 'Beat', category: 'Icons', icon: Icons.music_note, color: Colors.pinkAccent),
    _StickerItem(id: 'rocket', label: 'Boost', category: 'Icons', icon: Icons.rocket_launch, color: Colors.amberAccent),
    _StickerItem(id: 'spark', label: 'Spark', category: 'Icons', icon: Icons.auto_awesome, color: Colors.cyanAccent),
  ];

  static const List<_ToolButtonSpec> _bottomTools = [
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Effect', label: 'Effect', icon: Icons.auto_awesome, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Filter', label: 'Filter', icon: Icons.filter_vintage, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.text_fields, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Cut', label: 'Cut', icon: Icons.content_cut, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Trim', label: 'Trim', icon: Icons.straighten, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Precut', label: 'Precut', icon: Icons.tune, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Background', label: 'Background', icon: Icons.wallpaper),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(id: 'PIP', label: 'PIP', icon: Icons.picture_in_picture_alt, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Animation', label: 'Animation', icon: Icons.animation, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Crop', label: 'Crop', icon: Icons.crop, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Rotate', label: 'Rotate', icon: Icons.rotate_90_degrees_cw, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Freeze', label: 'Freeze', icon: Icons.ac_unit, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Thumbnail', label: 'Thumbnail', icon: Icons.add_photo_alternate, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Voice Effect', label: 'Voice FX', icon: Icons.graphic_eq, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Capture', label: 'Capture', icon: Icons.camera, accentColor: Colors.tealAccent),
    _ToolButtonSpec(id: 'Magic Director', label: 'Director', icon: Icons.auto_fix_high, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Mistake Doctor', label: 'Doctor', icon: Icons.healing, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Story Maker', label: 'Story', icon: Icons.auto_stories, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Emotion Sound', label: 'Emotion FX', icon: Icons.mood, accentColor: Colors.pinkAccent),
  ];

  _RatioOption _selectedRatio = _allRatios[1];
  bool _fitMode = true;
  bool _showSafeZone = false;
  bool _isSaving = false;
  String _exportStatusText = '';

  double _volumePercent = 100.0;
  double _playbackSpeed = 1.0;

  int _selectedBgIndex = 0;
  File? _customBgImage;
  bool _useCustomBgImage = false;

  int _selectedVoiceIndex = 0;
  double _voiceClarity = 50.0;

  bool _showOverlayText = false;
  Color _selectedTextColor = Colors.white;
  bool _textHasBackground = true;
  double _textFontSize = 18.0;
  Offset _textOffset = Offset.zero;

  int _selectedFilterIndex = 0;
  double _brightnessOffset = 0.0;
  bool _pulseEffectEnabled = false;

  String _activeTool = 'Canvas';
  bool _showToolDrawer = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isAudioPlaying = state == PlayerState.playing;
      });
    });
  }

  _ClipSegment? get _currentSegment {
    if (_segments.isEmpty) return null;
    return _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
  }

  bool get _isCurrentClipMuted => _currentSegment?.isMuted ?? false;

  _RatioOption _matchClosestRatio(double videoRatio) {
    if (videoRatio <= 0 || videoRatio.isNaN || videoRatio.isInfinite) {
      return _allRatios[1];
    }
    _RatioOption best = _allRatios.first;
    double bestDiff = (videoRatio - best.ratio).abs();
    for (final opt in _allRatios) {
      final diff = (videoRatio - opt.ratio).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = opt;
      }
    }
    return best;
  }

  double get _totalTimelineMs {
    double sum = 0;
    for (final s in _segments) {
      sum += s.durationMs;
    }
    return sum;
  }

  double _effectiveVolumeGain() {
    if (_isCurrentClipMuted || _volumePercent <= 0) return 0.0;
    return (_volumePercent / 100.0).clamp(0.0, 1.0);
  }

  double _effectiveSpeedWithVoice() {
    final voice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    if (_selectedVoiceIndex == 0) return _playbackSpeed;
    return (_playbackSpeed * voice.pitchScale).clamp(0.25, 3.0).toDouble();
  }

  Future<void> _applyAudioSettingsToPlayer() async {
    final gain = _effectiveVolumeGain();
    await _controller?.setVolume(gain);
    await _pipVideoController?.setVolume(gain * 0.6);
    await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
    await _controller?.setPlaybackSpeed(_effectiveSpeedWithVoice());
  }

  String _formatClock(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999);
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$mins:$secs';
  }

  String _formatSec(double ms) {
    final sec = (ms / 1000).clamp(0, 9999);
    return '${sec.toStringAsFixed(1)}s';
  }

  String _estimateExportSizeMb() {
    if (_segments.isEmpty) return '0.0 MB';
    final totalSec = (_totalTimelineMs / 1000.0).clamp(1.0, 3600.0);
    final double mbPerSec = _selectedExportRes == '1080p' ? 1.8 : 0.9;
    final double fpsFactor = _selectedExportFps == 60 ? 1.35 : 1.0;
    final estMb = totalSec * mbPerSec * fpsFactor;
    return '${estMb.toStringAsFixed(1)} MB';
  }

  ({int index, double localMs}) _locateAtTimeline(double globalMs) {
    if (_segments.isEmpty) return (index: 0, localMs: 0.0);
    double acc = 0.0;
    for (int i = 0; i < _segments.length; i++) {
      final seg = _segments[i];
      final nextAcc = acc + seg.durationMs;
      if (globalMs <= nextAcc || i == _segments.length - 1) {
        final offsetInSeg = (globalMs - acc).clamp(0.0, seg.durationMs).toDouble();
        final localMs = (seg.startMs + offsetInSeg).clamp(seg.startMs, seg.endMs).toDouble();
        return (index: i, localMs: localMs);
      }
      acc = nextAcc;
    }
    final last = _segments.last;
    return (index: _segments.length - 1, localMs: last.endMs);
  }

  double _timelineOffsetOfSegmentStart(int segIndex) {
    double acc = 0.0;
    for (int i = 0; i < segIndex && i < _segments.length; i++) {
      acc += _segments[i].durationMs;
    }
    return acc;
  }

  Future<void> _ensureControllerForSegment(int index, {double? seekLocalMs}) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];

    if (_loadedFilePath != seg.file.path || _controller == null) {
      final oldCtrl = _controller;
      _controller = null;
      _loadedFilePath = null;
      if (mounted) {
        setState(() => _isSwitchingController = true);
      }
      await oldCtrl?.dispose();

      final ctrl = VideoPlayerController.file(seg.file);
      await ctrl.initialize();
      ctrl.setLooping(false);
      await ctrl.setVolume(seg.isMuted ? 0.0 : (_volumePercent / 100.0).clamp(0.0, 1.0));
      await ctrl.setPlaybackSpeed(_effectiveSpeedWithVoice());
      ctrl.addListener(_onPlayerTick);

      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      _controller = ctrl;
      _loadedFilePath = seg.file.path;
      setState(() => _isSwitchingController = false);
    } else {
      await _controller?.setVolume(seg.isMuted ? 0.0 : (_volumePercent / 100.0).clamp(0.0, 1.0));
    }

    final rawTarget = seg.isFreeze && seg.freezeAtMs != null
        ? seg.freezeAtMs!
        : (seekLocalMs ?? seg.startMs);
    final targetMs = rawTarget.clamp(seg.startMs, seg.endMs).round();
    await _controller?.seekTo(Duration(milliseconds: targetMs));
  }

  void _onPlayerTick() {
    if (!mounted || _isDraggingTimeline || _controller == null || !_controller!.value.isInitialized) {
      return;
    }
    if (_segments.isEmpty) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (seg.isFreeze && seg.freezeAtMs != null && _controller!.value.isPlaying) {
      final nextCursor = (_cursorMs + 80.0).clamp(segStartGlobal, segStartGlobal + seg.durationMs);
      if (nextCursor >= segStartGlobal + seg.durationMs) {
        if (idx + 1 < _segments.length) {
          final nextIdx = idx + 1;
          setState(() {
            _selectedSegmentIndex = nextIdx;
            _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
          });
          _ensureControllerForSegment(nextIdx, seekLocalMs: _segments[nextIdx].startMs)
              .then((_) => _controller?.play());
        } else {
          _controller?.pause();
          _audioPlayer.pause();
          setState(() {
            _selectedSegmentIndex = 0;
            _cursorMs = 0.0;
          });
        }
      } else if ((nextCursor - _cursorMs).abs() >= 60.0) {
        setState(() => _cursorMs = nextCursor);
      }
      return;
    }

    if (_controller!.value.isPlaying && posMs >= seg.endMs) {
      if (idx + 1 < _segments.length) {
        final nextIdx = idx + 1;
        setState(() {
          _selectedSegmentIndex = nextIdx;
          _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
        });
        _ensureControllerForSegment(nextIdx, seekLocalMs: _segments[nextIdx].startMs)
            .then((_) => _controller?.play());
      } else {
        _controller?.pause();
        _audioPlayer.pause();
        _controller?.seekTo(Duration(milliseconds: seg.startMs.round()));
        setState(() {
          _selectedSegmentIndex = 0;
          _cursorMs = 0.0;
        });
      }
      return;
    }

    final currentGlobal = (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
        .clamp(0.0, _totalTimelineMs)
        .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 60.0) {
      setState(() {
        _cursorMs = currentGlobal;
      });
    }
  }

  Future<Uint8List?> _captureBoundaryPng(GlobalKey key, {double pixelRatio = 2.5}) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _captureCanvasFrame({bool saveToGallery = true}) async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final pngBytes = await _captureBoundaryPng(_canvasBoundaryKey, pixelRatio: 2.5);
      if (pngBytes == null || !mounted) return;

      setState(() {
        _lastCapturedBytes = pngBytes;
        _lastCaptureInfo =
            '${_selectedRatio.shortTag} (${_selectedRatio.exportWidth}x${_selectedRatio.exportHeight})';
      });

      if (saveToGallery) {
        await Gal.putImageBytes(
          pngBytes,
          name: 'ZapCut_${_selectedRatio.shortTag.replaceAll(':', 'x')}_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Photo (${_selectedRatio.shortTag}) gallery mein save ho gayi!',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture nahi ho paya: $e')),
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickPipImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _pipVideoController?.dispose();
    _pipVideoController = null;
    if (!mounted) return;
    setState(() {
      _pipMediaFile = File(picked.path);
      _pipIsVideo = false;
      _pipShowBorder = true;
    });
  }

  Future<void> _pickPipVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    await _pipVideoController?.dispose();
    final ctrl = VideoPlayerController.file(File(picked.path));
    await ctrl.initialize();
    ctrl.setLooping(true);
    await ctrl.setVolume(_effectiveVolumeGain() * 0.6);
    await ctrl.play();
    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    setState(() {
      _pipVideoController = ctrl;
      _pipMediaFile = File(picked.path);
      _pipIsVideo = true;
      _pipShowBorder = true;
    });
  }

  void _clearPip() async {
    await _pipVideoController?.dispose();
    _pipVideoController = null;
    if (!mounted) return;
    setState(() {
      _pipMediaFile = null;
      _pipIsVideo = false;
      _pipOffset = const Offset(70, -60);
      _pipScale = 0.34;
    });
  }

  Future<void> _duplicateCurrentClip() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle + se video clip add karein.')),
      );
      return;
    }
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final copySeg = _segments[idx].clone();
    setState(() {
      _segments.insert(idx + 1, copySeg);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: copySeg.startMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Clip ${idx + 1} ka clean duplicate ban gaya!')),
    );
  }

  void _rotate90Right() => setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  void _rotate90Left() => setState(() => _quarterTurns = (_quarterTurns + 3) % 4);
  void _rotate180() => setState(() => _quarterTurns = (_quarterTurns + 2) % 4);
  void _toggleFlipHorizontal() => setState(() => _flipHorizontal = !_flipHorizontal);
  void _toggleFlipVertical() => setState(() => _flipVertical = !_flipVertical);

  Future<void> _createFreezeAtCursor() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Freeze ke liye pehle video add karein.')),
      );
      return;
    }
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final freezeFrameMs = loc.localMs.clamp(seg.startMs, seg.endMs);
    const freezeDurMs = 2000.0;

    final freezeSeg = _ClipSegment(
      id: 'freeze_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: freezeFrameMs,
      endMs: (freezeFrameMs + freezeDurMs).clamp(freezeFrameMs + 500.0, seg.sourceDurationMs),
      storyRole: seg.storyRole,
      isFreeze: true,
      freezeAtMs: freezeFrameMs,
      isMuted: seg.isMuted,
    );

    await _controller?.pause();
    setState(() {
      _segments.insert(idx + 1, freezeSeg);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: freezeFrameMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Freeze frame (2.0s) add ho gaya!')),
    );
  }

  Future<void> _pickThumbnailPhotoFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _customBgImage = File(picked.path);
      _useCustomBgImage = true;
      _thumbnailModeActive = true;
      _showThumbnailBanner = true;
    });
  }

  Future<void> _saveThumbnailImage() async {
    if (_isSavingThumbnail) return;
    setState(() => _isSavingThumbnail = true);
    try {
      await _captureCanvasFrame(saveToGallery: true);
    } finally {
      if (mounted) setState(() => _isSavingThumbnail = false);
    }
  }

  List<_DirectorPlanItem> _buildMagicDirectorPlan() {
    final total = _totalTimelineMs;
    if (total <= 0) return const [];
    return [
      _DirectorPlanItem(
        actionType: 'cut',
        title: 'कट लगाएं (Hook Cut)',
        detail: 'शुरुआती तेज़ हिस्से पर कट लगाएं',
        targetGlobalMs: (total * 0.22).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.cut,
        color: Colors.amber,
      ),
      _DirectorPlanItem(
        actionType: 'zoom',
        title: 'ज़ूम करें (Focus Zoom)',
        detail: 'मुख्य सीन को 1.25x ज़ूम करें',
        targetGlobalMs: (total * 0.45).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.zoom_in,
        color: Colors.cyanAccent,
      ),
      _DirectorPlanItem(
        actionType: 'music',
        title: 'म्यूजिक लगाएं (Beat Sync)',
        detail: 'वीडियो मूड के अनुसार बैकग्राउंड बीट जोड़ें',
        targetGlobalMs: (total * 0.65).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.music_note,
        color: Colors.greenAccent,
      ),
      _DirectorPlanItem(
        actionType: 'slowmo',
        title: 'स्लो मोशन रखें (0.5x Slow-Mo)',
        detail: 'खास पल को धीमी गति में चलाएं',
        targetGlobalMs: (total * 0.80).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.slow_motion_video,
        color: Colors.purpleAccent,
      ),
    ];
  }

  Future<void> _applyDirectorRecommendation(_DirectorPlanItem item) async {
    await _commitSeekToCursor(item.targetGlobalMs, selectSegment: true);
    if (item.actionType == 'cut') {
      await _splitAtCursor();
    } else if (item.actionType == 'zoom') {
      setState(() {
        _previewZoomScale = _previewZoomScale > 1.05 ? 1.0 : 1.25;
      });
    } else if (item.actionType == 'music') {
      _selectPresetTrack('Desi Energetic Beat');
    } else if (item.actionType == 'slowmo') {
      setState(() => _playbackSpeed = 0.5);
      await _applyAudioSettingsToPlayer();
    }
  }

  List<_MistakeIssue> _buildMistakeDoctorList() {
    final total = _totalTimelineMs;
    if (total <= 0) return const [];
    return [
      _MistakeIssue(
        id: 'shake_1',
        category: 'कैमरा हिला',
        title: 'संभावित कैमरा झटका (${_formatSec(total * 0.30)})',
        fixLabel: 'Zoom Stabilize',
        targetGlobalMs: (total * 0.30).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.vibration,
        color: Colors.orangeAccent,
      ),
      _MistakeIssue(
        id: 'audio_1',
        category: 'आवाज़ खराब',
        title: 'आवाज़ स्तर असंतुलित (${_formatSec(total * 0.55)})',
        fixLabel: 'Fix Voice',
        targetGlobalMs: (total * 0.55).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.mic_off,
        color: Colors.cyanAccent,
      ),
      _MistakeIssue(
        id: 'unwanted_1',
        category: 'अनचाहा हिस्सा',
        title: 'अंत का अतिरिक्त भाग (${_formatSec(total * 0.88)})',
        fixLabel: 'Cut End',
        targetGlobalMs: (total * 0.88).clamp(250.0, (total - 250).clamp(250.0, total)),
        icon: Icons.content_cut,
        color: Colors.redAccent,
      ),
    ];
  }

  Future<void> _fixMistakeWithOneTap(_MistakeIssue issue) async {
    await _commitSeekToCursor(issue.targetGlobalMs, selectSegment: true);
    if (issue.id == 'shake_1') {
      setState(() {
        _previewZoomScale = 1.15;
        _fixedIssueIds.add(issue.id);
      });
    } else if (issue.id == 'audio_1') {
      setState(() {
        if (_currentSegment != null) _currentSegment!.isMuted = false;
        _volumePercent = 120.0;
        _selectedVoiceIndex = 1;
        _fixedIssueIds.add(issue.id);
      });
      await _applyAudioSettingsToPlayer();
    } else if (issue.id == 'unwanted_1') {
      await _setTrimOutAtCursor();
      setState(() {
        _fixedIssueIds.add(issue.id);
      });
    }
  }

  Future<void> _arrangeStoryClipsInOrder() async {
    if (_segments.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कहानी क्रम के लिए कम से कम 2–20 क्लिप्स जोड़ें।')),
      );
      return;
    }

    final sorted = List<_ClipSegment>.from(_segments)
      ..sort((a, b) => a.durationMs.compareTo(b.durationMs));

    final arranged = <_ClipSegment>[];
    if (sorted.length == 2) {
      arranged.add(sorted[0]);
      arranged.add(sorted[1]);
    } else {
      final intro = sorted.first;
      final outro = sorted[1];
      final middle = sorted.sublist(2);
      arranged.add(intro);
      arranged.addAll(middle);
      arranged.add(outro);
    }

    for (int i = 0; i < arranged.length; i++) {
      if (i == 0) {
        arranged[i].storyRole = 'शुरुआत (Intro)';
      } else if (i == arranged.length - 1) {
        arranged[i].storyRole = 'अंत (Outro)';
      } else {
        arranged[i].storyRole = 'बीच (Middle)';
      }
    }

    setState(() {
      _segments
        ..clear()
        ..addAll(arranged);
      _selectedSegmentIndex = 0;
      _cursorMs = 0.0;
    });

    await _ensureControllerForSegment(0, seekLocalMs: _segments.first.startMs);
  }

  Future<void> _applyEmotionSoundOption(_EmotionSoundOption opt) async {
    setState(() {
      _selectedAudioLabel = opt.soundTitle;
      _activeEmotionSoundTag = '${opt.emotionLabel} • ${opt.fxNote}';
      if (opt.id == 'slowmo') {
        _playbackSpeed = 0.5;
      } else if (opt.id == 'victory') {
        _volumePercent = 130.0;
        if (_currentSegment != null) _currentSegment!.isMuted = false;
      } else if (opt.id == 'sad') {
        _volumePercent = 80.0;
        if (_currentSegment != null) _currentSegment!.isMuted = false;
      }
    });
    await _applyAudioSettingsToPlayer();
  }

  Future<void> _addVideoClip() async {
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;

      await _controller?.pause();
      final tempCtrl = VideoPlayerController.file(File(picked.path));
      await tempCtrl.initialize();

      final durMs =
          tempCtrl.value.duration.inMilliseconds.clamp(1000, 600000).toDouble();
      final vidW = tempCtrl.value.size.width;
      final vidH = tempCtrl.value.size.height;
      final vidRatio =
          (vidW > 0 && vidH > 0) ? (vidW / vidH) : _selectedRatio.ratio;
      await tempCtrl.dispose();

      final matchedRatio = _matchClosestRatio(vidRatio);

      final newSeg = _ClipSegment(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        file: File(picked.path),
        sourceDurationMs: durMs,
        startMs: 0.0,
        endMs: durMs,
      );

      final insertIndex = _segments.length;
      if (!mounted) return;
      setState(() {
        _mode = _StudioMode.video;
        _segments.add(newSeg);
        _selectedSegmentIndex = insertIndex;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
        _fixedIssueIds.clear();
        _selectedRatio = matchedRatio;
        _fitMode = true;
        _cropZoomScale = 1.0;
        _previewZoomScale = 1.0;
        _quarterTurns = 0;
      });

      await _ensureControllerForSegment(insertIndex, seekLocalMs: 0.0);
      await _controller?.play();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video add nahi ho paayi: $e')),
      );
    }
  }

  Future<void> _pickCustomBackgroundFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _customBgImage = File(picked.path);
      _useCustomBgImage = true;
    });
  }

  // ---------------- PRO AUDIO STUDIO METHODS ----------------
  Future<void> _pickPhoneAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac', 'mp4'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;

      final file = File(path);
      final name = result.files.single.name;
      await _audioPlayer.stop();
      await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
      await _audioPlayer.play(DeviceFileSource(file.path));

      if (!mounted) return;
      setState(() {
        _attachedAudioFile = file;
        _selectedAudioLabel = name;
        _isAudioPlaying = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio file select nahi ho payi: $e')),
      );
    }
  }

  Future<void> _extractAudioFromPickedVideo() async {
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;

      final tempDir = await getTemporaryDirectory();
      final outAudioPath =
          '${tempDir.path}/ZapCut_Extracted_${DateTime.now().millisecondsSinceEpoch}.m4a';

      final cmd =
          '-y -i ${_escapeFfArg(picked.path)} -vn -c:a aac -b:a 128k ${_escapeFfArg(outAudioPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();

      if (ReturnCode.isSuccess(rc) && File(outAudioPath).existsSync()) {
        final file = File(outAudioPath);
        await _audioPlayer.stop();
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(file.path));

        if (!mounted) return;
        setState(() {
          _attachedAudioFile = file;
          _selectedAudioLabel = 'Extracted Audio (${picked.name})';
          _isAudioPlaying = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video se audio extract hokar add ho gaya!')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Is video se audio extract nahi ho saka.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio extract error: $e')),
      );
    }
  }

  Future<void> _startMicRecordingWithCountdown() async {
    if (_isRecordingMic || _countdownSec > 0) return;

    final hasPerm = await _audioRecorder.hasPermission();
    if (!hasPerm) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mic permission dein voice record karne ke liye.')),
      );
      return;
    }

    setState(() => _countdownSec = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdownSec > 1) {
        setState(() => _countdownSec--);
      } else {
        timer.cancel();
        setState(() => _countdownSec = 0);
        await _beginActualMicRecord();
      }
    });
  }

  Future<void> _beginActualMicRecord() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final recPath =
          '${tempDir.path}/ZapCut_Voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: recPath,
      );
      if (!mounted) return;
      setState(() {
        _isRecordingMic = true;
        _selectedAudioLabel = 'Recording Mic...';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mic record start nahi hua: $e')),
      );
    }
  }

  Future<void> _stopMicRecording() async {
    if (!_isRecordingMic) return;
    try {
      final path = await _audioRecorder.stop();
      if (!mounted) return;
      setState(() => _isRecordingMic = false);

      if (path != null && File(path).existsSync()) {
        final file = File(path);
        await _audioPlayer.stop();
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(file.path));

        setState(() {
          _attachedAudioFile = file;
          _selectedAudioLabel = 'Mic Voiceover (Recorded)';
          _isAudioPlaying = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRecordingMic = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Recording save error: $e')),
      );
    }
  }

  void _previewCursorDuringDrag(double globalMs) {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);
    setState(() {
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
    });
  }

  Future<void> _commitSeekToCursor(double globalMs, {bool selectSegment = false}) async {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);

    setState(() {
      _cursorMs = clamped;
      if (selectSegment) {
        _selectedSegmentIndex = loc.index;
      }
    });

    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
  }

  Future<void> _selectSegmentAtIndex(int index) async {
    if (index < 0 || index >= _segments.length) return;
    await _controller?.pause();
    final startGlobal = _timelineOffsetOfSegmentStart(index);
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = startGlobal;
    });
    await _ensureControllerForSegment(index, seekLocalMs: _segments[index].startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle + se video add karein.')),
      );
      return;
    }

    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final cutLocalMs = loc.localMs;

    if ((cutLocalMs - seg.startMs) < 250 || (seg.endMs - cutLocalMs) < 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cursor ko clip ke andar rakhein jahan cut/split karna hai.')),
      );
      return;
    }

    final firstPart = _ClipSegment(
      id: '${seg.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutLocalMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    final secondPart = _ClipSegment(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutLocalMs,
      endMs: seg.endMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
    });
  }

  Future<void> _cutMiddleSliceAtCursor({double sliceMs = 1500.0}) async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final half = sliceMs * 0.5;
    final cutStart = (loc.localMs - half).clamp(seg.startMs, seg.endMs);
    final cutEnd = (loc.localMs + half).clamp(seg.startMs, seg.endMs);

    if ((cutStart - seg.startMs) < 250 || (seg.endMs - cutEnd) < 250) {
      await _splitAtCursor();
      return;
    }

    final leftPart = _ClipSegment(
      id: '${seg.id}_cutL_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutStart,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    final rightPart = _ClipSegment(
      id: '${seg.id}_cutR_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutEnd,
      endMs: seg.endMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    await _controller?.pause();
    setState(() {
      _segments.replaceRange(idx, idx + 1, [leftPart, rightPart]);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: rightPart.startMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${(sliceMs / 1000).toStringAsFixed(1)}s unwanted part cut ho gaya!')),
    );
  }

  Future<void> _deleteSelectedSegment() async {
    if (_segments.isEmpty) return;
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);

    await _controller?.pause();
    setState(() {
      _segments.removeAt(idx);
      if (_segments.isEmpty) {
        _selectedSegmentIndex = 0;
        _cursorMs = 0.0;
        _loadedFilePath = null;
        _previewZoomScale = 1.0;
      } else {
        _selectedSegmentIndex = idx.clamp(0, _segments.length - 1);
        _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
      }
      _showToolDrawer = false;
    });

    if (_segments.isNotEmpty) {
      await _ensureControllerForSegment(
        _selectedSegmentIndex,
        seekLocalMs: _segments[_selectedSegmentIndex].startMs,
      );
    } else {
      await _controller?.dispose();
      _controller = null;
    }
  }

  Future<void> _setTrimInAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final nextStart = loc.localMs
        .clamp(0.0, (seg.endMs - 250).clamp(0.0, seg.sourceDurationMs))
        .toDouble();

    setState(() {
      seg.startMs = nextStart;
      _selectedSegmentIndex = idx;
      _cursorMs = _timelineOffsetOfSegmentStart(idx);
    });
    await _controller?.seekTo(Duration(milliseconds: nextStart.round()));
  }

  Future<void> _setTrimOutAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final nextEnd = loc.localMs
        .clamp((seg.startMs + 250).clamp(0.0, seg.sourceDurationMs), seg.sourceDurationMs)
        .toDouble();

    setState(() {
      seg.endMs = nextEnd;
      _selectedSegmentIndex = idx;
      _cursorMs = (_timelineOffsetOfSegmentStart(idx) + seg.durationMs)
          .clamp(0.0, _totalTimelineMs)
          .toDouble();
    });
  }

  void _selectPresetTrack(String trackName) {
    setState(() {
      _attachedAudioFile = null;
      _selectedAudioLabel = trackName;
      _isAudioPlaying = false;
    });
  }

  Future<void> _toggleAudioPlayPause() async {
    if (_selectedAudioLabel == null) return;
    if (_isAudioPlaying) {
      await _audioPlayer.pause();
      setState(() => _isAudioPlaying = false);
    } else {
      if (_attachedAudioFile != null && _attachedAudioFile!.existsSync()) {
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(_attachedAudioFile!.path));
      }
      setState(() => _isAudioPlaying = true);
    }
  }

  Future<void> _removeAudio() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _attachedAudioFile = null;
      _selectedAudioLabel = null;
      _activeEmotionSoundTag = '';
      _isAudioPlaying = false;
    });
  }

  ({int width, int height}) _resolveTargetDimensions() {
    final int baseShortSide = _selectedExportRes == '1080p' ? 1080 : 720;
    final double r = (_selectedRatio.ratio > 0 && _selectedRatio.ratio.isFinite)
        ? _selectedRatio.ratio
        : (9 / 16);

    int w;
    int h;
    if (r >= 1.0) {
      h = baseShortSide;
      w = (h * r).round();
    } else {
      w = baseShortSide;
      h = (w / r).round();
    }

    if (w.isOdd) w += 1;
    if (h.isOdd) h += 1;
    return (width: w, height: h);
  }

  String _escapeFfArg(String value) {
    return '"${value.replaceAll('"', '\\"')}"';
  }

  String _buildFfVideoFilterChain(String scaleFilter) {
    final parts = <String>[scaleFilter, 'fps=$_selectedExportFps'];
    if (_quarterTurns == 1) parts.add('transpose=1');
    if (_quarterTurns == 2) parts.add('hflip,vflip');
    if (_quarterTurns == 3) parts.add('transpose=2');
    if (_flipHorizontal) parts.add('hflip');
    if (_flipVertical) parts.add('vflip');

    final filterName = _filters[_selectedFilterIndex].name;
    final eqBri = ((_brightnessOffset / 100.0) +
            (_voicePresets[_selectedVoiceIndex].brightnessShift / 100.0))
        .clamp(-0.6, 0.6)
        .toStringAsFixed(3);

    double sat = 1.0;
    double con = 1.0;
    if (filterName == 'Crisp Pop') {
      con = 1.18;
      sat = 1.22;
    } else if (filterName == 'Pink Glow') {
      sat = 1.25;
      con = 1.06;
    } else if (filterName == 'Warm Reel' || filterName == 'Golden Flash' || filterName == 'Sunset Glow') {
      sat = 1.20;
      con = 1.08;
    } else if (filterName == 'Moody') {
      con = 1.12;
      sat = 0.85;
    } else if (filterName == 'Cyber Neon') {
      sat = 1.35;
      con = 1.12;
    } else if (filterName == 'Vintage Film' || filterName == 'Sepia Story') {
      sat = 0.65;
      con = 1.05;
    } else if (filterName == 'Dramatic B&W') {
      sat = 0.0;
      con = 1.22;
    }

    parts.add('eq=brightness=$eqBri:contrast=$con:saturation=$sat');
    return parts.join(',');
  }

  Future<void> _openExportSheet() async {
    if (_segments.isEmpty || _isSaving) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141822),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final dims = _resolveTargetDimensions();
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Export Settings',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        'Canvas ${_selectedRatio.shortTag} (${dims.width}x${dims.height})',
                        style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Resolution', style: TextStyle(color: Colors.white70)),
                      DropdownButton<String>(
                        value: _selectedExportRes,
                        dropdownColor: const Color(0xFF1E2433),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: '720p', child: Text('720p >')),
                          DropdownMenuItem(value: '1080p', child: Text('1080p >')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setModalState(() => _selectedExportRes = v);
                          setState(() => _selectedExportRes = v);
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Frame Rate', style: TextStyle(color: Colors.white70)),
                      DropdownButton<int>(
                        value: _selectedExportFps,
                        dropdownColor: const Color(0xFF1E2433),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: 30, child: Text('30fps >')),
                          DropdownMenuItem(value: 60, child: Text('60fps >')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setModalState(() => _selectedExportFps = v);
                          setState(() => _selectedExportFps = v);
                        },
                      ),
                    ],
                  ),
                  if (_selectedAudioLabel != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Added Audio', style: TextStyle(color: Colors.white70)),
                        Flexible(
                          child: Text(
                            _selectedAudioLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Format', style: TextStyle(color: Colors.white70)),
                      Text('MP4', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimated size', style: TextStyle(color: Colors.white70)),
                      Text(
                        _estimateExportSizeMb(),
                        style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _saveToGallery();
                      },
                      child: const Text('EXPORT', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Future<void> _saveToGallery() async {
    if (_segments.isEmpty || _isSaving) return;
    final wasPlaying = _controller?.value.isPlaying ?? false;
    await _controller?.pause();
    await _audioPlayer.pause();

    final targetRatio = _selectedRatio;
    final dims = _resolveTargetDimensions();
    final tempDir = await getTemporaryDirectory();
    final outPath =
        '${tempDir.path}/ZapCut_${targetRatio.shortTag.replaceAll(':', 'x')}_${dims.width}x${dims.height}_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final scaleFilter = _fitMode
        ? 'scale=${dims.width}:${dims.height}:force_original_aspect_ratio=decrease,pad=${dims.width}:${dims.height}:(ow-iw)/2:(oh-ih)/2:black'
        : 'scale=${dims.width}:${dims.height}:force_original_aspect_ratio=increase,crop=${dims.width}:${dims.height}';
    final vfChain = _buildFfVideoFilterChain(scaleFilter);

    final hasCustomAudioFile = _attachedAudioFile != null && _attachedAudioFile!.existsSync();
    final bgGain = (_bgMusicVolumePercent / 100.0).clamp(0.0, 1.5).toStringAsFixed(2);
    final clipGain = (_volumePercent / 100.0).clamp(0.0, 2.0).toStringAsFixed(2);

    final validSegments = _segments.where((s) => s.file.existsSync()).toList();
    if (validSegments.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video file phone mein nahi mili, dobara add karein.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _exportStatusText = '${targetRatio.shortTag} (${dims.width}x${dims.height})...';
    });

    try {
      final partPaths = <String>[];
      for (int i = 0; i < validSegments.length; i++) {
        final seg = validSegments[i];
        final startSec = (seg.startMs / 1000.0).clamp(0.0, 86400.0).toStringAsFixed(3);
        final durSec = (seg.durationMs / 1000.0).clamp(0.2, 86400.0).toStringAsFixed(3);
        final partPath = '${tempDir.path}/ZapCut_part_${i}_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final muteSeg = seg.isMuted || _volumePercent <= 0;

        final partCmd = muteSeg
            ? '-y -ss $startSec -t $durSec -i ${_escapeFfArg(seg.file.path)} '
                '-f lavfi -t $durSec -i anullsrc=channel_layout=stereo:sample_rate=44100 '
                '-vf "$vfChain" '
                '-map 0:v:0 -map 1:a:0 -shortest '
                '-c:v mpeg4 -q:v 3 -pix_fmt yuv420p -c:a aac -b:a 128k ${_escapeFfArg(partPath)}'
            : '-y -ss $startSec -t $durSec -i ${_escapeFfArg(seg.file.path)} '
                '-vf "$vfChain" '
                '-af "volume=$clipGain" '
                '-c:v mpeg4 -q:v 3 -pix_fmt yuv420p -c:a aac -b:a 128k ${_escapeFfArg(partPath)}';

        final partSession = await FFmpegKit.execute(partCmd);
        final partRc = await partSession.getReturnCode();
        if (!ReturnCode.isSuccess(partRc) || !File(partPath).existsSync()) {
          final logs = await partSession.getAllLogsAsString();
          throw Exception((logs ?? 'Segment render error').split('\n').last);
        }
        partPaths.add(partPath);
      }

      String finalCandidatePath = partPaths.first;
      if (partPaths.length > 1) {
        final concatListFile = File('${tempDir.path}/ZapCut_concat_${DateTime.now().millisecondsSinceEpoch}.txt');
        final lines = partPaths.map((p) => "file '${p.replaceAll("'", "'\\''")}'").join('\n');
        await concatListFile.writeAsString(lines);

        final mergedPath = '${tempDir.path}/ZapCut_merged_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final concatCmd =
            '-y -f concat -safe 0 -i ${_escapeFfArg(concatListFile.path)} '
            '-c:v mpeg4 -q:v 3 -pix_fmt yuv420p -c:a aac -b:a 128k ${_escapeFfArg(mergedPath)}';
        final concatSession = await FFmpegKit.execute(concatCmd);
        final concatRc = await concatSession.getReturnCode();
        if (!ReturnCode.isSuccess(concatRc) || !File(mergedPath).existsSync()) {
          throw Exception('Clips merge nahi ho paye');
        }
        finalCandidatePath = mergedPath;
      }

      // Overlay stickers / text / effects frame agar koi lagaya gaya hai
      final hasVisualOverlays = _addedStickers.isNotEmpty ||
          (_showOverlayText && _textInputController.text.trim().isNotEmpty) ||
          _selectedEffectId != 'none' ||
          _pulseEffectEnabled;

      if (hasVisualOverlays) {
        final overlayPng = await _captureBoundaryPng(_canvasBoundaryKey, pixelRatio: 1.5);
        if (overlayPng != null) {
          final pngFile = File('${tempDir.path}/ZapCut_overlay_${DateTime.now().millisecondsSinceEpoch}.png');
          await pngFile.writeAsBytes(overlayPng);
          final overlaidPath = '${tempDir.path}/ZapCut_ov_${DateTime.now().millisecondsSinceEpoch}.mp4';
          final ovCmd =
              '-y -i ${_escapeFfArg(finalCandidatePath)} -i ${_escapeFfArg(pngFile.path)} '
              '-filter_complex "[1:v]scale=${dims.width}:${dims.height}[ov];[0:v][ov]overlay=0:0:shortest=1[vout]" '
              '-map "[vout]" -map 0:a? -c:v mpeg4 -q:v 3 -pix_fmt yuv420p -c:a copy ${_escapeFfArg(overlaidPath)}';
          final ovSession = await FFmpegKit.execute(ovCmd);
          final ovRc = await ovSession.getReturnCode();
          if (ReturnCode.isSuccess(ovRc) && File(overlaidPath).existsSync()) {
            finalCandidatePath = overlaidPath;
          }
        }
      }

      if (hasCustomAudioFile) {
        final totalDurSec = (_totalTimelineMs / 1000.0).clamp(0.2, 86400.0).toStringAsFixed(3);
        final mixCmd =
            '-y -i ${_escapeFfArg(finalCandidatePath)} '
            '-stream_loop -1 -i ${_escapeFfArg(_attachedAudioFile!.path)} -t $totalDurSec '
            '-filter_complex "[0:a]volume=1.0[va];[1:a]volume=$bgGain[ba];[va][ba]amix=inputs=2:duration=first:dropout_transition=2[aout]" '
            '-map 0:v:0 -map "[aout]" '
            '-c:v mpeg4 -q:v 3 -pix_fmt yuv420p -c:a aac -b:a 128k ${_escapeFfArg(outPath)}';
        final mixSession = await FFmpegKit.execute(mixCmd);
        final mixRc = await mixSession.getReturnCode();
        if (!ReturnCode.isSuccess(mixRc) || !File(outPath).existsSync()) {
          throw Exception('Audio mix render fail hua');
        }
      } else {
        await File(finalCandidatePath).copy(outPath);
      }

      await Gal.putVideo(outPath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Video gallery mein save ho gayi! (${dims.width}x${dims.height} • ${_selectedExportFps}fps • ${targetRatio.shortTag})',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gallery upload/save error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _exportStatusText = '';
        });
      }
      if (wasPlaying) {
        await _controller?.play();
      }
    }
  }

  Future<void> _toggleMuteClip() async {
    if (_segments.isEmpty) return;
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    setState(() {
      seg.isMuted = !seg.isMuted;
    });
    await _applyAudioSettingsToPlayer();
  }

  void _onBottomToolTap(String toolId) {
    if (toolId == 'Split') {
      _splitAtCursor();
      setState(() {
        _activeTool = toolId;
        _showToolDrawer = false;
      });
      return;
    }

    if (toolId == 'Duplicate') {
      _duplicateCurrentClip();
      setState(() {
        _activeTool = toolId;
        _showToolDrawer = false;
      });
      return;
    }

    if (toolId == 'Freeze') {
      _createFreezeAtCursor();
      setState(() {
        _activeTool = toolId;
        _showToolDrawer = false;
      });
      return;
    }

    if (toolId == 'Delete') {
      if (_segments.isNotEmpty) {
        _deleteSelectedSegment();
      } else {
        setState(() {
          _activeTool = toolId;
          _showToolDrawer = !_showToolDrawer;
        });
      }
      return;
    }

    setState(() {
      if (_activeTool == toolId) {
        _showToolDrawer = !_showToolDrawer;
      } else {
        _activeTool = toolId;
        _showToolDrawer = true;
      }
    });
  }

  void _toggleSticker(String id) {
    setState(() {
      if (_addedStickers.contains(id)) {
        _addedStickers.remove(id);
        if (_selectedStickerId == id) {
          _selectedStickerId = _addedStickers.isEmpty ? null : _addedStickers.last;
        }
      } else {
        _addedStickers.add(id);
        _stickerOffsets.putIfAbsent(id, () => Offset.zero);
        _stickerScales.putIfAbsent(id, () => 1.0);
        _selectedStickerId = id;
      }
    });
  }

  // ---------------- PRO AUDIO STUDIO DRAWER ----------------
  Widget _buildProAudioDrawerWidget() {
    final filteredSongs =
        _curatedSongs.where((s) => s.language == _songLangFilter).toList();
    final filteredSfx =
        _sfxItems.where((x) => x.category == _sfxCategoryFilter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.music_note, color: Colors.cyanAccent, size: 16),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                _selectedAudioLabel == null
                    ? 'ZapCut Audio Studio (Hindi • English • Phone MP3 • Voice)'
                    : '♪ $_selectedAudioLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_selectedAudioLabel != null) ...[
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: _toggleAudioPlayPause,
                icon: Icon(
                  _isAudioPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: Colors.greenAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: _removeAudio,
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
              ),
              const SizedBox(width: 6),
            ],
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => setState(() => _showToolDrawer = false),
              icon: const Icon(Icons.close, color: Colors.white54, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ('Songs', Icons.library_music),
              ('My Audio', Icons.folder_open),
              ('SFX', Icons.bolt),
              ('Record', Icons.mic),
            ].map((tab) {
              final active = _audioSubTab == tab.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  avatar: Icon(tab.$2, size: 14, color: active ? Colors.black : Colors.cyanAccent),
                  label: Text(tab.$1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  selected: active,
                  onSelected: (_) => setState(() => _audioSubTab = tab.$1),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        if (_audioSubTab == 'Songs') ...[
          Row(
            children: [
              ChoiceChip(
                label: const Text('🇮🇳 Hindi Tone & Songs', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                selected: _songLangFilter == 'Hindi',
                onSelected: (_) => setState(() => _songLangFilter = 'Hindi'),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('🌐 English Tone & Songs', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                selected: _songLangFilter == 'English',
                onSelected: (_) => setState(() => _songLangFilter = 'English'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filteredSongs.length,
              itemBuilder: (ctx, i) {
                final tr = filteredSongs[i];
                final isSel = _selectedAudioLabel == tr.title;
                return GestureDetector(
                  onTap: () => _selectPresetTrack(tr.title),
                  child: Container(
                    width: 154,
                    margin: const EdgeInsets.only(right: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSel
                          ? tr.accent.withValues(alpha: 0.22)
                          : const Color(0xFF0E1118),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSel ? tr.accent : Colors.white12,
                        width: isSel ? 1.8 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isSel ? Icons.graphic_eq : Icons.music_note,
                              color: tr.accent,
                              size: 15,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                tr.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${tr.mood} • ${tr.durationText}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white60, fontSize: 9.5),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ] else if (_audioSubTab == 'My Audio') ...[
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  onPressed: _pickPhoneAudioFile,
                  icon: const Icon(Icons.audio_file, size: 16),
                  label: const Text(
                    'Phone Se Song / Audio Chunein',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.cyanAccent,
                  side: const BorderSide(color: Colors.cyanAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                onPressed: _extractAudioFromPickedVideo,
                icon: const Icon(Icons.video_file, size: 15),
                label: const Text(
                  'Video Audio',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'MP3, M4A, WAV ya kisi bhi video ka audio nikaal kar apne video mein jodein.',
            style: TextStyle(color: Colors.white54, fontSize: 10),
          ),
        ] else if (_audioSubTab == 'SFX') ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Popular', 'Transition', 'Dramatic', 'Game'].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    selected: _sfxCategoryFilter == cat,
                    onSelected: (_) => setState(() => _sfxCategoryFilter = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filteredSfx.length,
              itemBuilder: (ctx, i) {
                final item = filteredSfx[i];
                final active = _selectedAudioLabel == 'SFX: ${item.name}';
                return GestureDetector(
                  onTap: () => _selectPresetTrack('SFX: ${item.name}'),
                  child: Container(
                    margin: const EdgeInsets.only(right: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? item.color.withValues(alpha: 0.22) : const Color(0xFF0E1118),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? item.color : Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Icon(item.icon, color: item.color, size: 16),
                        const SizedBox(width: 5),
                        Text(
                          item.name,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRecordingMic ? Colors.redAccent : Colors.greenAccent,
                    foregroundColor: _isRecordingMic ? Colors.white : Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  onPressed: _countdownSec > 0
                      ? null
                      : (_isRecordingMic ? _stopMicRecording : _startMicRecordingWithCountdown),
                  icon: Icon(_isRecordingMic ? Icons.stop : Icons.mic, size: 17),
                  label: Text(
                    _countdownSec > 0
                        ? 'Countdown $_countdownSec...'
                        : (_isRecordingMic ? 'Stop Recording' : '3-2-1 Voice Record'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
        Row(
          children: [
            const Text('Song Vol', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
            Expanded(
              child: Slider(
                value: _bgMusicVolumePercent.clamp(0.0, 150.0).toDouble(),
                min: 0.0,
                max: 150.0,
                activeColor: Colors.cyanAccent,
                inactiveColor: Colors.white24,
                onChanged: (v) async {
                  setState(() => _bgMusicVolumePercent = v);
                  await _audioPlayer.setVolume((v / 100.0).clamp(0.0, 1.0));
                },
              ),
            ),
            Text(
              '${_bgMusicVolumePercent.round()}%',
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------- PHOTO & COLLAGE UPGRADED HELPERS ----------------
  Widget _applyBlendOverlay(Widget child, int blendIdx) {
    final spec = _blendModesList[blendIdx.clamp(0, _blendModesList.length - 1)];
    if (blendIdx == 0) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          child: Container(color: spec.tint),
        ),
      ],
    );
  }

  Future<void> _swapCollageSlots() async {
    if (_collageFiles.length < 2) return;
    final idxA = _selectedCollageSlot.clamp(0, _collageFiles.length - 1);
    final idxB = (idxA + 1) % _collageFiles.length;
    setState(() {
      final tmpFile = _collageFiles[idxA];
      _collageFiles[idxA] = _collageFiles[idxB];
      _collageFiles[idxB] = tmpFile;
      if (_freestyleOffsets.length == _collageFiles.length) {
        final tmpOff = _freestyleOffsets[idxA];
        _freestyleOffsets[idxA] = _freestyleOffsets[idxB];
        _freestyleOffsets[idxB] = tmpOff;
      }
      _selectedCollageSlot = idxB;
    });
  }

  Future<void> _replaceSelectedCollagePhoto() async {
    if (_collageFiles.isEmpty) return;
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final idx = _selectedCollageSlot.clamp(0, _collageFiles.length - 1);
    setState(() {
      _collageFiles[idx] = File(picked.path);
    });
  }

  void _deleteSelectedCollagePhoto() {
    if (_collageFiles.isEmpty) return;
    final idx = _selectedCollageSlot.clamp(0, _collageFiles.length - 1);
    setState(() {
      _collageFiles.removeAt(idx);
      if (idx < _freestyleOffsets.length) {
        _freestyleOffsets.removeAt(idx);
      }
      if (_collageFiles.isEmpty) {
        _selectedCollageSlot = 0;
      } else {
        _selectedCollageSlot = idx.clamp(0, _collageFiles.length - 1);
      }
    });
  }

  void _applyMagicSmartLayout() {
    setState(() {
      _collageSmartFit = true;
      _collageGap = 8.0;
      _collageRadius = 12.0;
      if (_collageFiles.length <= 2) {
        _collageLayoutType = 'Grid';
        _collageRatioIndex = 3;
      } else if (_collageFiles.length <= 4) {
        _collageLayoutType = 'Grid';
        _collageRatioIndex = 2;
      } else {
        _collageLayoutType = 'Stitch';
        _collageRatioIndex = 1;
      }
    });
  }

  Future<void> _openPhotoStudioWithPick({bool forcePick = false}) async {
    if (forcePick || _photoFile == null) {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() {
          _photoFile = File(picked.path);
          _photoFilterIndex = 0;
          _photoBlendIndex = 0;
          _photoBrightness = 0.0;
          _photoQuarterTurns = 0;
          _photoFlipH = false;
          _mode = _StudioMode.photo;
        });
      } else if (_photoFile != null && mounted) {
        setState(() => _mode = _StudioMode.photo);
      }
    } else {
      setState(() => _mode = _StudioMode.photo);
    }
  }

  Future<void> _savePhotoStudioImage() async {
    if (_photoFile == null || _isSavingPhoto) return;
    setState(() => _isSavingPhoto = true);
    try {
      final bytes = await _captureBoundaryPng(_photoBoundaryKey, pixelRatio: 3.0);
      if (bytes == null || !mounted) return;
      await Gal.putImageBytes(
        bytes,
        name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pro Photo gallery mein save ho gayi!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Photo save error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  Future<void> _openCollageStudioWithPick({String layout = 'Grid', bool forcePick = false}) async {
    if (forcePick || _collageFiles.isEmpty) {
      final List<XFile> picked = await _picker.pickMultiImage();
      if (picked.isNotEmpty && mounted) {
        final files = picked.take(6).map((x) => File(x.path)).toList();
        setState(() {
          _collageFiles = files;
          _collageLayoutType = layout;
          _selectedCollageSlot = 0;
          _freestyleOffsets
            ..clear()
            ..addAll(List.generate(files.length, (i) => Offset((i % 2 == 0 ? -36.0 : 36.0), (i - 1) * 28.0)));
          _mode = _StudioMode.collage;
        });
      } else if (_collageFiles.isNotEmpty && mounted) {
        setState(() {
          _collageLayoutType = layout;
          _mode = _StudioMode.collage;
        });
      }
    } else {
      setState(() {
        _collageLayoutType = layout;
        _mode = _StudioMode.collage;
      });
    }
  }

  Future<void> _saveCollageImage() async {
    if (_collageFiles.isEmpty || _isSavingCollage) return;
    setState(() => _isSavingCollage = true);
    try {
      final bytes = await _captureBoundaryPng(_collageBoundaryKey, pixelRatio: 3.0);
      if (bytes == null || !mounted) return;
      await Gal.putImageBytes(
        bytes,
        name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collage gallery mein save ho gaya!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Collage save error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSavingCollage = false);
    }
  }

  Widget _buildCleanCanvasCard(_RatioOption sz, bool sel, VoidCallback onTap) {
    final bool isWide = sz.ratio >= 1.0;
    final double boxW = isWide ? 44.0 : (38.0 * sz.ratio).clamp(20.0, 38.0);
    final double boxH = isWide ? (36.0 / sz.ratio).clamp(16.0, 34.0) : 38.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 74,
        height: 78,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF282E3E) : const Color(0xFF1A1E29),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: sel ? Colors.amber : Colors.white12,
            width: sel ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: boxW,
              height: boxH,
              decoration: BoxDecoration(
                color: sel
                    ? Colors.amber.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: sel ? Colors.amber : Colors.white54,
                  width: 1.5,
                ),
              ),
              child: Icon(
                sz.platformIcon,
                size: 14,
                color: sel ? Colors.amber : sz.platformColor,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              sz.shortTag,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: sel ? Colors.amber : Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundLayer({int? overrideIndex}) {
    if (overrideIndex == null && _useCustomBgImage && _customBgImage != null) {
      return Image.file(
        _customBgImage!,
        fit: BoxFit.cover,
      );
    }
    final idx = (overrideIndex ?? _selectedBgIndex).clamp(0, _backgrounds.length - 1);
    final bg = _backgrounds[idx];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bg.colors,
        ),
      ),
    );
  }

  Widget _applyAnimationTransform(Widget child) {
    final t = (_cursorMs / 1000.0);
    double scale = 1.0;
    double dx = 0.0;
    double dy = 0.0;
    double opacity = 1.0;

    final totalSec = (_totalTimelineMs / 1000.0).clamp(0.1, 9999.0);
    final remSec = (totalSec - t).clamp(0.0, totalSec);

    if (t < 0.65) {
      final p = (t / 0.65).clamp(0.0, 1.0);
      if (_selectedInAnim == 'Fade In') {
        opacity = p;
      } else if (_selectedInAnim == 'Slide Up') {
        dy = (1.0 - p) * 32.0;
      } else if (_selectedInAnim == 'Zoom In') {
        scale = 0.75 + (0.25 * p);
      } else if (_selectedInAnim == 'Pop In') {
        scale = 0.5 + (0.5 * p);
      }
    }

    if (remSec < 0.65) {
      final pOut = (remSec / 0.65).clamp(0.0, 1.0);
      if (_selectedOutAnim == 'Fade Out') {
        opacity = math.min(opacity, pOut);
      } else if (_selectedOutAnim == 'Slide Down') {
        dy += (1.0 - pOut) * 32.0;
      } else if (_selectedOutAnim == 'Zoom Out') {
        scale *= 0.8 + (0.2 * pOut);
      } else if (_selectedOutAnim == 'Shrink Out') {
        scale *= 0.65 + (0.35 * pOut);
      }
    }

    if (_selectedComboAnim == 'Zoom Pop') {
      scale *= 1.0 + 0.04 * math.sin(t * 3.0);
    } else if (_selectedComboAnim == 'Swing Combo') {
      dx += 10.0 * math.sin(t * 2.5);
    } else if (_selectedComboAnim == 'Dramatic Push') {
      scale *= 1.0 + 0.05 * ((t * 0.4) % 1.0);
    } else if (_selectedComboAnim == 'Smooth Wave') {
      dy += 8.0 * math.cos(t * 2.8);
    }

    if (_selectedLoopAnim == 'Pulse') {
      scale *= 1.0 + 0.03 * math.sin(t * 5.0);
    } else if (_selectedLoopAnim == 'Shake') {
      dx += 4.0 * math.sin(t * 18.0);
    } else if (_selectedLoopAnim == 'Float') {
      dy += 6.0 * math.sin(t * 2.2);
    } else if (_selectedLoopAnim == 'Heartbeat') {
      final beat = math.pow(math.sin(t * 4.5).abs(), 6).toDouble();
      scale *= 1.0 + 0.06 * beat;
    }

    // Selected Effect transform
    final k = _effectIntensity;
    if (_selectedEffectId == 'jump_zoom') {
      scale *= 1.0 + 0.25 * k * (0.5 + 0.5 * math.sin(t * 6.0));
    } else if (_selectedEffectId == 'slow_zoom') {
      scale *= 1.0 + 0.18 * k * ((t * 0.5) % 1.0);
    } else if (_selectedEffectId == 'zoom_out') {
      scale *= (1.25 - 0.25 * k * ((t * 0.5) % 1.0)).clamp(0.7, 1.5);
    } else if (_selectedEffectId == 'tremble') {
      dx += 5.0 * k * math.sin(t * 28.0);
      dy += 4.0 * k * math.cos(t * 24.0);
    } else if (_selectedEffectId == 'glitch_rgb') {
      dx += 9.0 * k * math.sin(t * 20.0);
    } else if (_selectedEffectId == 'vibrate_fast') {
      dx += 7.0 * k * math.sin(t * 32.0);
    } else if (_selectedEffectId == 'shake_pro') {
      dx += 11.0 * k * math.sin(t * 12.0);
      dy += 7.0 * k * math.cos(t * 10.0);
    } else if (_selectedEffectId == 'twist_wave') {
      dx += 10.0 * k * math.sin(t * 5.0);
      dy += 6.0 * k * math.sin(t * 7.0);
    }

    return Opacity(
      opacity: opacity.clamp(0.1, 1.0),
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.scale(
          scale: scale.clamp(0.4, 2.5),
          child: child,
        ),
      ),
    );
  }

  Widget _applyColorAndAdjust(Widget child) {
    final voice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    final base = _filters[_selectedFilterIndex].matrix ??
        const [
          1, 0, 0, 0, 0,
          0, 1, 0, 0, 0,
          0, 0, 1, 0, 0,
          0, 0, 0, 1, 0,
        ];

    final shift = _brightnessOffset + voice.brightnessShift;
    final adjusted = List<double>.from(base);
    adjusted[4] = adjusted[4] + shift;
    adjusted[9] = adjusted[9] + shift;
    adjusted[14] = adjusted[14] + shift;

    Widget transformed = child;

    if (_quarterTurns != 0) {
      transformed = RotatedBox(
        quarterTurns: _quarterTurns,
        child: transformed,
      );
    }

    if (_flipHorizontal || _flipVertical) {
      transformed = Transform.scale(
        scaleX: _flipHorizontal ? -1.0 : 1.0,
        scaleY: _flipVertical ? -1.0 : 1.0,
        child: transformed,
      );
    }

    final totalZoom = (_previewZoomScale * _cropZoomScale).clamp(0.6, 3.0).toDouble();
    if ((totalZoom - 1.0).abs() > 0.01) {
      transformed = Transform.scale(
        scale: totalZoom,
        child: transformed,
      );
    }

    transformed = _applyAnimationTransform(transformed);

    Widget filtered = ColorFiltered(
      colorFilter: ColorFilter.matrix(adjusted),
      child: transformed,
    );

    if (_selectedEffectId == 'glitch_rgb') {
      filtered = Stack(
        fit: StackFit.expand,
        children: [
          filtered,
          IgnorePointer(
            child: Container(
              color: Colors.cyanAccent.withValues(alpha: 0.14 * _effectIntensity),
            ),
          ),
        ],
      );
    } else if (_selectedEffectId == 'scan_flash') {
      final flashAlpha = (0.25 * _effectIntensity * (0.5 + 0.5 * math.sin(_cursorMs / 120.0)))
          .clamp(0.0, 0.45);
      filtered = Stack(
        fit: StackFit.expand,
        children: [
          filtered,
          IgnorePointer(
            child: Container(color: Colors.white.withValues(alpha: flashAlpha)),
          ),
        ],
      );
    }

    if (_pulseEffectEnabled) {
      filtered = Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.amber.withValues(alpha: 0.8), width: 2),
        ),
        child: filtered,
      );
    }

    return filtered;
  }

  Widget _buildPipOverlay() {
    if (_pipMediaFile == null) return const SizedBox.shrink();

    Widget pipContent;
    if (_pipIsVideo && _pipVideoController != null && _pipVideoController!.value.isInitialized) {
      pipContent = FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _pipVideoController!.value.size.width,
          height: _pipVideoController!.value.size.height,
          child: VideoPlayer(_pipVideoController!),
        ),
      );
    } else {
      pipContent = Image.file(_pipMediaFile!, fit: BoxFit.cover);
    }

    return Positioned.fill(
      child: Center(
        child: Transform.translate(
          offset: _pipOffset,
          child: GestureDetector(
            onPanUpdate: (d) => setState(() => _pipOffset += d.delta),
            child: FractionallySizedBox(
              widthFactor: _pipScale.clamp(0.18, 0.75),
              heightFactor: _pipScale.clamp(0.18, 0.75),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: _pipShowBorder
                      ? Border.all(color: Colors.cyanAccent, width: 2)
                      : null,
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 8),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: pipContent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();

    final hasSeg = _segments.isNotEmpty;
    final seg = hasSeg
        ? _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)]
        : null;

    Widget content;

    if (_activeTool == 'Canvas') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Canvas',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Text(
                '${_selectedRatio.shortTag} • ${_selectedRatio.exportWidth}x${_selectedRatio.exportHeight}',
                style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: const Size(0, 24),
                ),
                onPressed: () => setState(() => _fitMode = !_fitMode),
                child: Text(
                  _fitMode ? 'Fit' : 'Fill',
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showSafeZone = !_showSafeZone),
                icon: Icon(
                  Icons.grid_on,
                  color: _showSafeZone ? Colors.amber : Colors.white38,
                  size: 18,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.check, color: Colors.amber, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _fitMode = !_fitMode),
                  child: Container(
                    width: 66,
                    height: 78,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: _fitMode ? const Color(0xFF282E3E) : const Color(0xFF1A1E29),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _fitMode ? Colors.cyanAccent : Colors.white12,
                        width: _fitMode ? 2.0 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.crop_free,
                          size: 24,
                          color: _fitMode ? Colors.cyanAccent : Colors.white70,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _fitMode ? 'Fit On' : 'Fit',
                          style: TextStyle(
                            color: _fitMode ? Colors.cyanAccent : Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ..._allRatios.map((r) {
                  final sel = _selectedRatio.shortTag == r.shortTag;
                  return _buildCleanCanvasCard(
                    r,
                    sel,
                    () => setState(() {
                      _selectedRatio = r;
                    }),
                  );
                }),
              ],
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Effect') {
      final cats = ['Basic', 'Glitch', 'Vibrate', 'Shake', 'Twist'];
      final items = _effectsList.where((e) => e.category == _effectCategory).toList();
      final activeEff = _effectsList.firstWhere(
        (e) => e.id == _selectedEffectId,
        orElse: () => _effectsList.first,
      );

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Effects: ${activeEff.name}',
                  style: const TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: () => setState(() => _selectedEffectId = 'none'),
                child: const Text('Clear', style: TextStyle(color: Colors.amber, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: cats.map((c) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(c, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    selected: _effectCategory == c,
                    onSelected: (_) => setState(() => _effectCategory = c),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final eff = items[i];
                final sel = _selectedEffectId == eff.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEffectId = eff.id),
                  child: Container(
                    width: 82,
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? eff.color.withValues(alpha: 0.24) : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? eff.color : Colors.white12, width: sel ? 1.8 : 1.0),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(eff.icon, color: eff.color, size: 17),
                        const SizedBox(height: 2),
                        Text(
                          eff.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              const Text('Strength', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
              Expanded(
                child: Slider(
                  value: _effectIntensity.clamp(0.1, 1.5).toDouble(),
                  min: 0.1,
                  max: 1.5,
                  activeColor: Colors.purpleAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _effectIntensity = v),
                ),
              ),
              Text('${(_effectIntensity * 100).round()}%', style: const TextStyle(color: Colors.purpleAccent, fontSize: 10.5)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Cut') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.content_cut, color: Colors.redAccent, size: 15),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUT TOOL — Unwanted Part Kaatein',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Cursor par middle part cut karein ya clip ko split karein',
                      style: TextStyle(color: Colors.white60, fontSize: 10),
                    ),
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasSeg)
            const Text('Pehle + se video add karein.', style: TextStyle(color: Colors.white70, fontSize: 11))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () => _cutMiddleSliceAtCursor(sliceMs: 1500.0),
                    icon: const Icon(Icons.content_cut, size: 14),
                    label: const Text('Cut 1.5s Here', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.amber,
                      side: const BorderSide(color: Colors.amber),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: _splitAtCursor,
                    icon: const Icon(Icons.vertical_split, size: 14),
                    label: const Text('Cut / Split Clip', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: _deleteSelectedSegment,
                    icon: const Icon(Icons.delete_outline, size: 14),
                    label: const Text('Remove Clip', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),
        ],
      );
    } else if (_activeTool == 'Trim') {
      final maxDur = (seg?.sourceDurationMs ?? 15000.0).clamp(500.0, 600000.0).toDouble();
      final startVal = (seg?.startMs ?? 0.0).clamp(0.0, (maxDur - 250.0).clamp(0.0, maxDur)).toDouble();
      final endVal = (seg?.endMs ?? maxDur).clamp((startVal + 250.0).clamp(0.0, maxDur), maxDur).toDouble();

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.straighten, color: Colors.greenAccent, size: 15),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  hasSeg
                      ? 'TRIM TOOL — Start ${_formatSec(startVal)} • End ${_formatSec(endVal)}'
                      : 'TRIM TOOL — Video Add Karein',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasSeg)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyanAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                    ),
                    onPressed: _setTrimInAtCursor,
                    icon: const Icon(Icons.first_page, size: 15),
                    label: const Text('Trim Start Here', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                    ),
                    onPressed: _setTrimOutAtCursor,
                    icon: const Icon(Icons.last_page, size: 15),
                    label: const Text('Trim End Here', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
        ],
      );
    } else if (_activeTool == 'Capture') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.camera, color: Colors.tealAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _lastCaptureInfo.isEmpty
                      ? 'Clean Capture — ${_selectedRatio.shortTag}'
                      : 'Saved: $_lastCaptureInfo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: const Size(0, 28),
                ),
                onPressed: _isCapturing ? null : () => _captureCanvasFrame(saveToGallery: true),
                icon: const Icon(Icons.camera_alt, size: 14),
                label: Text(
                  _isCapturing ? 'Capturing...' : 'Capture Photo',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (_lastCapturedBytes != null)
                Container(
                  width: 54,
                  height: 54,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.tealAccent, width: 1.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image.memory(_lastCapturedBytes!, fit: BoxFit.cover),
                  ),
                ),
              Expanded(
                child: Text(
                  'Selected canvas (${_selectedRatio.shortTag}) ke exact size mein clean photo gallery mein save hoti hai.',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'PIP') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.picture_in_picture_alt, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'PIP (Video / Photo Over Video) — Drag & Resize',
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  minimumSize: const Size(0, 25),
                ),
                onPressed: _pickPipVideo,
                icon: const Icon(Icons.videocam, size: 13),
                label: const Text('PIP Video', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.amber,
                  side: const BorderSide(color: Colors.amber),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  minimumSize: const Size(0, 25),
                ),
                onPressed: _pickPipImage,
                icon: const Icon(Icons.image, size: 13),
                label: const Text('PIP Photo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              if (_pipMediaFile != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _clearPip,
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                ),
              ],
              const SizedBox(width: 4),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Size', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _pipScale.clamp(0.18, 0.75).toDouble(),
                  min: 0.18,
                  max: 0.75,
                  activeColor: Colors.cyanAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _pipScale = v),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: () => setState(() {
                  _pipOffset = const Offset(70, -60);
                  _pipScale = 0.34;
                }),
                child: const Text('Reset', style: TextStyle(color: Colors.amber, fontSize: 11)),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Animation') {
      final listForTab = _animPresets.where((a) => a.category == _animTab).toList();
      final currentSelected = _animTab == 'In'
          ? _selectedInAnim
          : (_animTab == 'Out'
              ? _selectedOutAnim
              : (_animTab == 'Combo' ? _selectedComboAnim : _selectedLoopAnim));

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.animation, color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Animation — In • Out • Combo • Loop',
                  style: TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: ['In', 'Out', 'Combo', 'Loop'].map((tab) {
              final active = _animTab == tab;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(tab, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  selected: active,
                  onSelected: (_) => setState(() => _animTab = tab),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: listForTab.map((preset) {
                final sel = currentSelected == preset.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    avatar: Icon(preset.icon, size: 14, color: sel ? Colors.black : Colors.pinkAccent),
                    label: Text(preset.name, style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (_) => setState(() {
                      if (_animTab == 'In') {
                        _selectedInAnim = preset.id;
                      } else if (_animTab == 'Out') {
                        _selectedOutAnim = preset.id;
                      } else if (_animTab == 'Combo') {
                        _selectedComboAnim = preset.id;
                      } else {
                        _selectedLoopAnim = preset.id;
                      }
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Crop') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.crop, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Crop & Zoom ($_cropPresetTag • ${_cropZoomScale.toStringAsFixed(2)}x)',
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: () => setState(() {
                  _cropZoomScale = 1.0;
                  _cropPresetTag = 'Auto';
                }),
                child: const Text('Reset', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Crop Zoom', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _cropZoomScale.clamp(1.0, 2.5).toDouble(),
                  min: 1.0,
                  max: 2.5,
                  activeColor: Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() {
                    _cropZoomScale = v;
                    _cropPresetTag = 'Custom';
                  }),
                ),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ('Auto', 1.0, _allRatios[1]),
                ('16:9', 1.2, _allRatios[0]),
                ('9:16', 1.15, _allRatios[1]),
                ('1:1', 1.25, _allRatios[2]),
                ('4:5', 1.18, _allRatios[3]),
              ].map((item) {
                final sel = _cropPresetTag == item.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(item.$1, style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (_) => setState(() {
                      _cropPresetTag = item.$1;
                      _cropZoomScale = item.$2;
                      _selectedRatio = item.$3;
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Rotate') {
      final deg = (_quarterTurns * 90) % 360;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rotate_90_degrees_cw, color: Colors.orangeAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Rotate & Flip ($deg°${_flipHorizontal ? ' • H-Flip' : ''}${_flipVertical ? ' • V-Flip' : ''})',
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: () => setState(() {
                  _quarterTurns = 0;
                  _flipHorizontal = false;
                  _flipVertical = false;
                }),
                child: const Text('Reset', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.rotate_left, size: 15, color: Colors.orangeAccent),
                  label: const Text('Left 90°', style: TextStyle(fontSize: 11)),
                  onPressed: _rotate90Left,
                ),
                const SizedBox(width: 6),
                ActionChip(
                  avatar: const Icon(Icons.rotate_right, size: 15, color: Colors.orangeAccent),
                  label: const Text('Right 90°', style: TextStyle(fontSize: 11)),
                  onPressed: _rotate90Right,
                ),
                const SizedBox(width: 6),
                ActionChip(
                  avatar: const Icon(Icons.sync, size: 15, color: Colors.amber),
                  label: const Text('180°', style: TextStyle(fontSize: 11)),
                  onPressed: _rotate180,
                ),
                const SizedBox(width: 6),
                FilterChip(
                  label: const Text('Mirror L/R', style: TextStyle(fontSize: 11)),
                  selected: _flipHorizontal,
                  onSelected: (_) => _toggleFlipHorizontal(),
                ),
                const SizedBox(width: 6),
                FilterChip(
                  label: const Text('Flip U/D', style: TextStyle(fontSize: 11)),
                  selected: _flipVertical,
                  onSelected: (_) => _toggleFlipVertical(),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Voice Effect') {
      final activeVoice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Voice Effect: ${activeVoice.name} (${activeVoice.tag})',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _voicePresets.length,
              itemBuilder: (ctx, i) {
                final vp = _voicePresets[i];
                final sel = _selectedVoiceIndex == i;
                return GestureDetector(
                  onTap: () async {
                    setState(() => _selectedVoiceIndex = i);
                    await _applyAudioSettingsToPlayer();
                  },
                  child: Container(
                    width: 84,
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? Colors.greenAccent.withValues(alpha: 0.22) : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? Colors.greenAccent : Colors.white12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(vp.icon, color: vp.color, size: 18),
                        const SizedBox(height: 2),
                        Text(
                          vp.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              const Text('Clean Clarity', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _voiceClarity,
                  min: 0,
                  max: 100,
                  activeColor: Colors.greenAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _voiceClarity = v),
                ),
              ),
              Text('${_voiceClarity.round()}%', style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Thumbnail') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.add_photo_alternate, color: Colors.orangeAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'ZapCut Pro Thumbnail Studio',
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.cyanAccent,
                  side: const BorderSide(color: Colors.cyanAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  minimumSize: const Size(0, 25),
                ),
                onPressed: _pickThumbnailPhotoFromGallery,
                icon: const Icon(Icons.photo_library, size: 13),
                label: const Text('Gallery Photo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  minimumSize: const Size(0, 25),
                ),
                onPressed: _isSavingThumbnail ? null : _saveThumbnailImage,
                icon: const Icon(Icons.download, size: 13),
                label: Text(
                  _isSavingThumbnail ? 'Saving' : 'Save Thumb',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 5),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _thumbnailSizes.map((sz) {
                final sel = _selectedRatio.shortTag == sz.shortTag;
                return _buildCleanCanvasCard(
                  sz,
                  sel,
                  () => setState(() {
                    _selectedRatio = sz;
                    _thumbnailModeActive = true;
                  }),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _thumbnailTitleController,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Thumbnail headline likhein...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF0E1015),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                  onChanged: (_) => setState(() {
                    _thumbnailModeActive = true;
                    _showThumbnailBanner = true;
                  }),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Box Toggle',
                onPressed: () => setState(() => _thumbnailHighlightBox = !_thumbnailHighlightBox),
                icon: Icon(
                  Icons.highlight_alt,
                  color: _thumbnailHighlightBox ? Colors.amber : Colors.white38,
                  size: 18,
                ),
              ),
              IconButton(
                tooltip: 'Show/Hide',
                onPressed: () => setState(() => _showThumbnailBanner = !_showThumbnailBanner),
                icon: Icon(
                  _showThumbnailBanner ? Icons.visibility : Icons.visibility_off,
                  color: Colors.orangeAccent,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Top', style: TextStyle(fontSize: 10)),
                selected: _thumbnailTitleAlign == Alignment.topLeft,
                onSelected: (_) => setState(() {
                  _thumbnailTitleAlign = Alignment.topLeft;
                  _thumbnailModeActive = true;
                }),
              ),
              const SizedBox(width: 4),
              ChoiceChip(
                label: const Text('Center', style: TextStyle(fontSize: 10)),
                selected: _thumbnailTitleAlign == Alignment.center,
                onSelected: (_) => setState(() {
                  _thumbnailTitleAlign = Alignment.center;
                  _thumbnailModeActive = true;
                }),
              ),
              const SizedBox(width: 4),
              ChoiceChip(
                label: const Text('Bottom', style: TextStyle(fontSize: 10)),
                selected: _thumbnailTitleAlign == Alignment.bottomLeft,
                onSelected: (_) => setState(() {
                  _thumbnailTitleAlign = Alignment.bottomLeft;
                  _thumbnailModeActive = true;
                }),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['CLICKBAIT', 'TRUTH', 'SECRET', 'VS', 'PRO TIP', 'LIVE'].map((badge) {
                      final sel = _thumbnailBadge == badge;
                      return Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: ChoiceChip(
                          label: Text(badge, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                          selected: sel,
                          onSelected: (_) => setState(() {
                            _thumbnailBadge = badge;
                            _thumbnailModeActive = true;
                            _showThumbnailBanner = true;
                          }),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 22,
            child: Slider(
              value: _thumbnailFontSize.clamp(12.0, 24.0).toDouble(),
              min: 12.0,
              max: 24.0,
              activeColor: Colors.orangeAccent,
              inactiveColor: Colors.white24,
              onChanged: (v) => setState(() => _thumbnailFontSize = v),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Magic Director') {
      final plan = _buildMagicDirectorPlan();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Magic Director — कट, ज़ूम, म्यूजिक व स्लो मोशन सुझाव',
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (!hasSeg)
            const Text(
              'वीडियो डालने के लिए नीचे + दबाएं — ZapCut अपने आप सुझाव दिखाएगा।',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: plan.map((item) {
                  return Container(
                    width: 158,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: item.color.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(item.icon, color: item.color, size: 15),
                            const SizedBox(width: 4),
                            Text(
                              _formatSec(item.targetGlobalMs),
                              style: TextStyle(color: item.color, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          item.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: () => _applyDirectorRecommendation(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: item.color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'लागू करें',
                              style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      );
    } else if (_activeTool == 'Mistake Doctor') {
      final issues = _buildMistakeDoctorList();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.healing, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Mistake Doctor — कैमरा, आवाज़ व अनचाहा हिस्सा सुधारें',
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (!hasSeg)
            const Text(
              'जांच के लिए पहले वीडियो जोड़ें।',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: issues.map((iss) {
                  final fixed = _fixedIssueIds.contains(iss.id);
                  return Container(
                    width: 168,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: fixed ? Colors.greenAccent : iss.color.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(iss.icon, color: fixed ? Colors.greenAccent : iss.color, size: 15),
                            const SizedBox(width: 4),
                            Text(
                              iss.category,
                              style: TextStyle(color: fixed ? Colors.greenAccent : iss.color, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          iss.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: () => _fixMistakeWithOneTap(iss),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: fixed ? Colors.greenAccent : iss.color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              fixed ? 'सुधारा गया ✓' : iss.fixLabel,
                              style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      );
    } else if (_activeTool == 'Story Maker') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Story Maker (${_segments.length}/20 क्लिप्स) — शुरुआत, बीच, अंत',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 26),
                ),
                onPressed: _arrangeStoryClipsInOrder,
                icon: const Icon(Icons.auto_awesome, size: 14),
                label: const Text('कहानी सजाएं', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _segments.isEmpty
                ? 'नीचे + दबाकर 10–20 क्लिप्स डालें और एक क्लिक में कहानी क्रम बनाएं।'
                : 'क्रम: ${_segments.map((e) => e.storyRole).join(' → ')}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      );
    } else if (_activeTool == 'Emotion Sound') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mood, color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _activeEmotionSoundTag.isEmpty
                      ? 'Emotion Sound — भावना के अनुसार म्यूजिक व साउंड FX'
                      : 'सक्रिय: $_activeEmotionSoundTag',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _emotionSoundOptions.length,
              itemBuilder: (ctx, i) {
                final opt = _emotionSoundOptions[i];
                final active = _selectedAudioLabel == opt.soundTitle;
                return GestureDetector(
                  onTap: () => _applyEmotionSoundOption(opt),
                  child: Container(
                    width: 118,
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: active ? opt.color.withValues(alpha: 0.22) : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? opt.color : Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(opt.icon, color: opt.color, size: 15),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                opt.emotionLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          opt.soundTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Precut') {
      final maxDur = (seg?.sourceDurationMs ?? 15000.0).clamp(500.0, 600000.0).toDouble();
      final startVal = (seg?.startMs ?? 0.0)
          .clamp(0.0, (maxDur - 250.0).clamp(0.0, maxDur))
          .toDouble();
      final endVal = (seg?.endMs ?? maxDur)
          .clamp((startVal + 250.0).clamp(0.0, maxDur), maxDur)
          .toDouble();
      final keptDurMs = (endVal - startVal).clamp(250.0, maxDur).toDouble();

      Future<void> updateStart(double nextStart) async {
        if (!hasSeg) return;
        final clampedStart = nextStart.clamp(0.0, (endVal - 250.0).clamp(0.0, maxDur)).toDouble();
        setState(() {
          seg!.startMs = clampedStart;
          _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
        });
        await _controller?.seekTo(Duration(milliseconds: clampedStart.round()));
      }

      Future<void> updateEnd(double nextEnd) async {
        if (!hasSeg) return;
        final clampedEnd = nextEnd.clamp((startVal + 250.0).clamp(0.0, maxDur), maxDur).toDouble();
        setState(() {
          seg!.endMs = clampedEnd;
          _cursorMs = (_timelineOffsetOfSegmentStart(_selectedSegmentIndex) + seg.durationMs)
              .clamp(0.0, _totalTimelineMs)
              .toDouble();
        });
        await _controller?.seekTo(Duration(milliseconds: clampedEnd.round()));
      }

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.tune, color: Colors.amber, size: 15),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasSeg
                          ? 'PRE-CUT FINE RANGE • Clip ${_selectedSegmentIndex + 1} (Bachega: ${_formatSec(keptDurMs)})'
                          : 'PRE-CUT — Pehle + se video add karein',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    if (hasSeg)
                      Text(
                        'Range: ${_formatSec(startVal)}  ➔  ${_formatSec(endVal)}  (Total: ${_formatSec(maxDur)})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              if (hasSeg)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    minimumSize: const Size(0, 24),
                    foregroundColor: Colors.white70,
                  ),
                  onPressed: () async {
                    setState(() {
                      seg!.startMs = 0.0;
                      seg.endMs = maxDur;
                      _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
                    });
                    await _controller?.seekTo(Duration.zero);
                  },
                  icon: const Icon(Icons.refresh, size: 13),
                  label: const Text('Reset', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 17),
              ),
            ],
          ),
          if (hasSeg) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F131D),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        '1. LEFT START CUT',
                        style: TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatSec(startVal),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => updateStart(startVal - 500.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('-0.5s', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => updateStart(startVal + 500.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('+0.5s', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _setTrimInAtCursor,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.cyanAccent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Cut To Cursor',
                            style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 24,
                    child: Slider(
                      value: startVal,
                      min: 0.0,
                      max: (endVal - 250.0).clamp(250.0, maxDur).toDouble(),
                      activeColor: Colors.cyanAccent,
                      inactiveColor: Colors.white24,
                      onChanged: (v) => updateStart(v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F131D),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        '2. RIGHT END CUT',
                        style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatSec(endVal),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => updateEnd(endVal - 500.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('-0.5s', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => updateEnd(endVal + 500.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('+0.5s', style: TextStyle(color: Colors.white70, fontSize: 10)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _setTrimOutAtCursor,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.greenAccent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Cut To Cursor',
                            style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 24,
                    child: Slider(
                      value: endVal,
                      min: (startVal + 250.0).clamp(0.0, maxDur).toDouble(),
                      max: maxDur,
                      activeColor: Colors.greenAccent,
                      inactiveColor: Colors.white24,
                      onChanged: (v) => updateEnd(v),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    } else if (_activeTool == 'Volume') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Volume: ${_volumePercent.round()}%${_volumePercent > 100 ? ' (Boost)' : ''}',
                  style: TextStyle(
                    color: _volumePercent > 100 ? Colors.greenAccent : Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Row(
            children: [
              const Text('0%', style: TextStyle(color: Colors.white54, fontSize: 10)),
              Expanded(
                child: Slider(
                  value: _volumePercent.clamp(0.0, 200.0).toDouble(),
                  min: 0.0,
                  max: 200.0,
                  divisions: 40,
                  activeColor: _volumePercent > 100 ? Colors.greenAccent : Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) async {
                    setState(() {
                      _volumePercent = v;
                      if (_currentSegment != null) {
                        _currentSegment!.isMuted = v <= 0.0;
                      }
                    });
                    await _applyAudioSettingsToPlayer();
                  },
                ),
              ),
              const Text('200%', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [0.0, 50.0, 100.0, 150.0, 200.0].map((preset) {
                final sel = (_volumePercent - preset).abs() < 2;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${preset.round()}%', style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (_) async {
                      setState(() {
                        _volumePercent = preset;
                        if (_currentSegment != null) {
                          _currentSegment!.isMuted = preset <= 0.0;
                        }
                      });
                      await _applyAudioSettingsToPlayer();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Speed') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Speed: ${_playbackSpeed.toStringAsFixed(2)}x (${_playbackSpeed < 1.0 ? 'Slow' : (_playbackSpeed > 1.0 ? 'Fast' : 'Normal')})',
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Row(
            children: [
              const Text('0.25x', style: TextStyle(color: Colors.white54, fontSize: 10)),
              Expanded(
                child: Slider(
                  value: _playbackSpeed.clamp(0.25, 3.0).toDouble(),
                  min: 0.25,
                  max: 3.0,
                  divisions: 22,
                  activeColor: Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) async {
                    setState(() => _playbackSpeed = v);
                    await _applyAudioSettingsToPlayer();
                  },
                ),
              ),
              const Text('3.0x', style: TextStyle(color: Colors.amber, fontSize: 10)),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((sp) {
                final sel = (_playbackSpeed - sp).abs() < 0.03;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${sp}x', style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (_) async {
                      setState(() => _playbackSpeed = sp);
                      await _applyAudioSettingsToPlayer();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Filter') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filters (${_filters.length}): ${_filters[_selectedFilterIndex].name}',
                  style: const TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              FilterChip(
                label: const Text('Glow', style: TextStyle(fontSize: 10)),
                selected: _pulseEffectEnabled,
                onSelected: (v) => setState(() => _pulseEffectEnabled = v),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_filters.length, (i) {
                final f = _filters[i];
                final sel = _selectedFilterIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(f.name, style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    onSelected: (_) => setState(() => _selectedFilterIndex = i),
                  ),
                );
              }),
            ),
          ),
          Row(
            children: [
              const Text('Light', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _brightnessOffset,
                  min: -35,
                  max: 35,
                  activeColor: Colors.pinkAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _brightnessOffset = v),
                ),
              ),
              Text(_brightnessOffset.round().toString(), style: const TextStyle(color: Colors.pinkAccent, fontSize: 11)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Background') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _useCustomBgImage && _customBgImage != null
                      ? 'Background: Gallery Image'
                      : 'Backgrounds (${_backgrounds.length}): ${_backgrounds[_selectedBgIndex].name}',
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 28),
                ),
                onPressed: _pickCustomBackgroundFromGallery,
                icon: const Icon(Icons.photo_library, size: 14),
                label: const Text('Gallery', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _backgrounds.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  final active = _useCustomBgImage && _customBgImage != null;
                  return GestureDetector(
                    onTap: _pickCustomBackgroundFromGallery,
                    child: Container(
                      width: 62,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E1015),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: active ? Colors.cyanAccent : Colors.white24,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate, color: Colors.cyanAccent, size: 16),
                          Text('Gallery', style: TextStyle(color: Colors.white, fontSize: 9)),
                        ],
                      ),
                    ),
                  );
                }

                final bgIdx = i - 1;
                final bg = _backgrounds[bgIdx];
                final active = !_useCustomBgImage && _selectedBgIndex == bgIdx;
                return GestureDetector(
                  onTap: () => setState(() {
                    _useCustomBgImage = false;
                    _selectedBgIndex = bgIdx;
                  }),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: bg.colors),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: active ? Colors.amber : Colors.white24,
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        color: Colors.black45,
                        child: Text(
                          bg.name,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Audio') {
      content = _buildProAudioDrawerWidget();
    } else if (_activeTool == 'Sticker') {
      final filteredStickers = _stickerCategory == 'All'
          ? _stickersList
          : _stickersList.where((s) => s.category == _stickerCategory).toList();
      final activeScale = _selectedStickerId != null
          ? (_stickerScales[_selectedStickerId] ?? 1.0).clamp(0.5, 2.4).toDouble()
          : 1.0;

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_emotions_outlined, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Stickers (${_addedStickers.length} active) • Drag & Scale',
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              if (_addedStickers.isNotEmpty)
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                  onPressed: () => setState(() {
                    _addedStickers.clear();
                    _selectedStickerId = null;
                  }),
                  child: const Text('Clear All', style: TextStyle(color: Colors.redAccent, fontSize: 10.5)),
                ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Emoji', 'Badges', 'Icons'].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    selected: _stickerCategory == cat,
                    onSelected: (_) => setState(() => _stickerCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filteredStickers.length,
              itemBuilder: (ctx, idx) {
                final st = filteredStickers[idx];
                final active = _addedStickers.contains(st.id);
                return GestureDetector(
                  onTap: () => _toggleSticker(st.id),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: active ? Colors.amber.withValues(alpha: 0.22) : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedStickerId == st.id
                            ? Colors.cyanAccent
                            : (active ? Colors.amber : Colors.white12),
                        width: _selectedStickerId == st.id ? 1.8 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(st.icon, color: st.color, size: 18),
                        Text(st.label, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 9)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_selectedStickerId != null)
            Row(
              children: [
                const Text('Size', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                Expanded(
                  child: Slider(
                    value: activeScale,
                    min: 0.5,
                    max: 2.4,
                    activeColor: Colors.amber,
                    inactiveColor: Colors.white24,
                    onChanged: (v) {
                      setState(() {
                        _stickerScales[_selectedStickerId!] = v;
                      });
                    },
                  ),
                ),
                Text(
                  '${activeScale.toStringAsFixed(1)}x',
                  style: const TextStyle(color: Colors.amber, fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
        ],
      );
    } else {
      content = Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textInputController,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Text likhein...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF0E1015),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                  onChanged: (_) => setState(() => _showOverlayText = true),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showOverlayText = !_showOverlayText),
                icon: Icon(_showOverlayText ? Icons.visibility : Icons.visibility_off, color: Colors.amber, size: 18),
              ),
              IconButton(
                onPressed: () => setState(() => _textHasBackground = !_textHasBackground),
                icon: Icon(_textHasBackground ? Icons.format_color_fill : Icons.text_format, color: Colors.greenAccent, size: 18),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 24,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _textColors.length,
                    itemBuilder: (ctx, i) {
                      final col = _textColors[i];
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedTextColor = col;
                          _showOverlayText = true;
                        }),
                        child: Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedTextColor == col ? Colors.amber : Colors.white54,
                              width: _selectedTextColor == col ? 2 : 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(
                width: 90,
                child: Slider(
                  value: _textFontSize,
                  min: 12,
                  max: 30,
                  activeColor: Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _textFontSize = v),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: content,
    );
  }

  Widget _buildSegmentFilmStripCard(_ClipSegment seg, bool isSelected, int index, double width) {
    final palette = [
      const Color(0xFF23293A),
      const Color(0xFF2A2438),
      const Color(0xFF1E3036),
    ];
    final baseCol = seg.isFreeze
        ? const Color(0xFF1D2E46)
        : palette[index % palette.length];

    return Container(
      width: width,
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: baseCol,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: isSelected ? Colors.amber : Colors.white24,
          width: isSelected ? 2.2 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            seg.isFreeze ? 'Freeze ${index + 1}' : 'Clip ${index + 1}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: seg.isFreeze ? Colors.cyanAccent : Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (seg.isMuted)
                          const Icon(Icons.volume_off, color: Colors.redAccent, size: 12),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      seg.isMuted ? '${_formatSec(seg.durationMs)} • MUTED' : _formatSec(seg.durationMs),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: seg.isMuted ? Colors.redAccent : Colors.white70,
                        fontSize: 9,
                        fontWeight: seg.isMuted ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 16,
              alignment: Alignment.center,
              color: seg.isFreeze
                  ? Colors.cyanAccent
                  : (isSelected ? Colors.amber : Colors.white24),
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  '||||',
                  style: TextStyle(
                    color: (seg.isFreeze || isSelected) ? Colors.black : Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInShotFilmstripTrack() {
    final hasVideo = _segments.isNotEmpty;
    final totalMs = _totalTimelineMs;
    final safeCursor = totalMs > 0 ? _cursorMs.clamp(0.0, totalMs).toDouble() : 0.0;
    final ratioFraction = totalMs > 0 ? (safeCursor / totalMs).clamp(0.0, 1.0) : 0.0;
    final currentMuted = _isCurrentClipMuted;

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _addVideoClip,
                child: Container(
                  width: 38,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
              if (hasVideo) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: _toggleMuteClip,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 50,
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: currentMuted
                          ? Colors.redAccent.withValues(alpha: 0.22)
                          : const Color(0xFF1A2030),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: currentMuted ? Colors.redAccent : Colors.white24,
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentMuted ? Icons.volume_off : Icons.volume_up,
                          color: currentMuted ? Colors.redAccent : Colors.cyanAccent,
                          size: 18,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentMuted ? 'Muted' : 'Mute Clip',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: currentMuted ? Colors.redAccent : Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Expanded(
                child: LayoutBuilder(
                  builder: (ctx, constraints) {
                    final viewW = constraints.maxWidth.clamp(60.0, 2000.0);
                    const pxPerSec = 34.0;
                    final stripTotalW = hasVideo
                        ? (totalMs / 1000.0 * pxPerSec).clamp(160.0, 14000.0)
                        : viewW;
                    final centerX = viewW * 0.5;
                    final stripLeft = centerX - (ratioFraction * stripTotalW);

                    return GestureDetector(
                      onHorizontalDragStart: hasVideo
                          ? (_) async {
                              _isDraggingTimeline = true;
                              if (_controller != null && _controller!.value.isPlaying) {
                                await _controller!.pause();
                              }
                            }
                          : null,
                      onHorizontalDragUpdate: hasVideo
                          ? (details) {
                              final deltaMs = (-details.delta.dx / stripTotalW) * totalMs;
                              _previewCursorDuringDrag(_cursorMs + deltaMs);
                            }
                          : null,
                      onHorizontalDragEnd: hasVideo
                          ? (_) async {
                              _isDraggingTimeline = false;
                              await _commitSeekToCursor(_cursorMs, selectSegment: true);
                            }
                          : null,
                      child: Container(
                        height: 56,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: const Color(0xFF161A26),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Stack(
                          children: [
                            if (hasVideo)
                              Positioned(
                                left: stripLeft,
                                top: 2,
                                bottom: 2,
                                width: stripTotalW,
                                child: Row(
                                  children: List.generate(_segments.length, (i) {
                                    final seg = _segments[i];
                                    final isSel = i == _selectedSegmentIndex;
                                    final segW = ((seg.durationMs / totalMs) * stripTotalW)
                                        .clamp(60.0, stripTotalW);
                                    return GestureDetector(
                                      onTap: () => _selectSegmentAtIndex(i),
                                      child: _buildSegmentFilmStripCard(seg, isSel, i, segW),
                                    );
                                  }),
                                ),
                              )
                            else
                              const Center(
                                child: Text(
                                  '+ dabakar video add karein',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.white54, fontSize: 11),
                                ),
                              ),
                            if (hasVideo)
                              Positioned(
                                left: centerX - 1.5,
                                top: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: Container(
                                    width: 3,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(2),
                                      boxShadow: const [
                                        BoxShadow(color: Colors.black, blurRadius: 5),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasVideo ? 'Clip ${_selectedSegmentIndex + 1}/${_segments.length}' : '00:00',
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
              Text(
                _formatClock(safeCursor),
                style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatClock(totalMs),
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudioHub() {
    final hasVideoDraft = _segments.isNotEmpty;
    final hasPhotoDraft = _photoFile != null;
    final hasCollageDraft = _collageFiles.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF090C12),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFB800), Color(0xFFFF5A36)],
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.bolt_rounded, color: Colors.black, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'ZapCut',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132A22),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.55)),
                    ),
                    child: const Text(
                      'NO WATERMARK',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141926),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.high_quality_rounded, color: Colors.amber, size: 15),
                        SizedBox(width: 4),
                        Text(
                          '1080p / 60FPS',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A2234), Color(0xFF101521)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'START CREATING',
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Fast cuts, reels & thumbnails—ek hi jagah.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildZapPrimaryModeTile(
                          label: 'Video',
                          sub: hasVideoDraft ? '${_segments.length} clip' : 'Edit & Cut',
                          icon: Icons.movie_creation_rounded,
                          accent: Colors.amber,
                          onTap: () => setState(() => _mode = _StudioMode.video),
                        ),
                        const SizedBox(width: 10),
                        _buildZapPrimaryModeTile(
                          label: 'Photo',
                          sub: 'Enhance',
                          icon: Icons.auto_fix_high_rounded,
                          accent: Colors.cyanAccent,
                          onTap: () => _openPhotoStudioWithPick(forcePick: !hasPhotoDraft),
                        ),
                        const SizedBox(width: 10),
                        _buildZapPrimaryModeTile(
                          label: 'Collage',
                          sub: 'Grid & Mix',
                          icon: Icons.dashboard_customize_rounded,
                          accent: const Color(0xFFFF7A59),
                          onTap: () => _openCollageStudioWithPick(layout: 'Grid', forcePick: !hasCollageDraft),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ZapCut Quick Tools',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildZapQuickActionChip(
                      title: 'Add Video',
                      icon: Icons.video_call_rounded,
                      color: Colors.amber,
                      onTap: _addVideoClip,
                    ),
                    _buildZapQuickActionChip(
                      title: 'Thumbnail',
                      icon: Icons.add_photo_alternate_rounded,
                      color: Colors.orangeAccent,
                      onTap: () => setState(() {
                        _mode = _StudioMode.video;
                        _activeTool = 'Thumbnail';
                        _showToolDrawer = true;
                      }),
                    ),
                    _buildZapQuickActionChip(
                      title: 'Voice FX',
                      icon: Icons.graphic_eq_rounded,
                      color: Colors.greenAccent,
                      onTap: () => setState(() {
                        _mode = _StudioMode.video;
                        _activeTool = 'Voice Effect';
                        _showToolDrawer = true;
                      }),
                    ),
                    _buildZapQuickActionChip(
                      title: 'Story Flow',
                      icon: Icons.auto_stories_rounded,
                      color: Colors.cyanAccent,
                      onTap: () => setState(() {
                        _mode = _StudioMode.video;
                        _activeTool = 'Story Maker';
                        _showToolDrawer = true;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Drafts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    (hasVideoDraft || hasPhotoDraft || hasCollageDraft) ? 'Active' : 'Empty',
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (!hasVideoDraft && !hasPhotoDraft && !hasCollageDraft)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111622),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.layers_clear_outlined, color: Colors.white38, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Koi draft nahi hai — upar Video, Photo ya Collage par tap karke shuru karein.',
                          style: TextStyle(color: Colors.white54, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    if (hasVideoDraft)
                      _buildDraftTile(
                        title: 'Video Project (${_segments.length} clips)',
                        subtitle: '${_formatClock(_totalTimelineMs)} • ${_selectedRatio.shortTag}',
                        icon: Icons.movie_filter_rounded,
                        color: Colors.amber,
                        onTap: () => setState(() => _mode = _StudioMode.video),
                      ),
                    if (hasPhotoDraft)
                      _buildDraftTile(
                        title: 'Photo Project',
                        subtitle: '${_filters[_photoFilterIndex].name} • ${_allRatios[_photoRatioIndex].shortTag}',
                        icon: Icons.image_rounded,
                        color: Colors.cyanAccent,
                        onTap: () => setState(() => _mode = _StudioMode.photo),
                      ),
                    if (hasCollageDraft)
                      _buildDraftTile(
                        title: 'Collage Project (${_collageFiles.length} photos)',
                        subtitle: '$_collageLayoutType • ${_allRatios[_collageRatioIndex].shortTag}',
                        icon: Icons.grid_view_rounded,
                        color: const Color(0xFFFF7A59),
                        onTap: () => setState(() => _mode = _StudioMode.collage),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZapPrimaryModeTile({
    required String label,
    required String sub,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0D111A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accent.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZapQuickActionChip({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF121724),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 7),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraftTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF141824),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoStudioScreen() {
    final ratioOpt = _allRatios[_photoRatioIndex.clamp(0, _allRatios.length - 1)];
    final baseMatrix = _filters[_photoFilterIndex].matrix ??
        const [
          1, 0, 0, 0, 0,
          0, 1, 0, 0, 0,
          0, 0, 1, 0, 0,
          0, 0, 0, 1, 0,
        ];
    final adjusted = List<double>.from(baseMatrix);
    adjusted[4] += _photoBrightness;
    adjusted[9] += _photoBrightness;
    adjusted[14] += _photoBrightness;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0D14),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: const Row(
          children: [
            Text('ZapCut Photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(width: 6),
            Icon(Icons.bolt, color: Colors.amber, size: 16),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Change Photo',
            icon: const Icon(Icons.add_photo_alternate, color: Colors.cyanAccent),
            onPressed: () => _openPhotoStudioWithPick(forcePick: true),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: _photoFile != null ? Colors.amber : Colors.white12,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: (_photoFile != null && !_isSavingPhoto) ? _savePhotoStudioImage : null,
              icon: const Icon(Icons.download, size: 16),
              label: Text(_isSavingPhoto ? 'Saving' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: RepaintBoundary(
                  key: _photoBoundaryKey,
                  child: AspectRatio(
                    aspectRatio: ratioOpt.ratio,
                    child: Container(
                      padding: EdgeInsets.all(_photoFrameBorder),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        color: Colors.black,
                        child: _photoFile == null
                            ? Center(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber,
                                    foregroundColor: Colors.black,
                                  ),
                                  onPressed: () => _openPhotoStudioWithPick(forcePick: true),
                                  icon: const Icon(Icons.add_photo_alternate),
                                  label: const Text('Select Photo', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  _applyBlendOverlay(
                                    ColorFiltered(
                                      colorFilter: ColorFilter.matrix(adjusted),
                                      child: RotatedBox(
                                        quarterTurns: _photoQuarterTurns,
                                        child: Transform.scale(
                                          scaleX: _photoFlipH ? -1.0 : 1.0,
                                          child: Image.file(_photoFile!, fit: BoxFit.contain),
                                        ),
                                      ),
                                    ),
                                    _photoBlendIndex,
                                  ),
                                  if (_photoShowText && _textInputController.text.trim().isNotEmpty)
                                    Center(
                                      child: Transform.translate(
                                        offset: _photoTextOffset,
                                        child: GestureDetector(
                                          onPanUpdate: (d) => setState(() => _photoTextOffset += d.delta),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _textInputController.text.trim(),
                                              style: TextStyle(
                                                color: _photoTextColor,
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF141824),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_blendModesList.length, (i) {
                        final b = _blendModesList[i];
                        final sel = _photoBlendIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            avatar: Icon(b.icon, size: 13, color: sel ? Colors.black : Colors.cyanAccent),
                            label: Text(b.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            selected: sel,
                            onSelected: (_) => setState(() => _photoBlendIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...List.generate(5, (i) {
                          final r = _allRatios[i];
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(r.shortTag, style: const TextStyle(fontSize: 10)),
                              selected: _photoRatioIndex == i,
                              onSelected: (_) => setState(() => _photoRatioIndex = i),
                            ),
                          );
                        }),
                        ActionChip(
                          avatar: const Icon(Icons.rotate_right, size: 14, color: Colors.amber),
                          label: const Text('Rotate', style: TextStyle(fontSize: 10)),
                          onPressed: () => setState(() => _photoQuarterTurns = (_photoQuarterTurns + 1) % 4),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('Mirror', style: TextStyle(fontSize: 10)),
                          selected: _photoFlipH,
                          onSelected: (v) => setState(() => _photoFlipH = v),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('White Frame', style: TextStyle(fontSize: 10)),
                          selected: _photoFrameBorder > 0,
                          onSelected: (v) => setState(() => _photoFrameBorder = v ? 10.0 : 0.0),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('Caption', style: TextStyle(fontSize: 10)),
                          selected: _photoShowText,
                          onSelected: (v) => setState(() => _photoShowText = v),
                        ),
                      ],
                    ),
                  ),
                  if (_photoShowText) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textInputController,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Photo caption likhein...',
                              hintStyle: const TextStyle(color: Colors.white38),
                              filled: true,
                              fillColor: const Color(0xFF0E1015),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ..._textColors.take(4).map((c) => GestureDetector(
                              onTap: () => setState(() => _photoTextColor = c),
                              child: Container(
                                width: 20,
                                height: 20,
                                margin: const EdgeInsets.only(left: 4),
                                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                              ),
                            )),
                      ],
                    ),
                  ],
                  Row(
                    children: [
                      const Text('Light', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      Expanded(
                        child: Slider(
                          value: _photoBrightness,
                          min: -35,
                          max: 35,
                          activeColor: Colors.cyanAccent,
                          inactiveColor: Colors.white24,
                          onChanged: (v) => setState(() => _photoBrightness = v),
                        ),
                      ),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(_filters[i].name, style: const TextStyle(fontSize: 10)),
                            selected: _photoFilterIndex == i,
                            onSelected: (_) => setState(() => _photoFilterIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollageStudioScreen() {
    final ratioOpt = _allRatios[_collageRatioIndex.clamp(0, _allRatios.length - 1)];
    final imgBoxFit = _collageSmartFit ? BoxFit.contain : BoxFit.cover;

    Widget buildCollageBody() {
      if (_collageFiles.isEmpty) {
        return Center(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
            onPressed: () => _openCollageStudioWithPick(layout: _collageLayoutType, forcePick: true),
            icon: const Icon(Icons.collections),
            label: const Text('Select 2-6 Photos', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      }

      if (_collageLayoutType == 'Stitch') {
        return Padding(
          padding: EdgeInsets.all(_collageGap),
          child: Column(
            children: List.generate(_collageFiles.length, (i) {
              final isSel = _selectedCollageSlot == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCollageSlot = i),
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: _collageGap * 0.6),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(_collageRadius),
                      border: Border.all(
                        color: isSel ? Colors.cyanAccent : Colors.white24,
                        width: isSel ? 2.2 : 1.0,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular((_collageRadius - 1).clamp(0, 30)),
                      child: Image.file(_collageFiles[i], fit: imgBoxFit),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }

      if (_collageLayoutType == 'Freestyle') {
        return Stack(
          children: List.generate(_collageFiles.length, (i) {
            final off = i < _freestyleOffsets.length ? _freestyleOffsets[i] : Offset.zero;
            final isSel = _selectedCollageSlot == i;
            return Center(
              child: Transform.translate(
                offset: off,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCollageSlot = i),
                  onPanUpdate: (d) {
                    setState(() {
                      _selectedCollageSlot = i;
                      if (i < _freestyleOffsets.length) {
                        _freestyleOffsets[i] += d.delta;
                      }
                    });
                  },
                  child: Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(_collageRadius),
                      border: Border.all(
                        color: isSel ? Colors.cyanAccent : Colors.white,
                        width: isSel ? 2.5 : 2.0,
                      ),
                      boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8)],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular((_collageRadius - 2).clamp(0, 30)),
                      child: Image.file(_collageFiles[i], fit: imgBoxFit),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      }

      final cols = _collageFiles.length <= 2 ? 2 : (_collageFiles.length <= 4 ? 2 : 3);
      return Padding(
        padding: EdgeInsets.all(_collageGap),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: _collageGap,
            mainAxisSpacing: _collageGap,
          ),
          itemCount: _collageFiles.length,
          itemBuilder: (ctx, idx) {
            final isSel = _selectedCollageSlot == idx;
            return GestureDetector(
              onTap: () => setState(() => _selectedCollageSlot = idx),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(_collageRadius),
                  border: Border.all(
                    color: isSel ? Colors.cyanAccent : Colors.white24,
                    width: isSel ? 2.2 : 1.0,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular((_collageRadius - 1).clamp(0, 30)),
                  child: Image.file(_collageFiles[idx], fit: imgBoxFit),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0D14),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: Row(
          children: [
            const Text('ZapCut Collage', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _applyMagicSmartLayout,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_fix_high, color: Colors.amber, size: 12),
                    SizedBox(width: 3),
                    Text('Smart Fit', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pick Photos',
            icon: const Icon(Icons.add_photo_alternate, color: Colors.cyanAccent),
            onPressed: () => _openCollageStudioWithPick(layout: _collageLayoutType, forcePick: true),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: _collageFiles.isNotEmpty ? Colors.amber : Colors.white12,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: (_collageFiles.isNotEmpty && !_isSavingCollage) ? _saveCollageImage : null,
              icon: const Icon(Icons.download, size: 16),
              label: Text(_isSavingCollage ? 'Saving' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: RepaintBoundary(
                  key: _collageBoundaryKey,
                  child: AspectRatio(
                    aspectRatio: ratioOpt.ratio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _applyBlendOverlay(
                        Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildBackgroundLayer(overrideIndex: _collageBgIndex),
                            buildCollageBody(),
                          ],
                        ),
                        _collageBlendIndex,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF10141E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildCollageActionBtn(Icons.swap_horiz, 'Swap', Colors.cyanAccent, _swapCollageSlots),
                  _buildCollageActionBtn(
                    Icons.crop_free,
                    _collageSmartFit ? 'Smart Fit' : 'Full Crop',
                    Colors.amber,
                    () => setState(() => _collageSmartFit = !_collageSmartFit),
                  ),
                  _buildCollageActionBtn(
                    Icons.rotate_90_degrees_cw,
                    'Rotate',
                    Colors.orangeAccent,
                    () => setState(() => _collageBgIndex = (_collageBgIndex + 1) % _backgrounds.length),
                  ),
                  _buildCollageActionBtn(Icons.find_replace, 'Replace', Colors.greenAccent, _replaceSelectedCollagePhoto),
                  _buildCollageActionBtn(Icons.delete_outline, 'Delete', Colors.redAccent, _deleteSelectedCollagePhoto),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF141824),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...['Grid', 'Stitch', 'Freestyle'].map((lt) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(lt, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              selected: _collageLayoutType == lt,
                              onSelected: (_) => setState(() => _collageLayoutType = lt),
                            ),
                          );
                        }),
                        ...List.generate(5, (i) {
                          final r = _allRatios[i];
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(r.shortTag, style: const TextStyle(fontSize: 10)),
                              selected: _collageRatioIndex == i,
                              onSelected: (_) => setState(() => _collageRatioIndex = i),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_blendModesList.length, (i) {
                        final b = _blendModesList[i];
                        final sel = _collageBlendIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            avatar: Icon(b.icon, size: 13, color: sel ? Colors.black : Colors.amber),
                            label: Text(b.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            selected: sel,
                            onSelected: (_) => setState(() => _collageBlendIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  Row(
                    children: [
                      const Text('Gap', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      Expanded(
                        child: Slider(
                          value: _collageGap,
                          min: 0,
                          max: 24,
                          activeColor: Colors.amber,
                          inactiveColor: Colors.white24,
                          onChanged: (v) => setState(() => _collageGap = v),
                        ),
                      ),
                      const Text('Corner', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      Expanded(
                        child: Slider(
                          value: _collageRadius,
                          min: 0,
                          max: 28,
                          activeColor: Colors.cyanAccent,
                          inactiveColor: Colors.white24,
                          onChanged: (v) => setState(() => _collageRadius = v),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _backgrounds.length,
                      itemBuilder: (ctx, i) {
                        final bg = _backgrounds[i];
                        return GestureDetector(
                          onTap: () => setState(() => _collageBgIndex = i),
                          child: Container(
                            width: 46,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: bg.colors),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: _collageBgIndex == i ? Colors.amber : Colors.white24,
                                width: _collageBgIndex == i ? 2 : 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                bg.name,
                                style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollageActionBtn(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF171C2A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 9.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _pipVideoController?.dispose();
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    _textInputController.dispose();
    _thumbnailTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == _StudioMode.hub) {
      return _buildStudioHub();
    }
    if (_mode == _StudioMode.photo) {
      return _buildPhotoStudioScreen();
    }
    if (_mode == _StudioMode.collage) {
      return _buildCollageStudioScreen();
    }

    final isReady =
        !_isSwitchingController && _controller != null && _controller!.value.isInitialized;
    final isPlaying = isReady && _controller!.value.isPlaying;
    final hasAnyMedia = _segments.isNotEmpty || (_useCustomBgImage && _customBgImage != null);
    final showHeadlineBanner =
        _thumbnailModeActive && _showThumbnailBanner && _thumbnailTitleController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () async {
            await _controller?.pause();
            if (!mounted) return;
            setState(() {
              _expandPreview = false;
              _mode = _StudioMode.hub;
            });
          },
        ),
        title: GestureDetector(
          onTap: () => setState(() => _expandPreview = !_expandPreview),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ZapCut',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber),
                ),
                child: Text(
                  _selectedRatio.shortTag,
                  style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                _expandPreview ? Icons.close_fullscreen : Icons.open_in_full,
                size: 15,
                color: Colors.amber,
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: hasAnyMedia ? Colors.amber : Colors.white12,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: (hasAnyMedia && !_isSaving) ? _openExportSheet : null,
              icon: const Icon(Icons.download, size: 17),
              label: Text(
                _isSaving ? 'Exporting' : 'Export',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        child: Column(
          children: [
            Expanded(
              flex: _expandPreview ? 9 : 4,
              child: Center(
                child: RepaintBoundary(
                  key: _canvasBoundaryKey,
                  child: AspectRatio(
                    aspectRatio: _selectedRatio.ratio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildBackgroundLayer(),
                          if (isReady)
                            _applyColorAndAdjust(
                              _fitMode
                                  ? Center(
                                      child: AspectRatio(
                                        aspectRatio: _controller!.value.aspectRatio > 0
                                            ? _controller!.value.aspectRatio
                                            : _selectedRatio.ratio,
                                        child: VideoPlayer(_controller!),
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: _controller!.value.size.width > 0
                                            ? _controller!.value.size.width
                                            : 1080,
                                        height: _controller!.value.size.height > 0
                                            ? _controller!.value.size.height
                                            : 1920,
                                        child: VideoPlayer(_controller!),
                                      ),
                                    ),
                            )
                          else if (!(_useCustomBgImage && _customBgImage != null))
                            Center(
                              child: GestureDetector(
                                onTap: _addVideoClip,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: const Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add_circle_outline, color: Colors.amber, size: 30),
                                      SizedBox(height: 6),
                                      Text(
                                        'Tap + to Add Video',
                                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          _buildPipOverlay(),
                          if (_showSafeZone)
                            IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.amber.withValues(alpha: 0.7), width: 2),
                                ),
                              ),
                            ),
                          if (showHeadlineBanner)
                            Align(
                              alignment: _thumbnailTitleAlign,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    if (_thumbnailTitleAlign == Alignment.topLeft) {
                                      _thumbnailTitleAlign = Alignment.center;
                                    } else if (_thumbnailTitleAlign == Alignment.center) {
                                      _thumbnailTitleAlign = Alignment.bottomLeft;
                                    } else {
                                      _thumbnailTitleAlign = Alignment.topLeft;
                                    }
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: _thumbnailHighlightBox
                                        ? BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.72),
                                            borderRadius: BorderRadius.circular(7),
                                            border: Border.all(color: Colors.orangeAccent, width: 1.4),
                                          )
                                        : null,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.orangeAccent,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            _thumbnailBadge,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            _thumbnailTitleController.text.trim(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: _thumbnailFontSize,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ..._addedStickers.map((stId) {
                            final item = _stickersList.firstWhere(
                              (e) => e.id == stId,
                              orElse: () => _stickersList.first,
                            );
                            final off = _stickerOffsets[stId] ?? Offset.zero;
                            final scale = (_stickerScales[stId] ?? 1.0).clamp(0.5, 2.4).toDouble();
                            final isSel = _selectedStickerId == stId;

                            return Center(
                              child: Transform.translate(
                                offset: off,
                                child: Transform.scale(
                                  scale: scale,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedStickerId = stId),
                                    onPanUpdate: (d) => setState(() {
                                      _selectedStickerId = stId;
                                      _stickerOffsets[stId] = off + d.delta;
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.black38,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSel ? Colors.cyanAccent : Colors.amber,
                                          width: isSel ? 2.0 : 1.3,
                                        ),
                                      ),
                                      child: Icon(item.icon, color: item.color, size: 30),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (_showOverlayText && _textInputController.text.trim().isNotEmpty)
                            Center(
                              child: Transform.translate(
                                offset: _textOffset,
                                child: GestureDetector(
                                  onPanUpdate: (d) => setState(() => _textOffset += d.delta),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: _textHasBackground
                                        ? BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(8),
                                          )
                                        : null,
                                    child: Text(
                                      _textInputController.text.trim(),
                                      style: TextStyle(
                                        color: _selectedTextColor,
                                        fontSize: _textFontSize,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_isSaving)
                            Container(
                              color: Colors.black87,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const CircularProgressIndicator(color: Colors.amber),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Exporting $_exportStatusText...',
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!_expandPreview) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                      color: Colors.amber,
                      size: 38,
                    ),
                    onPressed: () async {
                      if (!isReady) {
                        if (_segments.isNotEmpty) {
                          final loc = _locateAtTimeline(_cursorMs);
                          await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
                          await _controller?.play();
                        }
                        return;
                      }
                      if (_controller!.value.isPlaying) {
                        await _controller!.pause();
                        await _audioPlayer.pause();
                      } else {
                        final loc = _locateAtTimeline(_cursorMs);
                        setState(() => _selectedSegmentIndex = loc.index);
                        await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
                        await _controller!.play();
                        if (_selectedAudioLabel != null &&
                            _attachedAudioFile != null &&
                            _attachedAudioFile!.existsSync()) {
                          await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
                          await _audioPlayer.play(DeviceFileSource(_attachedAudioFile!.path));
                        }
                      }
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
              _buildActiveToolDrawer(),
              _buildInShotFilmstripTrack(),
              const SizedBox(height: 6),
              SizedBox(
                height: 58,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _bottomTools.length,
                  itemBuilder: (ctx, i) {
                    final tool = _bottomTools[i];
                    final isSelected = _activeTool == tool.id && _showToolDrawer;
                    final iconCol = isSelected
                        ? Colors.black
                        : (tool.accentColor ?? Colors.white);

                    return GestureDetector(
                      onTap: () => _onBottomToolTap(tool.id),
                      child: Container(
                        width: 64,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.amber : const Color(0xFF141822),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.amber : Colors.white12,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(tool.icon, size: 19, color: iconCol),
                            const SizedBox(height: 3),
                            Text(
                              tool.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white70,
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
