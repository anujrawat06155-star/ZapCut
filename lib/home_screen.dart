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
  final double defaultStrength;

  const _EffectPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    this.defaultStrength = 0.85,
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
  final IconData icon;
  final Color color;
  final double pitchScale;
  final double brightnessShift;

  const _VoicePreset({
    required this.id,
    required this.name,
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
  final bool isGif;
  final bool isTextBadge;

  const _StickerItem({
    required this.id,
    required this.label,
    required this.category,
    required this.icon,
    required this.color,
    this.isGif = false,
    this.isTextBadge = false,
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

class _ZapCutAudioTrack {
  final String id;
  final String title;
  final String artist;
  final String path;
  final bool isHindi;
  final Duration duration;
  final Duration startOffset;
  final double volumePercent;

  const _ZapCutAudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.path,
    required this.isHindi,
    required this.duration,
    this.startOffset = Duration.zero,
    this.volumePercent = 100.0,
  });

  _ZapCutAudioTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? path,
    bool? isHindi,
    Duration? duration,
    Duration? startOffset,
    double? volumePercent,
  }) {
    return _ZapCutAudioTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      path: path ?? this.path,
      isHindi: isHindi ?? this.isHindi,
      duration: duration ?? this.duration,
      startOffset: startOffset ?? this.startOffset,
      volumePercent: volumePercent ?? this.volumePercent,
    );
  }
}

class _ZapCutLocalAudioScanner {
  static const List<String> _extensions = [
    '.mp3',
    '.m4a',
    '.aac',
    '.wav',
    '.ogg',
    '.flac',
  ];

  static const List<String> _hindiKeywords = [
    'hindi',
    'bollywood',
    'arijit',
    'shreya',
    'jubin',
    'atif',
    'kumar',
    'kishore',
    'lata',
    'rahat',
    'dil',
    'pyar',
    'ishq',
    'jaan',
    'teri',
    'mera',
    'tu',
    'gaana',
    'song',
    'yamla',
    'pagla',
    'diwana',
    'piya',
    'kesariya',
  ];

  static Future<List<_ZapCutAudioTrack>> scanSongs() async {
    final List<_ZapCutAudioTrack> found = [];
    const List<String> folders = [
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Audio',
      '/storage/emulated/0/Recordings',
    ];

    int counter = 0;
    for (final folderPath in folders) {
      final dir = Directory(folderPath);
      if (!await dir.exists()) continue;

      try {
        await for (final entity
            in dir.list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;
          final lower = entity.path.toLowerCase();
          if (!_extensions.any(lower.endsWith)) continue;

          final fileName = entity.path.split(Platform.pathSeparator).last;
          final title = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
          final hindi = _hindiKeywords.any(
            (k) => lower.contains(k) || title.toLowerCase().contains(k),
          );

          counter++;
          found.add(
            _ZapCutAudioTrack(
              id: 'song_${counter}_${DateTime.now().millisecondsSinceEpoch}',
              title: title,
              artist: hindi ? 'Hindi Song' : 'My Music',
              path: entity.path,
              isHindi: hindi,
              duration: const Duration(seconds: 180),
            ),
          );
        }
      } catch (_) {}
    }

    const defaults = [
      _ZapCutAudioTrack(
        id: 'h_1',
        title: 'Dil Yamla Pagla Diwana',
        artist: 'Hindi Song',
        path: '',
        isHindi: true,
        duration: Duration(seconds: 195),
      ),
      _ZapCutAudioTrack(
        id: 'h_2',
        title: 'Dil Se Re',
        artist: 'Hindi Song',
        path: '',
        isHindi: true,
        duration: Duration(seconds: 190),
      ),
      _ZapCutAudioTrack(
        id: 'h_3',
        title: 'Tere Sang Yaara',
        artist: 'Hindi Song',
        path: '',
        isHindi: true,
        duration: Duration(seconds: 210),
      ),
      _ZapCutAudioTrack(
        id: 'h_4',
        title: 'Kesariya Ishq',
        artist: 'Hindi Song',
        path: '',
        isHindi: true,
        duration: Duration(seconds: 185),
      ),
      _ZapCutAudioTrack(
        id: 'h_5',
        title: 'Sufi Lo-Fi Raat',
        artist: 'Hindi Song',
        path: '',
        isHindi: true,
        duration: Duration(seconds: 170),
      ),
      _ZapCutAudioTrack(
        id: 'e_1',
        title: 'Slip And Slide',
        artist: 'English Song',
        path: '',
        isHindi: false,
        duration: Duration(seconds: 220),
      ),
      _ZapCutAudioTrack(
        id: 'e_2',
        title: 'Rise Epic Beat',
        artist: 'English Song',
        path: '',
        isHindi: false,
        duration: Duration(seconds: 169),
      ),
      _ZapCutAudioTrack(
        id: 'e_3',
        title: 'Night Vibes',
        artist: 'English Song',
        path: '',
        isHindi: false,
        duration: Duration(seconds: 205),
      ),
    ];

    for (final d in defaults) {
      if (!found.any((f) => f.title.toLowerCase() == d.title.toLowerCase())) {
        found.add(d);
      }
    }

    return found;
  }
}

class _ClipSegment {
  final String id;
  final File file;
  double sourceDurationMs;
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

class _EditorSnapshot {
  final List<_ClipSegment> segments;
  final int selectedSegmentIndex;
  final double cursorMs;

  const _EditorSnapshot({
    required this.segments,
    required this.selectedSegmentIndex,
    required this.cursorMs,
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
      TextEditingController(text: 'ZapCut');
  final TextEditingController _thumbnailTitleController =
      TextEditingController(text: 'BIG REVEAL!');

  _StudioMode _mode = _StudioMode.hub;

  VideoPlayerController? _controller;
  String? _loadedFilePath;
  bool _isAdvancingSegment = false;
  bool _isDraggingTimeline = false;
  bool _isSeekingNow = false;
  double? _pendingSeekMs;
  DateTime _lastSeekDispatch = DateTime.fromMillisecondsSinceEpoch(0);
  bool _showCenterPlayIndicator = false;

  final Map<String, File> _instantFirstFrameCache = {};
  final Set<String> _extractingFirstFramePaths = {};
  final Map<String, List<File>> _clipThumbnailsCache = {};
  final Set<String> _extractingThumbPaths = {};

  final List<_EditorSnapshot> _undoStack = [];
  final List<_EditorSnapshot> _redoStack = [];

  Uint8List? _lastCapturedBytes;
  bool _isCapturing = false;

  VideoPlayerController? _pipVideoController;
  File? _pipMediaFile;
  bool _pipIsVideo = false;
  Offset _pipOffset = const Offset(70, -60);
  double _pipScale = 0.34;
  bool _pipShowBorder = true;

  String _effectCategory = 'Basic';
  String _selectedEffectId = 'none';
  double _effectIntensity = 0.85;
  double _effectDurationSec = 2.0;
  double _effectStartMs = 0.0;

  String? _selectedStickerId;
  final Set<String> _addedStickers = {};
  final Map<String, Offset> _stickerOffsets = {};
  final Map<String, double> _stickerScales = {};
  File? _importedCustomStickerFile;

  String _animTab = 'In';
  String _selectedInAnim = 'Fade In';
  String _selectedOutAnim = 'Fade Out';
  String _selectedComboAnim = 'Zoom Pop';
  String _selectedLoopAnim = 'Pulse';

  double _cropZoomScale = 1.0;
  int _quarterTurns = 0;
  bool _flipHorizontal = false;
  bool _flipVertical = false;
  double _opacityValue = 1.0;

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;

  bool _thumbnailModeActive = false;
  bool _showThumbnailBanner = true;

  double _previewZoomScale = 1.0;

  String _selectedExportRes = '1080p';
  final int _selectedExportFps = 30;

  // 3 clean tabs only: My Music | Hindi Song | English Song
  String _audioSubTab = 'My Music';
  File? _attachedAudioFile;
  String? _selectedAudioLabel;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 100.0;
  bool _isRecordingMic = false;
  int _countdownSec = 0;
  Timer? _countdownTimer;

  // Multi-track audio list shown as InShot-style waveform bars
  final List<_ZapCutAudioTrack> _addedAudioTracks = [];
  String? _selectedAudioTrackId;
  bool _showAudioTrackToolbar = false;

  File? _photoFile;
  final int _photoFilterIndex = 0;
  final int _photoBlendIndex = 0;
  double _photoBrightness = 0.0;
  int _photoQuarterTurns = 0;
  bool _photoFlipH = false;
  final bool _photoShowText = false;
  final Color _photoTextColor = Colors.white;
  Offset _photoTextOffset = Offset.zero;
  final double _photoFrameBorder = 0.0;
  final int _photoRatioIndex = 0;
  bool _isSavingPhoto = false;

  List<File> _collageFiles = [];
  final int _collageBlendIndex = 0;
  int _selectedCollageSlot = 0;
  bool _collageSmartFit = true;
  double _collageGap = 6.0;
  final double _collageRadius = 10.0;
  final int _collageBgIndex = 0;
  final int _collageRatioIndex = 0;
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

  static const List<String> _effectCategories = [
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
    'Weather',
    'Celebrate',
    'Style',
    'Distort',
  ];

  static const List<_EffectPreset> _effectsList = [
    _EffectPreset(id: 'none', name: 'Original', category: 'Basic', icon: Icons.block, color: Colors.white54, defaultStrength: 0.0),
    _EffectPreset(id: 'jump_zoom', name: 'Jump Zoom', category: 'Basic', icon: Icons.zoom_in, color: Colors.amber),
    _EffectPreset(id: 'slow_zoom', name: 'Slow Zoom', category: 'Basic', icon: Icons.motion_photos_on, color: Colors.cyanAccent),
    _EffectPreset(id: 'zoom_out', name: 'Zoom Out', category: 'Basic', icon: Icons.zoom_out, color: Colors.orangeAccent),
    _EffectPreset(id: 'tremble', name: 'Tremble', category: 'Basic', icon: Icons.vibration, color: Colors.pinkAccent),
    _EffectPreset(id: 'bounce', name: 'Bounce', category: 'Basic', icon: Icons.keyboard_double_arrow_up, color: Colors.lightGreenAccent),
    _EffectPreset(id: 'roll', name: 'Roll', category: 'Basic', icon: Icons.rotate_right, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'glitch_rgb', name: 'RGB Glitch', category: 'Glitch', icon: Icons.bolt, color: Colors.redAccent),
    _EffectPreset(id: 'scan_flash', name: 'Flash Pulse', category: 'Glitch', icon: Icons.flash_on, color: Colors.yellowAccent),
    _EffectPreset(id: 'vhs_shift', name: 'VHS Shift', category: 'Glitch', icon: Icons.tv, color: Colors.cyanAccent),
    _EffectPreset(id: 'ghost', name: 'Ghost', category: 'Glitch', icon: Icons.blur_on, color: Colors.purpleAccent),
    _EffectPreset(id: 'vibrate_fast', name: 'Vibrate', category: 'Vibrate', icon: Icons.sensors, color: Colors.greenAccent),
    _EffectPreset(id: 'beat_punch', name: 'Beat Punch', category: 'Vibrate', icon: Icons.graphic_eq, color: Colors.amber),
    _EffectPreset(id: 'pulse_ring', name: 'Pulse Zoom', category: 'Vibrate', icon: Icons.radio_button_checked, color: Colors.pinkAccent),
    _EffectPreset(id: 'strobe', name: 'Strobe', category: 'Vibrate', icon: Icons.flash_auto, color: Colors.yellowAccent),
    _EffectPreset(id: 'shake_pro', name: 'Shake Pro', category: 'Shake', icon: Icons.waves, color: Colors.purpleAccent),
    _EffectPreset(id: 'earthquake', name: 'Earthquake', category: 'Shake', icon: Icons.crisis_alert, color: Colors.deepOrangeAccent),
    _EffectPreset(id: 'swing_shake', name: 'Swing Shake', category: 'Shake', icon: Icons.swap_horiz, color: Colors.cyanAccent),
    _EffectPreset(id: 'bass', name: 'Bass', category: 'Shake', icon: Icons.speaker, color: Colors.redAccent),
    _EffectPreset(id: 'twist_wave', name: 'Twist Wave', category: 'Twist', icon: Icons.sync, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'skew_warp', name: 'Warp Skew', category: 'Twist', icon: Icons.transform, color: Colors.amber),
    _EffectPreset(id: 'soul', name: 'Soul', category: 'Twist', icon: Icons.auto_awesome, color: Colors.purpleAccent),
    _EffectPreset(id: 'black', name: 'Black', category: 'Fade', icon: Icons.brightness_2, color: Colors.white70),
    _EffectPreset(id: 'blur', name: 'Blur', category: 'Fade', icon: Icons.blur_circular, color: Colors.cyanAccent),
    _EffectPreset(id: 'glass', name: 'Glass', category: 'Fade', icon: Icons.window, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'bw', name: 'B&W', category: 'Film', icon: Icons.monochrome_photos, color: Colors.white70),
    _EffectPreset(id: 'focus', name: 'Focus', category: 'Film', icon: Icons.center_focus_strong, color: Colors.cyanAccent),
    _EffectPreset(id: 'shutter', name: 'Shutter', category: 'Film', icon: Icons.camera, color: Colors.pinkAccent),
    _EffectPreset(id: 'blur_bass', name: 'Bass Blur', category: 'Blur', icon: Icons.blur_linear, color: Colors.redAccent),
    _EffectPreset(id: 'blur_circle', name: 'Circle Blur', category: 'Blur', icon: Icons.lens_blur, color: Colors.cyanAccent),
    _EffectPreset(id: 'beat_zoom', name: 'Beat Zoom', category: 'Beats', icon: Icons.graphic_eq, color: Colors.amber),
    _EffectPreset(id: 'beat_shake', name: 'Beat Shake', category: 'Beats', icon: Icons.vibration, color: Colors.redAccent),
    _EffectPreset(id: 'bright', name: 'Bright', category: 'Analog', icon: Icons.wb_sunny, color: Colors.yellowAccent),
    _EffectPreset(id: 'short_film', name: 'Short Film', category: 'Analog', icon: Icons.movie, color: Colors.amber),
    _EffectPreset(id: 'super_8', name: 'Super 8', category: 'Analog', icon: Icons.theaters, color: Colors.brown),
    _EffectPreset(id: 'split_2', name: 'Split 2x', category: 'Split', icon: Icons.vertical_split, color: Colors.amber),
    _EffectPreset(id: 'split_4', name: 'Split 4x', category: 'Split', icon: Icons.grid_view, color: Colors.greenAccent),
    _EffectPreset(id: 'retro_noise', name: 'Noise', category: 'Retro', icon: Icons.radio, color: Colors.amber),
    _EffectPreset(id: 'retro_bw', name: 'Retro B&W', category: 'Retro', icon: Icons.filter_b_and_w, color: Colors.white70),
    _EffectPreset(id: 'lens_light', name: 'Lens Light', category: 'Lens', icon: Icons.wb_iridescent, color: Colors.yellowAccent),
    _EffectPreset(id: 'lens_invert', name: 'Invert', category: 'Lens', icon: Icons.invert_colors, color: Colors.pinkAccent),
    _EffectPreset(id: 'bling_spark', name: 'Spark', category: 'Bling', icon: Icons.auto_fix_high, color: Colors.amber),
    _EffectPreset(id: 'bling_glow', name: 'Glow', category: 'Bling', icon: Icons.brightness_high, color: Colors.pinkAccent),
    _EffectPreset(id: 'weather_snow', name: 'Snow', category: 'Weather', icon: Icons.ac_unit, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'weather_sunlight', name: 'Sunlight', category: 'Weather', icon: Icons.wb_sunny, color: Colors.orangeAccent),
    _EffectPreset(id: 'cel_neon', name: 'Neon', category: 'Celebrate', icon: Icons.light_mode, color: Colors.purpleAccent),
    _EffectPreset(id: 'cel_fire', name: 'Fire', category: 'Celebrate', icon: Icons.local_fire_department, color: Colors.deepOrangeAccent),
    _EffectPreset(id: 'cinema_bar', name: 'Cinema Bars', category: 'Style', icon: Icons.movie_filter, color: Colors.white),
    _EffectPreset(id: 'motion_blur', name: 'Motion Blur', category: 'Style', icon: Icons.blur_linear, color: Colors.cyanAccent),
    _EffectPreset(id: 'dist_mirror', name: 'Mirror', category: 'Distort', icon: Icons.compare, color: Colors.pinkAccent),
    _EffectPreset(id: 'dist_wave', name: 'Wave', category: 'Distort', icon: Icons.waves, color: Colors.amber),
  ];

  static const List<_ZapCutAudioTrack> _hindiQuickSongs = [
    _ZapCutAudioTrack(
      id: 'hq_1',
      title: 'Dil Yamla Pagla Diwana',
      artist: 'Hindi Song',
      path: '',
      isHindi: true,
      duration: Duration(seconds: 195),
    ),
    _ZapCutAudioTrack(
      id: 'hq_2',
      title: 'Dil Se Re',
      artist: 'Hindi Song',
      path: '',
      isHindi: true,
      duration: Duration(seconds: 190),
    ),
    _ZapCutAudioTrack(
      id: 'hq_3',
      title: 'Tere Sang Yaara',
      artist: 'Hindi Song',
      path: '',
      isHindi: true,
      duration: Duration(seconds: 210),
    ),
    _ZapCutAudioTrack(
      id: 'hq_4',
      title: 'Kesariya Ishq',
      artist: 'Hindi Song',
      path: '',
      isHindi: true,
      duration: Duration(seconds: 185),
    ),
  ];

  static const List<_ZapCutAudioTrack> _englishQuickSongs = [
    _ZapCutAudioTrack(
      id: 'eq_1',
      title: 'Slip And Slide',
      artist: 'English Song',
      path: '',
      isHindi: false,
      duration: Duration(seconds: 220),
    ),
    _ZapCutAudioTrack(
      id: 'eq_2',
      title: 'Rise Epic Beat',
      artist: 'English Song',
      path: '',
      isHindi: false,
      duration: Duration(seconds: 169),
    ),
    _ZapCutAudioTrack(
      id: 'eq_3',
      title: 'Night Vibes',
      artist: 'English Song',
      path: '',
      isHindi: false,
      duration: Duration(seconds: 205),
    ),
  ];

  static const List<_RatioOption> _allRatios = [
    _RatioOption(label: '1:1', shortTag: '1:1', ratio: 1 / 1, exportWidth: 1080, exportHeight: 1080, platformIcon: Icons.crop_square, platformColor: Colors.white),
    _RatioOption(label: '4:5', shortTag: '4:5', ratio: 4 / 5, exportWidth: 864, exportHeight: 1080, platformIcon: Icons.view_agenda, platformColor: Colors.white),
    _RatioOption(label: '9:16', shortTag: '9:16', ratio: 9 / 16, exportWidth: 720, exportHeight: 1280, platformIcon: Icons.play_circle_fill, platformColor: Colors.amber),
    _RatioOption(label: '16:9', shortTag: '16:9', ratio: 16 / 9, exportWidth: 1280, exportHeight: 720, platformIcon: Icons.smart_display, platformColor: Colors.redAccent),
    _RatioOption(label: '3:4', shortTag: '3:4', ratio: 3 / 4, exportWidth: 810, exportHeight: 1080, platformIcon: Icons.portrait, platformColor: Colors.white),
    _RatioOption(label: '4:3', shortTag: '4:3', ratio: 4 / 3, exportWidth: 960, exportHeight: 720, platformIcon: Icons.tv, platformColor: Colors.white),
    _RatioOption(label: '2:3', shortTag: '2:3', ratio: 2 / 3, exportWidth: 720, exportHeight: 1080, platformIcon: Icons.photo, platformColor: Colors.white),
    _RatioOption(label: '3:2', shortTag: '3:2', ratio: 3 / 2, exportWidth: 1080, exportHeight: 720, platformIcon: Icons.camera_alt, platformColor: Colors.white),
    _RatioOption(label: '2.35:1', shortTag: '2.35:1', ratio: 2.35 / 1, exportWidth: 1410, exportHeight: 600, platformIcon: Icons.movie_filter, platformColor: Colors.white),
    _RatioOption(label: '2:1', shortTag: '2:1', ratio: 2.0 / 1, exportWidth: 1280, exportHeight: 640, platformIcon: Icons.panorama_wide_angle, platformColor: Colors.white),
    _RatioOption(label: '1:2', shortTag: '1:2', ratio: 0.5, exportWidth: 640, exportHeight: 1280, platformIcon: Icons.view_day, platformColor: Colors.white),
  ];

  static const List<_AnimPreset> _animPresets = [
    _AnimPreset(id: 'Fade In', name: 'Fade In', category: 'In', icon: Icons.blur_on),
    _AnimPreset(id: 'Slide Up', name: 'Slide Up', category: 'In', icon: Icons.arrow_upward),
    _AnimPreset(id: 'Zoom In', name: 'Zoom In', category: 'In', icon: Icons.zoom_in),
    _AnimPreset(id: 'Fade Out', name: 'Fade Out', category: 'Out', icon: Icons.blur_off),
    _AnimPreset(id: 'Slide Down', name: 'Slide Down', category: 'Out', icon: Icons.arrow_downward),
    _AnimPreset(id: 'Zoom Out', name: 'Zoom Out', category: 'Out', icon: Icons.zoom_out),
    _AnimPreset(id: 'Zoom Pop', name: 'Zoom Pop', category: 'Combo', icon: Icons.auto_awesome),
    _AnimPreset(id: 'Swing Combo', name: 'Swing Combo', category: 'Combo', icon: Icons.swap_horiz),
    _AnimPreset(id: 'Pulse', name: 'Pulse', category: 'Loop', icon: Icons.favorite_border),
    _AnimPreset(id: 'Shake', name: 'Shake', category: 'Loop', icon: Icons.vibration),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
    _FilterPreset(name: 'Pink Glow', matrix: [1.25, 0.04, 0.14, 0, 8, 0.02, 0.96, 0.06, 0, 2, 0.16, 0.04, 1.18, 0, 8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Crisp Pop', matrix: [1.22, 0, 0, 0, 8, 0, 1.18, 0, 0, 8, 0, 0, 1.22, 0, 8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Warm Reel', matrix: [1.26, 0.05, 0, 0, 10, 0, 1.08, 0, 0, 5, 0, 0, 0.86, 0, -5, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Moody', matrix: [0.88, 0, 0, 0, -8, 0, 0.90, 0, 0, -6, 0, 0, 1.10, 0, 5, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Golden Flash', matrix: [1.30, 0.08, 0, 0, 12, 0, 1.15, 0, 0, 6, 0, 0, 0.80, 0, -8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Vintage Film', matrix: [1.12, 0.06, 0.02, 0, 12, 0.04, 1.02, 0.02, 0, 8, 0.02, 0.02, 0.82, 0, -6, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Dramatic B&W', matrix: [0.35, 0.35, 0.35, 0, -6, 0.35, 0.35, 0.35, 0, -6, 0.35, 0.35, 0.35, 0, -6, 0, 0, 0, 1, 0]),
  ];

  static final List<_BackgroundPreset> _backgrounds = List.generate(20, (idx) {
    final num = (idx + 1).toString().padLeft(2, '0');
    const palettes = [
      [Color(0xFF0E1117), Color(0xFF1A202C)],
      [Color(0xFFFF512F), Color(0xFFDD2476)],
      [Color(0xFF1FA2FF), Color(0xFF12D8FA)],
      [Color(0xFF833AB4), Color(0xFFFD1D1D)],
      [Color(0xFF11998E), Color(0xFF38EF7D)],
      [Color(0xFFF7971E), Color(0xFFFFD200)],
      [Color(0xFF2B5876), Color(0xFF4E4376)],
      [Color(0xFF0F2027), Color(0xFF2C5364)],
    ];
    final pair = palettes[idx % palettes.length];
    return _BackgroundPreset(name: 'BG $num', colors: [pair[0], pair[1]]);
  });

  static const List<_VoicePreset> _voicePresets = [
    _VoicePreset(id: 'original', name: 'Clean Raw', icon: Icons.graphic_eq, color: Colors.white, pitchScale: 1.0, brightnessShift: 0.0),
    _VoicePreset(id: 'studio', name: 'Studio Mic', icon: Icons.mic, color: Colors.amber, pitchScale: 1.03, brightnessShift: 4.0),
    _VoicePreset(id: 'radio', name: 'Deep Radio', icon: Icons.radio, color: Colors.cyanAccent, pitchScale: 0.90, brightnessShift: -2.0),
    _VoicePreset(id: 'chipmunk', name: 'High Cute', icon: Icons.face_retouching_natural, color: Colors.pinkAccent, pitchScale: 1.25, brightnessShift: 5.0),
    _VoicePreset(id: 'monster', name: 'Heavy Bass', icon: Icons.speaker, color: Colors.deepOrangeAccent, pitchScale: 0.80, brightnessShift: -3.0),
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
    _StickerItem(id: 'gif_sub', label: 'SUBSCRIBE GIF', category: 'Subscribe', icon: Icons.subscriptions, color: Colors.redAccent, isGif: true),
    _StickerItem(id: 'gif_like', label: 'LIKE & SHARE', category: 'Share', icon: Icons.share, color: Colors.cyanAccent, isGif: true),
    _StickerItem(id: 'gif_love', label: 'LOVE BURST', category: 'Love', icon: Icons.favorite, color: Colors.pinkAccent, isGif: true),
    _StickerItem(id: 'txt_sub', label: 'SUBSCRIBE', category: 'Trending', icon: Icons.play_arrow, color: Colors.redAccent, isTextBadge: true),
    _StickerItem(id: 'txt_new', label: 'NEW POST', category: 'Share', icon: Icons.new_releases, color: Colors.cyanAccent, isTextBadge: true),
    _StickerItem(id: 'fire', label: 'Fire', category: 'Trending', icon: Icons.local_fire_department, color: Colors.deepOrange),
    _StickerItem(id: 'love', label: 'Love', category: 'Love', icon: Icons.favorite, color: Colors.pinkAccent),
    _StickerItem(id: 'crown', label: 'Crown', category: 'Trending', icon: Icons.workspace_premium, color: Colors.amber),
    _StickerItem(id: 'pro', label: 'PRO', category: 'Trending', icon: Icons.verified, color: Colors.cyanAccent),
  ];

  static const List<_ToolButtonSpec> _topTools = [
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.text_fields, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Effect', label: 'Effect', icon: Icons.auto_awesome, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Filter', label: 'Filter', icon: Icons.filter_vintage, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'PIP', label: 'PIP', icon: Icons.picture_in_picture_alt, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Precut', label: 'Precut', icon: Icons.content_cut, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Background', label: 'Background', icon: Icons.wallpaper, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Animation', label: 'Animation', icon: Icons.animation, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'AI Cut', label: 'AI Cut', icon: Icons.auto_fix_high, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Voice Enhance', label: 'Voice FX', icon: Icons.graphic_eq, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Crop', label: 'Crop', icon: Icons.crop, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Switch', label: 'Switch', icon: Icons.swap_horiz, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Enhance', label: 'Enhance', icon: Icons.tune, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Stabilizer', label: 'Stabilizer', icon: Icons.vibration, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Cutout', label: 'Cutout', icon: Icons.content_cut, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Mask', label: 'Mask', icon: Icons.contrast, accentColor: Colors.white),
    _ToolButtonSpec(id: 'Opacity', label: 'Opacity', icon: Icons.opacity, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Rotate', label: 'Rotate', icon: Icons.rotate_90_degrees_cw, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Freeze', label: 'Freeze', icon: Icons.ac_unit, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Capture', label: 'Capture', icon: Icons.camera, accentColor: Colors.tealAccent),
    _ToolButtonSpec(id: 'Reverse', label: 'Reverse', icon: Icons.fast_rewind, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Ease', label: 'Ease', icon: Icons.show_chart, accentColor: Colors.greenAccent),
  ];

  _RatioOption _selectedRatio = _allRatios[2];
  bool _fitMode = true;
  bool _isSaving = false;
  String _exportStatusText = '';

  // Volume kept untouched at 200.0
  double _volumePercent = 200.0;
  double _playbackSpeed = 1.0;

  int _selectedBgIndex = 0;
  File? _customBgImage;
  final bool _useCustomBgImage = false;

  final int _selectedVoiceIndex = 0;

  bool _showOverlayText = false;
  Color _selectedTextColor = Colors.amber;
  final bool _textHasBackground = true;
  final double _textFontSize = 16.0;
  Offset _textOffset = Offset.zero;

  int _selectedFilterIndex = 0;
  final double _brightnessOffset = 0.0;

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

  _ZapCutAudioTrack? get _selectedAudioTrack {
    if (_selectedAudioTrackId == null) return null;
    for (final t in _addedAudioTracks) {
      if (t.id == _selectedAudioTrackId) return t;
    }
    return null;
  }

  double get _totalTimelineMs {
    double sum = 0;
    for (final s in _segments) {
      sum += s.durationMs;
    }
    return sum;
  }

  bool _isSplitContinuityWithPrevious(int index) {
    if (index <= 0 || index >= _segments.length) return false;
    final prev = _segments[index - 1];
    final curr = _segments[index];
    if (prev.file.path != curr.file.path) return false;
    if (prev.isFreeze || curr.isFreeze) return false;
    return (curr.startMs - prev.endMs).abs() < 60.0;
  }

  Future<void> _addTrackToTimeline(_ZapCutAudioTrack chosen) async {
    if (!mounted) return;
    final track = chosen.copyWith(
      id: 'track_${DateTime.now().microsecondsSinceEpoch}',
      startOffset: Duration(milliseconds: _cursorMs.round()),
      volumePercent: _bgMusicVolumePercent,
    );

    setState(() {
      _addedAudioTracks.add(track);
      _selectedAudioTrackId = track.id;
      _selectedAudioLabel = track.title;
      if (track.path.isNotEmpty && File(track.path).existsSync()) {
        _attachedAudioFile = File(track.path);
      }
    });

    if (track.path.isNotEmpty && File(track.path).existsSync()) {
      await _audioPlayer.stop();
      await _audioPlayer
          .setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
      await _audioPlayer.play(DeviceFileSource(track.path));
    }
  }

  Future<void> _openSavedAndHindiSongsPicker({String initialTab = 'All'}) async {
    final chosen = await showModalBottomSheet<_ZapCutAudioTrack>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151822),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ZapCutDeviceSongsSheet(initialFilter: initialTab),
    );

    if (chosen == null) return;
    await _addTrackToTimeline(chosen);
  }

  void _splitSelectedAudioTrack() {
    if (_selectedAudioTrackId == null) return;
    final idx =
        _addedAudioTracks.indexWhere((t) => t.id == _selectedAudioTrackId);
    if (idx == -1) return;

    final curr = _addedAudioTracks[idx];
    final cursorDur = Duration(milliseconds: _cursorMs.round());
    final endDur = curr.startOffset + curr.duration;

    final splitPoint = (cursorDur > curr.startOffset && cursorDur < endDur)
        ? cursorDur
        : curr.startOffset + (curr.duration ~/ 2);

    final left = curr.copyWith(
      id: '${curr.id}_L',
      duration: splitPoint - curr.startOffset,
    );
    final right = curr.copyWith(
      id: '${curr.id}_R_${DateTime.now().millisecondsSinceEpoch}',
      startOffset: splitPoint,
      duration: endDur - splitPoint,
    );

    setState(() {
      _addedAudioTracks.removeAt(idx);
      _addedAudioTracks.insertAll(idx, [left, right]);
      _selectedAudioTrackId = right.id;
    });
  }

  void _deleteSelectedAudioTrack() {
    if (_selectedAudioTrackId == null) return;
    setState(() {
      _addedAudioTracks.removeWhere((t) => t.id == _selectedAudioTrackId);
      _selectedAudioTrackId =
          _addedAudioTracks.isNotEmpty ? _addedAudioTracks.first.id : null;
      if (_addedAudioTracks.isEmpty) {
        _showAudioTrackToolbar = false;
      }
    });
  }

  Future<void> _extractFirstFrameInstant(File videoFile) async {
    final key = videoFile.path;
    if (_instantFirstFrameCache.containsKey(key) ||
        _extractingFirstFramePaths.contains(key)) {
      return;
    }
    _extractingFirstFramePaths.add(key);
    try {
      final tempDir = await getTemporaryDirectory();
      final outPath = '${tempDir.path}/zc_f1_${key.hashCode.abs()}.jpg';
      final cmd =
          '-y -i ${_escapeFfArg(key)} -vframes 1 -vf "scale=96:112:force_original_aspect_ratio=increase,crop=96:112" -q:v 8 ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      final outFile = File(outPath);
      if (ReturnCode.isSuccess(rc) && outFile.existsSync() && mounted) {
        setState(() {
          _instantFirstFrameCache[key] = outFile;
        });
      }
    } catch (_) {
    } finally {
      _extractingFirstFramePaths.remove(key);
    }
  }

  Future<void> _extractClipThumbnailsIfNeeded(File videoFile) async {
    unawaited(_extractFirstFrameInstant(videoFile));
    final key = videoFile.path;
    if (_clipThumbnailsCache.containsKey(key) ||
        _extractingThumbPaths.contains(key)) {
      return;
    }
    _extractingThumbPaths.add(key);
    try {
      final tempDir = await getTemporaryDirectory();
      final prefix = 'zc_th_${key.hashCode.abs()}';
      final outPattern = '${tempDir.path}/${prefix}_%02d.jpg';
      final cmd =
          '-y -i ${_escapeFfArg(key)} -vf "fps=3.0,scale=96:112:force_original_aspect_ratio=increase,crop=96:112" -q:v 7 ${_escapeFfArg(outPattern)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc)) {
        final found = tempDir
            .listSync()
            .whereType<File>()
            .where((f) =>
                f.path.split('/').last.startsWith('${prefix}_') &&
                f.path.endsWith('.jpg') &&
                f.existsSync())
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        if (found.isNotEmpty && mounted) {
          setState(() {
            _clipThumbnailsCache[key] = found.take(40).toList();
          });
        }
      }
    } catch (_) {
    } finally {
      _extractingThumbPaths.remove(key);
    }
  }

  void _pushUndoSnapshot() {
    if (_segments.isEmpty) return;
    _undoStack.add(
      _EditorSnapshot(
        segments: _segments.map((s) => s.clone(newId: s.id)).toList(),
        selectedSegmentIndex: _selectedSegmentIndex,
        cursorMs: _cursorMs,
      ),
    );
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  Future<void> _undoEdit() async {
    if (_undoStack.isEmpty) return;
    _redoStack.add(
      _EditorSnapshot(
        segments: _segments.map((s) => s.clone(newId: s.id)).toList(),
        selectedSegmentIndex: _selectedSegmentIndex,
        cursorMs: _cursorMs,
      ),
    );
    final snap = _undoStack.removeLast();
    setState(() {
      _segments
        ..clear()
        ..addAll(snap.segments);
      _selectedSegmentIndex =
          snap.selectedSegmentIndex.clamp(0, math.max(0, _segments.length - 1));
      _cursorMs = snap.cursorMs.clamp(0.0, _totalTimelineMs).toDouble();
    });
    if (_segments.isNotEmpty) {
      await _ensureControllerForSegment(
        _selectedSegmentIndex,
        seekLocalMs: _segments[_selectedSegmentIndex].startMs,
      );
    }
  }

  Future<void> _redoEdit() async {
    if (_redoStack.isEmpty) return;
    _undoStack.add(
      _EditorSnapshot(
        segments: _segments.map((s) => s.clone(newId: s.id)).toList(),
        selectedSegmentIndex: _selectedSegmentIndex,
        cursorMs: _cursorMs,
      ),
    );
    final snap = _redoStack.removeLast();
    setState(() {
      _segments
        ..clear()
        ..addAll(snap.segments);
      _selectedSegmentIndex =
          snap.selectedSegmentIndex.clamp(0, math.max(0, _segments.length - 1));
      _cursorMs = snap.cursorMs.clamp(0.0, _totalTimelineMs).toDouble();
    });
    if (_segments.isNotEmpty) {
      await _ensureControllerForSegment(
        _selectedSegmentIndex,
        seekLocalMs: _segments[_selectedSegmentIndex].startMs,
      );
    }
  }

  double _effectivePlayerGain() {
    if (_isCurrentClipMuted || _volumePercent <= 0.0) return 0.0;
    return (_volumePercent / 100.0).clamp(0.0, 1.0);
  }

  double _effectiveSpeed() {
    return _playbackSpeed.clamp(0.25, 4.0).toDouble();
  }

  Future<void> _applyAudioSettingsToPlayer() async {
    final gain = _effectivePlayerGain();
    await _controller?.setVolume(gain);
    await _pipVideoController?.setVolume(gain * 0.6);
    await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
    await _controller?.setPlaybackSpeed(_effectiveSpeed());
  }

  Future<void> _toggleMuteCurrentClip() async {
    if (_segments.isEmpty) return;
    final seg = _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
    setState(() {
      seg.isMuted = !seg.isMuted;
    });
    final gain = (seg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);
    await _controller?.setVolume(gain);
  }

  void _flashPlayIndicator() {
    setState(() => _showCenterPlayIndicator = true);
    Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        setState(() => _showCenterPlayIndicator = false);
      }
    });
  }

  Future<void> _togglePlayPauseVideo({bool showIndicator = false}) async {
    if (_segments.isEmpty) {
      await _addVideoClip();
      return;
    }

    if (showIndicator) {
      _flashPlayIndicator();
    }

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final loc = _locateAtTimeline(_cursorMs);
    await _ensureControllerForSegment(
      idx,
      seekLocalMs: loc.localMs,
      shouldSeek: _controller == null || !_controller!.value.isPlaying,
    );

    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    if (ctrl.value.isPlaying) {
      await ctrl.pause();
      await _audioPlayer.pause();
      if (mounted) setState(() {});
    } else {
      await _applyAudioSettingsToPlayer();
      await ctrl.play();
      if (_attachedAudioFile != null && _attachedAudioFile!.existsSync()) {
        await _audioPlayer.resume();
      }
      if (mounted) setState(() {});
    }
  }

  String _formatClock(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999);
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$mins:$secs';
  }

  String _formatRulerSec(double ms) {
    final sec = (ms / 1000).clamp(0, 359999);
    final mins = (sec ~/ 60).toString().padLeft(2, '0');
    final secs = (sec % 60).floor().toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  ({int index, double localMs}) _locateAtTimeline(double globalMs) {
    if (_segments.isEmpty) return (index: 0, localMs: 0.0);
    double acc = 0.0;
    for (int i = 0; i < _segments.length; i++) {
      final seg = _segments[i];
      final nextAcc = acc + seg.durationMs;
      if (globalMs <= nextAcc || i == _segments.length - 1) {
        final offsetInSeg =
            (globalMs - acc).clamp(0.0, seg.durationMs).toDouble();
        final localMs =
            (seg.startMs + offsetInSeg).clamp(seg.startMs, seg.endMs).toDouble();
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

  Future<void> _ensureControllerForSegment(
    int index, {
    double? seekLocalMs,
    bool shouldSeek = true,
  }) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];
    final segGain = (seg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);

    if (_loadedFilePath == seg.file.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      await _controller!.setVolume(segGain);
      await _controller!.setPlaybackSpeed(_effectiveSpeed());
      if (shouldSeek && seekLocalMs != null) {
        final targetMs = seekLocalMs.clamp(seg.startMs, seg.endMs).round();
        await _controller!.seekTo(Duration(milliseconds: targetMs));
      }
      return;
    }

    final oldCtrl = _controller;
    _controller = null;
    _loadedFilePath = null;
    oldCtrl?.removeListener(_onPlayerTick);
    unawaited(oldCtrl?.dispose());

    final ctrl = VideoPlayerController.file(seg.file);
    await ctrl.initialize();
    ctrl.setLooping(false);
    await ctrl.setVolume(segGain);
    await ctrl.setPlaybackSpeed(_effectiveSpeed());
    ctrl.addListener(_onPlayerTick);

    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    _controller = ctrl;
    _loadedFilePath = seg.file.path;

    if (shouldSeek) {
      final rawTarget = seg.isFreeze && seg.freezeAtMs != null
          ? seg.freezeAtMs!
          : (seekLocalMs ?? seg.startMs);
      final targetMs = rawTarget.clamp(seg.startMs, seg.endMs).round();
      await _controller?.seekTo(Duration(milliseconds: targetMs));
    }
    if (mounted) setState(() {});
  }

  void _onPlayerTick() {
    if (!mounted ||
        _isDraggingTimeline ||
        _isAdvancingSegment ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }
    if (_segments.isEmpty) return;

    final isPlaying = _controller!.value.isPlaying;
    if (!isPlaying) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (seg.isFreeze && seg.freezeAtMs != null) {
      final nextCursor = (_cursorMs + 90.0 * _effectiveSpeed())
          .clamp(segStartGlobal, segStartGlobal + seg.durationMs);
      if (nextCursor >= segStartGlobal + seg.durationMs) {
        _advanceToNextSegmentOrStop(idx);
      } else if ((nextCursor - _cursorMs).abs() >= 25.0) {
        setState(() => _cursorMs = nextCursor);
      }
      return;
    }

    if (posMs >= seg.endMs - 8.0) {
      _advanceToNextSegmentOrStop(idx);
      return;
    }

    final currentGlobal =
        (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
            .clamp(0.0, _totalTimelineMs)
            .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 24.0) {
      setState(() {
        _cursorMs = currentGlobal;
      });
    }
  }

  void _advanceToNextSegmentOrStop(int currentIdx) {
    if (_isAdvancingSegment) return;
    _isAdvancingSegment = true;

    final wasPlaying = _controller?.value.isPlaying ?? false;
    if (currentIdx + 1 < _segments.length) {
      final nextIdx = currentIdx + 1;
      final nextSeg = _segments[nextIdx];
      final nextStartGlobal = _timelineOffsetOfSegmentStart(nextIdx);
      final gain = (nextSeg.isMuted || _volumePercent <= 0.0)
          ? 0.0
          : (_volumePercent / 100.0).clamp(0.0, 1.0);

      final isContinuousSameFile = _loadedFilePath == nextSeg.file.path &&
          _controller != null &&
          _controller!.value.isInitialized &&
          !nextSeg.isFreeze &&
          (_controller!.value.position.inMilliseconds - nextSeg.startMs)
                  .abs() <
              250;

      setState(() {
        _selectedSegmentIndex = nextIdx;
        _cursorMs = nextStartGlobal;
      });

      if (isContinuousSameFile) {
        _controller!.setVolume(gain);
        _controller!.setPlaybackSpeed(_effectiveSpeed());
        if (wasPlaying && !_controller!.value.isPlaying) {
          _controller!.play();
        }
        _isAdvancingSegment = false;
      } else if (_loadedFilePath == nextSeg.file.path &&
          _controller != null &&
          _controller!.value.isInitialized) {
        _controller!.setVolume(gain);
        _controller!.setPlaybackSpeed(_effectiveSpeed());
        _controller!
            .seekTo(Duration(milliseconds: nextSeg.startMs.round()))
            .then((_) {
          if (wasPlaying && mounted) {
            _controller?.play();
          }
          _isAdvancingSegment = false;
        });
      } else {
        _ensureControllerForSegment(nextIdx, seekLocalMs: nextSeg.startMs)
            .then((_) {
          if (wasPlaying && mounted) {
            _controller?.play();
          }
          _isAdvancingSegment = false;
        });
      }
    } else {
      _controller?.pause();
      _audioPlayer.pause();
      final firstSeg = _segments.first;
      setState(() {
        _selectedSegmentIndex = 0;
        _cursorMs = 0.0;
      });
      _ensureControllerForSegment(0, seekLocalMs: firstSeg.startMs).then((_) {
        _isAdvancingSegment = false;
      });
    }
  }

  Future<Uint8List?> _captureBoundaryPng(GlobalKey key,
      {double pixelRatio = 2.0}) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _captureCanvasFrame({bool saveToGallery = true}) async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final pngBytes =
          await _captureBoundaryPng(_canvasBoundaryKey, pixelRatio: 2.0);
      if (pngBytes == null || !mounted) return;

      setState(() {
        _lastCapturedBytes = pngBytes;
      });

      if (saveToGallery) {
        await Gal.putImageBytes(
          pngBytes,
          name:
              'ZapCut_${_selectedRatio.shortTag.replaceAll(':', 'x')}_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Photo (${_selectedRatio.shortTag}) gallery mein save ho gayi!')),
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
    await ctrl.setVolume(_effectivePlayerGain() * 0.6);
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
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final copySeg = _segments[idx].clone();
    setState(() {
      _segments.insert(idx + 1, copySeg);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: copySeg.startMs);
  }

  void _rotate90Right() =>
      setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  void _toggleFlipHorizontal() =>
      setState(() => _flipHorizontal = !_flipHorizontal);
  void _toggleFlipVertical() => setState(() => _flipVertical = !_flipVertical);

  Future<void> _createFreezeAtCursor() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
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
      endMs: (freezeFrameMs + freezeDurMs)
          .clamp(freezeFrameMs + 500.0, seg.sourceDurationMs),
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
  }

  Future<void> _addVideoClip() async {
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;

      _pushUndoSnapshot();
      await _controller?.pause();
      final videoFile = File(picked.path);

      unawaited(_extractFirstFrameInstant(videoFile));

      final ctrl = VideoPlayerController.file(videoFile);
      await ctrl.initialize();
      final realDurMs = ctrl.value.duration.inMilliseconds
          .clamp(1000, 600000)
          .toDouble();

      if (!mounted) {
        await ctrl.dispose();
        return;
      }

      final newSeg = _ClipSegment(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        file: videoFile,
        sourceDurationMs: realDurMs,
        startMs: 0.0,
        endMs: realDurMs,
      );

      final insertIndex = _segments.isEmpty
          ? 0
          : (_selectedSegmentIndex.clamp(0, _segments.length - 1) + 1);

      final oldCtrl = _controller;
      _controller = null;
      _loadedFilePath = null;
      oldCtrl?.removeListener(_onPlayerTick);
      unawaited(oldCtrl?.dispose());

      ctrl.setLooping(false);
      await ctrl.seekTo(Duration.zero);
      await ctrl.setVolume(_effectivePlayerGain());
      await ctrl.setPlaybackSpeed(_effectiveSpeed());
      ctrl.addListener(_onPlayerTick);

      setState(() {
        _mode = _StudioMode.video;
        _segments.insert(insertIndex, newSeg);
        _selectedSegmentIndex = insertIndex;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
        _fitMode = true;
        _cropZoomScale = 1.0;
        _previewZoomScale = 1.0;
        _quarterTurns = 0;
        _opacityValue = 1.0;
        _showToolDrawer = false;
        _controller = ctrl;
        _loadedFilePath = videoFile.path;
      });

      unawaited(_extractClipThumbnailsIfNeeded(videoFile));

      await ctrl.play();
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video add nahi ho paayi: $e')),
      );
    }
  }

  Future<void> _pickCustomStickerFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final file = File(picked.path);
    setState(() {
      _importedCustomStickerFile = file;
      _addedStickers.add('custom_import');
      _stickerOffsets.putIfAbsent('custom_import', () => Offset.zero);
      _stickerScales.putIfAbsent('custom_import', () => 1.0);
      _selectedStickerId = 'custom_import';
    });
  }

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
      final cleanTitle = name.replaceAll(RegExp(r'\.[^.]+$'), '');
      final newTrack = _ZapCutAudioTrack(
        id: 'picked_${DateTime.now().microsecondsSinceEpoch}',
        title: cleanTitle,
        artist: 'My Music',
        path: file.path,
        isHindi: cleanTitle.toLowerCase().contains('hindi'),
        duration: const Duration(seconds: 180),
        startOffset: Duration(milliseconds: _cursorMs.round()),
      );

      await _audioPlayer.stop();
      await _audioPlayer
          .setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
      await _audioPlayer.play(DeviceFileSource(file.path));

      if (!mounted) return;
      setState(() {
        _attachedAudioFile = file;
        _selectedAudioLabel = name;
        _addedAudioTracks.add(newTrack);
        _selectedAudioTrackId = newTrack.id;
        _isAudioPlaying = true;
      });
    } catch (_) {}
  }

  Future<void> _startMicRecordingWithCountdown() async {
    if (_isRecordingMic || _countdownSec > 0) return;
    final hasPerm = await _audioRecorder.hasPermission();
    if (!hasPerm) return;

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
    } catch (_) {}
  }

  Future<void> _stopMicRecording() async {
    if (!_isRecordingMic) return;
    try {
      final path = await _audioRecorder.stop();
      if (!mounted) return;
      setState(() => _isRecordingMic = false);

      if (path != null && File(path).existsSync()) {
        final file = File(path);
        final voiceTrack = _ZapCutAudioTrack(
          id: 'voice_${DateTime.now().microsecondsSinceEpoch}',
          title: 'Mic Voiceover',
          artist: 'My Music',
          path: file.path,
          isHindi: false,
          duration: const Duration(seconds: 30),
          startOffset: Duration(milliseconds: _cursorMs.round()),
        );
        await _audioPlayer.stop();
        await _audioPlayer
            .setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(file.path));

        setState(() {
          _attachedAudioFile = file;
          _selectedAudioLabel = 'Mic Voiceover';
          _addedAudioTracks.add(voiceTrack);
          _selectedAudioTrackId = voiceTrack.id;
          _isAudioPlaying = true;
        });
      }
    } catch (_) {}
  }

  void _pumpSeekQueue(double localMs) {
    _pendingSeekMs = localMs;
    if (_isSeekingNow) return;
    final now = DateTime.now();
    if (now.difference(_lastSeekDispatch).inMilliseconds < 45) return;
    _lastSeekDispatch = now;
    _isSeekingNow = true;

    Future<void>(() async {
      while (_pendingSeekMs != null && mounted) {
        final target = _pendingSeekMs!;
        _pendingSeekMs = null;
        final ctrl = _controller;
        if (ctrl != null && ctrl.value.isInitialized) {
          try {
            if (ctrl.value.isPlaying) {
              await ctrl.pause();
            }
            await ctrl.seekTo(Duration(milliseconds: target.round()));
          } catch (_) {}
        }
      }
      _isSeekingNow = false;
    });
  }

  void _previewCursorDuringDrag(double globalMs) {
    if (_segments.isEmpty) return;
    if (_controller?.value.isPlaying ?? false) {
      unawaited(_controller?.pause());
    }
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);

    setState(() {
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
    });

    if (_loadedFilePath == _segments[loc.index].file.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      _pumpSeekQueue(loc.localMs);
    } else {
      unawaited(
          _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs));
    }
  }

  Future<void> _commitSeekToCursor(double globalMs,
      {bool selectSegment = false}) async {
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
    await _controller?.pause();
    _isDraggingTimeline = false;
    if (mounted) setState(() {});
  }

  Future<void> _selectSegmentAtIndex(int index) async {
    if (index < 0 || index >= _segments.length) return;
    await _controller?.pause();
    final seg = _segments[index];
    final startGlobal = _timelineOffsetOfSegmentStart(index);
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = startGlobal;
      _showAudioTrackToolbar = false;
    });
    await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
  }

  // Smooth split without pausing or seeking active playback so video never freezes/lags
  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final cutLocalMs = loc.localMs;

    if ((cutLocalMs - seg.startMs) < 120 || (seg.endMs - cutLocalMs) < 120) {
      return;
    }

    _pushUndoSnapshot();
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

  Future<void> _deleteSelectedSegment() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final wasPlaying = _controller?.value.isPlaying ?? false;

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
    });

    if (_segments.isNotEmpty) {
      final nextSeg = _segments[_selectedSegmentIndex];
      await _ensureControllerForSegment(
        _selectedSegmentIndex,
        seekLocalMs: nextSeg.startMs,
      );
      if (wasPlaying && mounted) {
        await _applyAudioSettingsToPlayer();
        await _controller?.play();
      }
    } else {
      await _controller?.pause();
      await _controller?.dispose();
      _controller = null;
    }
  }

  Future<void> _setTrimInAtCursor() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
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
    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final nextEnd = loc.localMs
        .clamp((seg.startMs + 250).clamp(0.0, seg.sourceDurationMs),
            seg.sourceDurationMs)
        .toDouble();

    setState(() {
      seg.endMs = nextEnd;
      _selectedSegmentIndex = idx;
      _cursorMs = (_timelineOffsetOfSegmentStart(idx) + seg.durationMs)
          .clamp(0.0, _totalTimelineMs)
          .toDouble();
    });
  }

  Future<void> _toggleAudioPlayPause() async {
    if (_selectedAudioLabel == null) return;
    if (_isAudioPlaying) {
      await _audioPlayer.pause();
      setState(() => _isAudioPlaying = false);
    } else {
      if (_attachedAudioFile != null && _attachedAudioFile!.existsSync()) {
        await _audioPlayer
            .setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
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
      _addedAudioTracks.clear();
      _selectedAudioTrackId = null;
      _showAudioTrackToolbar = false;
      _isAudioPlaying = false;
    });
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

  bool get _isEffectActiveNow {
    if (_selectedEffectId == 'none') return false;
    if (_effectDurationSec >= 90.0) return true;
    final endMs = _effectStartMs + (_effectDurationSec * 1000.0);
    return _cursorMs >= _effectStartMs && _cursorMs <= endMs;
  }

  String _buildFfFilterChain() {
    final w = _selectedRatio.exportWidth;
    final h = _selectedRatio.exportHeight;
    final parts = <String>[];

    if (_quarterTurns == 1) {
      parts.add('transpose=1');
    } else if (_quarterTurns == 2) {
      parts.add('transpose=1,transpose=1');
    } else if (_quarterTurns == 3) {
      parts.add('transpose=2');
    }

    if (_flipHorizontal) parts.add('hflip');
    if (_flipVertical) parts.add('vflip');

    final combinedZoom = (_cropZoomScale * _previewZoomScale).clamp(0.5, 2.5);
    if ((combinedZoom - 1.0).abs() > 0.02) {
      final sw = (w / combinedZoom).round().clamp(160, w);
      final sh = (h / combinedZoom).round().clamp(160, h);
      parts.add('crop=$sw:$sh:(iw-$sw)/2:(ih-$sh)/2');
    }

    if (_fitMode) {
      parts.add('scale=$w:$h:force_original_aspect_ratio=decrease');
      parts.add('pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black');
    } else {
      parts.add('scale=$w:$h:force_original_aspect_ratio=increase');
      parts.add('crop=$w:$h');
    }

    final voice =
        _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    final totalBright = (_brightnessOffset + voice.brightnessShift) / 255.0;
    if (totalBright.abs() > 0.005) {
      parts.add('eq=brightness=${totalBright.toStringAsFixed(3)}');
    }

    final filterName =
        _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)].name;
    if (filterName == 'Dramatic B&W') {
      parts.add('hue=s=0');
    }

    if (_selectedEffectId == 'bw' || _selectedEffectId == 'retro_bw') {
      parts.add('hue=s=0');
    } else if (_selectedEffectId == 'blur' ||
        _selectedEffectId == 'ghost' ||
        _selectedEffectId == 'glass') {
      parts.add('gblur=sigma=${(3.0 * _effectIntensity).toStringAsFixed(1)}');
    }

    if ((_playbackSpeed - 1.0).abs() > 0.02) {
      final ptsFactor = (1.0 / _playbackSpeed).clamp(0.25, 4.0);
      parts.add('setpts=${ptsFactor.toStringAsFixed(4)}*PTS');
    }

    return parts.join(',');
  }

  Future<void> _exportVideo() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Export ke liye pehle + Clip se video add karein.')),
      );
      return;
    }

    if (_isSaving) return;
    await _controller?.pause();
    await _audioPlayer.pause();

    setState(() {
      _isSaving = true;
      _exportStatusText =
          'Exporting ${_selectedRatio.shortTag} (${_selectedExportRes})...';
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final vf = _buildFfFilterChain();
      final renderedParts = <String>[];

      for (int i = 0; i < _segments.length; i++) {
        final seg = _segments[i];
        final partPath =
            '${tempDir.path}/ZapCut_part_${i}_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final ssSec = (seg.startMs / 1000.0).toStringAsFixed(2);
        final durSec = (seg.durationMs / 1000.0).toStringAsFixed(2);
        final segMuted = seg.isMuted || _volumePercent <= 0.0;
        final gain = (_volumePercent / 100.0).clamp(0.0, 2.0);
        final audioArg =
            segMuted ? ' -an' : ' -af volume=${gain.toStringAsFixed(2)}';
        final fpsArg = ' -r $_selectedExportFps';

        final cmd =
            '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(seg.file.path)} -vf ${_escapeFfArg(vf)}$fpsArg$audioArg -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';

        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc) && File(partPath).existsSync()) {
          renderedParts.add(partPath);
        }
      }

      String? finalOutput;
      if (renderedParts.length == 1) {
        finalOutput = renderedParts.first;
      } else if (renderedParts.length > 1) {
        final listFile = File(
            '${tempDir.path}/ZapCut_concat_${DateTime.now().millisecondsSinceEpoch}.txt');
        final lines = renderedParts
            .map((p) => "file '${p.replaceAll("'", "'\\''")}'")
            .join('\n');
        await listFile.writeAsString(lines);
        final mergedPath =
            '${tempDir.path}/ZapCut_${_selectedRatio.shortTag.replaceAll(':', 'x')}_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final mergeCmd =
            '-y -f concat -safe 0 -i ${_escapeFfArg(listFile.path)} -c copy ${_escapeFfArg(mergedPath)}';
        final mergeSession = await FFmpegKit.execute(mergeCmd);
        final mergeRc = await mergeSession.getReturnCode();
        if (ReturnCode.isSuccess(mergeRc) && File(mergedPath).existsSync()) {
          finalOutput = mergedPath;
        } else {
          finalOutput = renderedParts.first;
        }
      }

      if (finalOutput != null && File(finalOutput).existsSync()) {
        await Gal.putVideo(finalOutput);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Video (${_selectedRatio.shortTag}, ${_selectedExportRes}) bina watermark ke gallery mein save ho gayi!'),
          ),
        );
      } else {
        await Gal.putVideo(_segments.first.file.path);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video gallery mein save ho gayi.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _exportStatusText = '';
        });
      }
    }
  }

  Future<void> _pickPhotoForEditor() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    setState(() {
      _mode = _StudioMode.photo;
      _photoFile = File(picked.path);
      _photoBrightness = 0.0;
      _photoQuarterTurns = 0;
      _photoFlipH = false;
      _photoTextOffset = Offset.zero;
    });
  }

  Future<void> _saveEditedPhoto() async {
    if (_photoFile == null || _isSavingPhoto) return;
    setState(() => _isSavingPhoto = true);
    try {
      final pngBytes =
          await _captureBoundaryPng(_photoBoundaryKey, pixelRatio: 2.0);
      if (pngBytes == null || !mounted) return;
      await Gal.putImageBytes(
        pngBytes,
        name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edited photo gallery mein save ho gayi!')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  Future<void> _pickPhotosForCollage() async {
    final List<XFile> picked = await _picker.pickMultiImage();
    if (picked.isEmpty || !mounted) return;
    final files = picked.take(6).map((x) => File(x.path)).toList();
    setState(() {
      _mode = _StudioMode.collage;
      _collageFiles = files;
      _selectedCollageSlot = 0;
    });
  }

  Future<void> _saveCollageImage() async {
    if (_collageFiles.isEmpty || _isSavingCollage) return;
    setState(() => _isSavingCollage = true);
    try {
      final pngBytes =
          await _captureBoundaryPng(_collageBoundaryKey, pixelRatio: 2.0);
      if (pngBytes == null || !mounted) return;
      await Gal.putImageBytes(
        pngBytes,
        name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collage photo gallery mein save ho gayi!')),
      );
    } finally {
      if (mounted) setState(() => _isSavingCollage = false);
    }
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

  Widget _buildBackgroundLayer() {
    if (_useCustomBgImage &&
        _customBgImage != null &&
        _customBgImage!.existsSync()) {
      return Positioned.fill(
        child: Image.file(
          _customBgImage!,
          fit: BoxFit.cover,
        ),
      );
    }
    final bg = _backgrounds[_selectedBgIndex.clamp(0, _backgrounds.length - 1)];
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bg.colors,
          ),
        ),
      ),
    );
  }

  Widget _applyAnimationTransform(Widget child) {
    final bool isPlaying = _controller?.value.isPlaying ?? false;
    final bool effectOn = _isEffectActiveNow;
    final t = (_cursorMs / 1000.0);

    double scale = 1.0;
    double dx = 0.0;
    double dy = 0.0;
    double skewX = 0.0;
    double angle = 0.0;
    double opacity = _opacityValue;

    final totalSec = (_totalTimelineMs / 1000.0).clamp(0.1, 9999.0);
    final remSec = (totalSec - t).clamp(0.0, totalSec);

    if (t < 0.65) {
      final p = (t / 0.65).clamp(0.0, 1.0);
      if (_selectedInAnim == 'Fade In') {
        opacity = math.min(opacity, p);
      } else if (_selectedInAnim == 'Slide Up') {
        dy = (1.0 - p) * 28.0;
      } else if (_selectedInAnim == 'Zoom In') {
        scale = 0.78 + (0.22 * p);
      }
    }

    if (remSec < 0.65) {
      final pOut = (remSec / 0.65).clamp(0.0, 1.0);
      if (_selectedOutAnim == 'Fade Out') {
        opacity = math.min(opacity, pOut);
      } else if (_selectedOutAnim == 'Slide Down') {
        dy += (1.0 - pOut) * 28.0;
      } else if (_selectedOutAnim == 'Zoom Out') {
        scale *= 0.82 + (0.18 * pOut);
      }
    }

    if (_selectedComboAnim == 'Zoom Pop') {
      scale *= 1.0 + 0.03 * math.sin(t * 3.0);
    } else if (_selectedComboAnim == 'Swing Combo') {
      dx += 8.0 * math.sin(t * 2.5);
    }

    if (_selectedLoopAnim == 'Pulse') {
      scale *= 1.0 + 0.025 * math.sin(t * 5.0);
    } else if (_selectedLoopAnim == 'Shake') {
      dx += 3.5 * math.sin(t * 18.0);
    }

    final k = _effectIntensity;
    if (effectOn) {
      if (!isPlaying) {
        switch (_selectedEffectId) {
          case 'jump_zoom':
          case 'pulse_ring':
          case 'beat_zoom':
            scale *= 1.0 + (0.20 * k);
            break;
          case 'slow_zoom':
            scale *= 1.0 + (0.14 * k);
            break;
          case 'zoom_out':
            scale *= (1.0 - (0.12 * k)).clamp(0.75, 1.0);
            break;
          case 'bounce':
          case 'beat_punch':
            scale *= 1.0 + (0.15 * k);
            dy -= 8.0 * k;
            break;
          case 'roll':
            angle = 0.22 * k;
            break;
          case 'twist_wave':
          case 'skew_warp':
            skewX = 0.12 * k;
            break;
          default:
            break;
        }
      } else {
        switch (_selectedEffectId) {
          case 'jump_zoom':
          case 'pulse_ring':
          case 'beat_zoom':
            scale *= 1.0 + 0.22 * k * (0.5 + 0.5 * math.sin(t * 7.0));
            break;
          case 'slow_zoom':
            scale *= 1.0 + 0.16 * k * ((t * 0.5) % 1.0);
            break;
          case 'zoom_out':
            scale *= (1.2 - 0.2 * k * ((t * 0.5) % 1.0)).clamp(0.78, 1.35);
            break;
          case 'bounce':
          case 'beat_punch':
            scale *= 1.0 + 0.18 * k * math.sin(t * 8.0).abs();
            dy -= 10.0 * k * math.sin(t * 8.0).abs();
            break;
          case 'shake_pro':
          case 'earthquake':
          case 'bass':
            dx += 10.0 * k * math.sin(t * 16.0);
            dy += 8.0 * k * math.cos(t * 14.0);
            break;
          case 'swing_shake':
            dx += 10.0 * k * math.sin(t * 7.5);
            break;
          case 'twist_wave':
          case 'skew_warp':
            skewX = 0.12 * k * math.sin(t * 6.5);
            break;
          case 'roll':
            angle = t * 2.0 * k;
            break;
          default:
            break;
        }
      }
    }

    final mat = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..rotateZ(angle)
      ..scaleByDouble(
        scale.clamp(0.4, 2.5),
        scale.clamp(0.4, 2.5),
        1.0,
        1.0,
      );
    if (skewX.abs() > 0.0001) {
      mat.setEntry(0, 1, skewX.clamp(-0.35, 0.35));
    }

    return Opacity(
      opacity: opacity.clamp(0.1, 1.0),
      child: Transform(
        alignment: Alignment.center,
        transform: mat,
        child: child,
      ),
    );
  }

  Widget _applyColorAndAdjust(Widget child) {
    Widget filtered = child;
    final bool isPlaying = _controller?.value.isPlaying ?? false;

    final voice =
        _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    final totalBright =
        (_brightnessOffset + voice.brightnessShift).clamp(-80.0, 80.0);

    if (totalBright.abs() > 0.1) {
      filtered = ColorFiltered(
        colorFilter: ColorFilter.matrix(<double>[
          1, 0, 0, 0, totalBright,
          0, 1, 0, 0, totalBright,
          0, 0, 1, 0, totalBright,
          0, 0, 0, 1, 0,
        ]),
        child: filtered,
      );
    }

    final preset = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];
    if (preset.matrix != null) {
      filtered = ColorFiltered(
        colorFilter: ColorFilter.matrix(preset.matrix!),
        child: filtered,
      );
    }

    if (_isEffectActiveNow) {
      final k = _effectIntensity;
      final id = _selectedEffectId;

      if (id == 'bw' || id == 'retro_bw') {
        filtered = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: filtered,
        );
      } else if (id == 'lens_invert') {
        filtered = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            -1, 0, 0, 0, 255,
            0, -1, 0, 0, 255,
            0, 0, -1, 0, 255,
            0, 0, 0, 1, 0,
          ]),
          child: filtered,
        );
      }

      if (id == 'blur' ||
          id == 'ghost' ||
          id == 'glass' ||
          id == 'blur_bass' ||
          id == 'blur_circle' ||
          id == 'motion_blur') {
        filtered = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 3.5 * k, sigmaY: 3.5 * k),
          child: filtered,
        );
      }

      if (id == 'glitch_rgb' || id == 'vhs_shift') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(
              child:
                  Container(color: Colors.redAccent.withValues(alpha: 0.14 * k)),
            ),
            IgnorePointer(
              child: Transform.translate(
                offset: Offset(6.0 * k, 0),
                child: Container(
                    color: Colors.cyanAccent.withValues(alpha: 0.14 * k)),
              ),
            ),
          ],
        );
      } else if (id == 'scan_flash' || id == 'strobe') {
        final flashAlpha = isPlaying
            ? (0.26 * k * (0.5 + 0.5 * math.sin(_cursorMs / 120.0)))
                .clamp(0.05, 0.45)
            : (0.20 * k).clamp(0.05, 0.4);
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(
                child:
                    Container(color: Colors.white.withValues(alpha: flashAlpha))),
          ],
        );
      } else if (id == 'split_2') {
        filtered = Column(
          children: [
            Expanded(child: ClipRect(child: filtered)),
            const SizedBox(height: 2),
            Expanded(child: ClipRect(child: filtered)),
          ],
        );
      } else if (id == 'split_4') {
        filtered = Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(child: ClipRect(child: filtered)),
                  const SizedBox(width: 2),
                  Expanded(child: ClipRect(child: filtered)),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: ClipRect(child: filtered)),
                  const SizedBox(width: 2),
                  Expanded(child: ClipRect(child: filtered)),
                ],
              ),
            ),
          ],
        );
      } else if (id == 'cinema_bar') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(height: 22, color: Colors.black),
                Container(height: 22, color: Colors.black),
              ],
            ),
          ],
        );
      }
    }

    return filtered;
  }

  Widget _buildVideoMediaChild() {
    if (_controller == null || !_controller!.value.isInitialized) {
      final seg = _currentSegment;
      final thumbs = seg != null ? _clipThumbnailsCache[seg.file.path] : null;
      final firstFrame =
          seg != null ? _instantFirstFrameCache[seg.file.path] : null;
      if (thumbs != null && thumbs.isNotEmpty && thumbs.first.existsSync()) {
        return Image.file(
          thumbs.first,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        );
      }
      if (firstFrame != null && firstFrame.existsSync()) {
        return Image.file(
          firstFrame,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        );
      }
      return const SizedBox.shrink();
    }

    final w = _controller!.value.size.width;
    final h = _controller!.value.size.height;
    final safeW = w > 0 ? w : 1080.0;
    final safeH = h > 0 ? h : 1920.0;

    Widget videoCore = SizedBox(
      width: safeW,
      height: safeH,
      child: VideoPlayer(_controller!),
    );

    if (_fitMode) {
      videoCore = FittedBox(fit: BoxFit.contain, child: videoCore);
    } else {
      videoCore = SizedBox.expand(
        child: FittedBox(fit: BoxFit.cover, child: videoCore),
      );
    }

    Widget transformed = Transform.scale(
      scale: (_cropZoomScale * _previewZoomScale).clamp(0.5, 2.5),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scaleByDouble(
            _flipHorizontal ? -1.0 : 1.0,
            _flipVertical ? -1.0 : 1.0,
            1.0,
            1.0,
          ),
        child: RotatedBox(
          quarterTurns: _quarterTurns,
          child: videoCore,
        ),
      ),
    );

    transformed = _applyAnimationTransform(transformed);
    return _applyColorAndAdjust(transformed);
  }

  Widget _buildStickerLayer() {
    if (_addedStickers.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: _addedStickers.map((id) {
        final offset = _stickerOffsets[id] ?? Offset.zero;
        final scale = _stickerScales[id] ?? 1.0;
        final isSelected = _selectedStickerId == id;

        if (id == 'custom_import' && _importedCustomStickerFile != null) {
          return Positioned(
            left: (110.0 + offset.dx).toDouble(),
            top: (90.0 + offset.dy).toDouble(),
            child: GestureDetector(
              onTap: () => setState(() => _selectedStickerId = id),
              onPanUpdate: (d) => setState(() {
                _selectedStickerId = id;
                _stickerOffsets[id] = offset + d.delta;
              }),
              child: Transform.scale(
                scale: scale.clamp(0.5, 2.4),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.amber : Colors.white54,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Image.file(
                    _importedCustomStickerFile!,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          );
        }

        final item = _stickersList.firstWhere(
          (s) => s.id == id,
          orElse: () => _stickersList.first,
        );

        return Positioned(
          left: (110.0 + offset.dx).toDouble(),
          top: (90.0 + offset.dy).toDouble(),
          child: GestureDetector(
            onTap: () => setState(() => _selectedStickerId = id),
            onPanUpdate: (d) => setState(() {
              _selectedStickerId = id;
              _stickerOffsets[id] = offset + d.delta;
            }),
            child: Transform.scale(
              scale: scale.clamp(0.5, 2.4),
              child: item.isTextBadge
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  : Icon(item.icon, color: item.color, size: 30),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPipLayer() {
    if (_pipMediaFile == null) return const SizedBox.shrink();

    Widget pipContent;
    if (_pipIsVideo &&
        _pipVideoController != null &&
        _pipVideoController!.value.isInitialized) {
      pipContent = SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _pipVideoController!.value.size.width,
            height: _pipVideoController!.value.size.height,
            child: VideoPlayer(_pipVideoController!),
          ),
        ),
      );
    } else if (_pipMediaFile!.existsSync()) {
      pipContent = Image.file(_pipMediaFile!, fit: BoxFit.cover);
    } else {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: (110.0 + _pipOffset.dx).toDouble(),
      top: (90.0 + _pipOffset.dy).toDouble(),
      child: GestureDetector(
        onPanUpdate: (d) => setState(() => _pipOffset += d.delta),
        child: Transform.scale(
          scale: _pipScale.clamp(0.2, 0.9),
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: _pipShowBorder
                  ? Border.all(color: Colors.cyanAccent, width: 2)
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: pipContent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCanvas() {
    final isPlaying = _controller?.value.isPlaying ?? false;

    return Center(
      child: AspectRatio(
        aspectRatio: _selectedRatio.ratio,
        child: RepaintBoundary(
          key: _canvasBoundaryKey,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => unawaited(_togglePlayPauseVideo(showIndicator: true)),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildBackgroundLayer(),
                    _buildVideoMediaChild(),
                    _buildPipLayer(),
                    _buildStickerLayer(),
                    if (_showOverlayText &&
                        _textInputController.text.trim().isNotEmpty)
                      Positioned(
                        left: (90.0 + _textOffset.dx).toDouble(),
                        top: (90.0 + _textOffset.dy).toDouble(),
                        child: GestureDetector(
                          onPanUpdate: (d) =>
                              setState(() => _textOffset += d.delta),
                          child: Container(
                            padding: _textHasBackground
                                ? const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3)
                                : EdgeInsets.zero,
                            decoration: _textHasBackground
                                ? BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(5),
                                  )
                                : null,
                            child: Text(
                              _textInputController.text.trim(),
                              style: TextStyle(
                                color: _textHasBackground
                                    ? Colors.black
                                    : _selectedTextColor,
                                fontSize: _textFontSize,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_thumbnailModeActive && _showThumbnailBanner)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            _thumbnailTitleController.text.trim().isEmpty
                                ? 'THUMBNAIL'
                                : _thumbnailTitleController.text.trim(),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    if (_showCenterPlayIndicator)
                      Center(
                        child: IgnorePointer(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.white,
                              size: 32,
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
    );
  }

  // Strictly 3 clean tabs on top: My Music | Hindi Song | English Song, with options directly below
  Widget _buildInShotStyleAudioDrawer() {
    const tabs = ['My Music', 'Hindi Song', 'English Song'];
    final quickList = _audioSubTab == 'Hindi Song'
        ? _hindiQuickSongs
        : (_audioSubTab == 'English Song'
            ? _englishQuickSongs
            : const <_ZapCutAudioTrack>[]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final tab in tabs)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _audioSubTab = tab),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tab,
                        style: TextStyle(
                          color: _audioSubTab == tab
                              ? Colors.white
                              : Colors.white54,
                          fontSize: 13.5,
                          fontWeight: _audioSubTab == tab
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        height: 2,
                        width: 44,
                        color: _audioSubTab == tab
                            ? Colors.amber
                            : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => setState(() => _showToolDrawer = false),
              icon: const Icon(Icons.close, color: Colors.white54, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_audioSubTab == 'My Music')
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF222736),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      _openSavedAndHindiSongsPicker(initialTab: 'All'),
                  icon: const Icon(Icons.search, color: Colors.amber, size: 18),
                  label: const Text(
                    'Search & My Music',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.cyanAccent,
                  side: const BorderSide(color: Colors.white24),
                ),
                onPressed: _pickPhoneAudioFile,
                icon: const Icon(Icons.folder_open, size: 16),
                label: const Text('Files', style: TextStyle(fontSize: 12)),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: quickList.length,
                    itemBuilder: (ctx, i) {
                      final song = quickList[i];
                      return Container(
                        width: 172,
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D2230),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    song.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    song.artist,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => _addTrackToTimeline(song),
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.black,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _openSavedAndHindiSongsPicker(
                  initialTab: _audioSubTab == 'Hindi Song' ? 'Hindi' : 'English',
                ),
                icon: const Icon(Icons.search, color: Colors.amber),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSelectedAudioTrackToolbar() {
    final track = _selectedAudioTrack;
    if (track == null || !_showAudioTrackToolbar) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note, color: Color(0xFF9B72FF), size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${track.title} • Vol ${track.volumePercent.round()}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                onTap: _splitSelectedAudioTrack,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.vertical_split, color: Colors.amber, size: 15),
                      SizedBox(width: 3),
                      Text('Split',
                          style: TextStyle(
                              color: Colors.amber,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: _deleteSelectedAudioTrack,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 15),
                      SizedBox(width: 2),
                      Text('Delete',
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showAudioTrackToolbar = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          Slider(
            value: track.volumePercent.clamp(0.0, 200.0),
            min: 0.0,
            max: 200.0,
            activeColor: const Color(0xFF9B72FF),
            onChanged: (v) async {
              final idx =
                  _addedAudioTracks.indexWhere((t) => t.id == track.id);
              if (idx == -1) return;
              setState(() {
                _addedAudioTracks[idx] = track.copyWith(volumePercent: v);
                _bgMusicVolumePercent = v;
              });
              await _audioPlayer.setVolume((v / 100.0).clamp(0.0, 1.0));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();

    Widget content;

    if (_activeTool == 'Canvas') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.aspect_ratio, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Canvas: ${_fitMode ? "Fit" : _selectedRatio.shortTag}',
                  style: const TextStyle(
                    color: Colors.amber,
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
          const SizedBox(height: 6),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _allRatios.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      avatar: const Icon(Icons.fit_screen,
                          size: 14, color: Colors.amber),
                      label: const Text('Fit',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                      selected: _fitMode,
                      selectedColor: Colors.amber,
                      onSelected: (_) => setState(() => _fitMode = true),
                    ),
                  );
                }
                final opt = _allRatios[i - 1];
                final sel =
                    !_fitMode && (_selectedRatio.ratio - opt.ratio).abs() < 0.02;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    avatar: Icon(opt.platformIcon,
                        size: 14, color: sel ? Colors.black : opt.platformColor),
                    label: Text(opt.shortTag,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold)),
                    selected: sel,
                    selectedColor: Colors.amber,
                    backgroundColor: const Color(0xFF1F232E),
                    onSelected: (_) => setState(() {
                      _fitMode = false;
                      _selectedRatio = opt;
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Audio') {
      content = _buildInShotStyleAudioDrawer();
    } else if (_activeTool == 'Sticker') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_emotions_outlined,
                  color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Stickers & GIF',
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: _pickCustomStickerFromGallery,
                child: const Text('+ Gallery',
                    style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _stickersList.length,
              itemBuilder: (ctx, i) {
                final st = _stickersList[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(st.icon, size: 15, color: st.color),
                    label:
                        Text(st.label, style: const TextStyle(fontSize: 10.5)),
                    onPressed: () => setState(() {
                      _addedStickers.add(st.id);
                      _stickerOffsets.putIfAbsent(st.id, () => Offset.zero);
                      _stickerScales.putIfAbsent(st.id, () => 1.0);
                      _selectedStickerId = st.id;
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Text') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.text_fields, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Text & Caption',
                    style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              Switch(
                value: _showOverlayText,
                activeThumbColor: Colors.greenAccent,
                onChanged: (v) => setState(() => _showOverlayText = v),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          TextField(
            controller: _textInputController,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: const InputDecoration(
                isDense: true, border: OutlineInputBorder()),
            onChanged: (_) => setState(() => _showOverlayText = true),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final col in _textColors)
                GestureDetector(
                  onTap: () => setState(() {
                    _selectedTextColor = col;
                    _showOverlayText = true;
                  }),
                  child: Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Effect') {
      final items =
          _effectsList.where((e) => e.category == _effectCategory).toList();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome,
                  color: Colors.purpleAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Effects',
                    style: TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () => setState(() => _selectedEffectId = 'none'),
                child: const Text('Clear',
                    style: TextStyle(color: Colors.amber, fontSize: 11)),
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
              children: _effectCategories.map((c) {
                final sel = _effectCategory == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(c, style: const TextStyle(fontSize: 10)),
                    selected: sel,
                    selectedColor: Colors.amber,
                    onSelected: (_) => setState(() => _effectCategory = c),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final eff = items[i];
                final sel = _selectedEffectId == eff.id;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedEffectId = eff.id;
                    _effectIntensity =
                        eff.defaultStrength == 0 ? 0.85 : eff.defaultStrength;
                    _effectStartMs = _cursorMs;
                  }),
                  child: Container(
                    width: 82,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: sel
                          ? eff.color.withValues(alpha: 0.24)
                          : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: sel ? eff.color : Colors.white12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(eff.icon, color: eff.color, size: 16),
                        Text(
                          eff.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10),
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
    } else if (_activeTool == 'Filter') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_vintage,
                  color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Filter: ${_filters[_selectedFilterIndex].name}',
                  style: const TextStyle(
                      color: Colors.pinkAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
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
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (ctx, i) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(_filters[i].name,
                      style: const TextStyle(fontSize: 11)),
                  selected: _selectedFilterIndex == i,
                  selectedColor: Colors.pinkAccent,
                  onSelected: (_) => setState(() => _selectedFilterIndex = i),
                ),
              ),
            ),
          ),
        ],
      );
    } else if (_activeTool == 'PIP') {
      content = Row(
        children: [
          ActionChip(
              label: const Text('Photo PIP', style: TextStyle(fontSize: 11)),
              onPressed: _pickPipImage),
          const SizedBox(width: 6),
          ActionChip(
              label: const Text('Video PIP', style: TextStyle(fontSize: 11)),
              onPressed: _pickPipVideo),
          if (_pipMediaFile != null) ...[
            const SizedBox(width: 6),
            TextButton(
                onPressed: _clearPip,
                child: const Text('Clear',
                    style: TextStyle(color: Colors.redAccent, fontSize: 11))),
          ],
          const Spacer(),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      );
    } else if (_activeTool == 'Precut') {
      content = Wrap(
        spacing: 6,
        children: [
          ActionChip(
              label: const Text('Trim In', style: TextStyle(fontSize: 11)),
              onPressed: _setTrimInAtCursor),
          ActionChip(
              label: const Text('Trim Out', style: TextStyle(fontSize: 11)),
              onPressed: _setTrimOutAtCursor),
        ],
      );
    } else if (_activeTool == 'Volume' || _activeTool == 'Voice Enhance') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volume_up, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Volume: ${_volumePercent.round()}% ${_isCurrentClipMuted ? "• Mute Clip" : ""}',
                  style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _toggleMuteCurrentClip,
                child: Text(
                  _isCurrentClipMuted ? 'Unmute Clip' : 'Mute Clip',
                  style: const TextStyle(color: Colors.amber, fontSize: 11),
                ),
              ),
            ],
          ),
          Slider(
            value: _volumePercent.clamp(0.0, 200.0),
            min: 0.0,
            max: 200.0,
            activeColor: Colors.greenAccent,
            onChanged: (v) async {
              setState(() => _volumePercent = v);
              await _applyAudioSettingsToPlayer();
            },
          ),
        ],
      );
    } else if (_activeTool == 'Speed') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Speed: ${_playbackSpeed.toStringAsFixed(2)}x',
            style: const TextStyle(
                color: Colors.orangeAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          Slider(
            value: _playbackSpeed.clamp(0.25, 4.0),
            min: 0.25,
            max: 4.0,
            activeColor: Colors.orangeAccent,
            onChanged: (v) async {
              setState(() => _playbackSpeed = v);
              await _applyAudioSettingsToPlayer();
            },
          ),
        ],
      );
    } else if (_activeTool == 'Background') {
      content = SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _backgrounds.length,
          itemBuilder: (ctx, i) => GestureDetector(
            onTap: () => setState(() {
              _selectedBgIndex = i;
            }),
            child: Container(
              width: 52,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: _backgrounds[i].colors),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                _backgrounds[i].name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );
    } else if (_activeTool == 'Animation') {
      final items = _animPresets.where((a) => a.category == _animTab).toList();
      content = SizedBox(
        height: 36,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          itemBuilder: (ctx, i) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(items[i].name, style: const TextStyle(fontSize: 10.5)),
              selected: false,
              onSelected: (_) => setState(() {
                if (_animTab == 'In') _selectedInAnim = items[i].id;
                if (_animTab == 'Out') _selectedOutAnim = items[i].id;
                if (_animTab == 'Combo') _selectedComboAnim = items[i].id;
                if (_animTab == 'Loop') _selectedLoopAnim = items[i].id;
              }),
            ),
          ),
        ),
      );
    } else if (_activeTool == 'Opacity') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Opacity: ${(_opacityValue * 100).round()}%',
            style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold),
          ),
          Slider(
            value: _opacityValue.clamp(0.1, 1.0),
            min: 0.1,
            max: 1.0,
            activeColor: Colors.cyanAccent,
            onChanged: (v) => setState(() => _opacityValue = v),
          ),
        ],
      );
    } else if (_activeTool == 'Crop' ||
        _activeTool == 'Rotate' ||
        _activeTool == 'Switch' ||
        _activeTool == 'Enhance' ||
        _activeTool == 'Stabilizer' ||
        _activeTool == 'Cutout' ||
        _activeTool == 'Mask' ||
        _activeTool == 'AI Cut' ||
        _activeTool == 'Reverse' ||
        _activeTool == 'Ease') {
      content = Wrap(
        spacing: 6,
        children: [
          ActionChip(
              label: const Text('Rotate 90°', style: TextStyle(fontSize: 11)),
              onPressed: _rotate90Right),
          ActionChip(
              label: const Text('Flip H', style: TextStyle(fontSize: 11)),
              onPressed: _toggleFlipHorizontal),
          ActionChip(
              label: const Text('Flip V', style: TextStyle(fontSize: 11)),
              onPressed: _toggleFlipVertical),
          ActionChip(
              label: const Text('Fit / Fill', style: TextStyle(fontSize: 11)),
              onPressed: () => setState(() => _fitMode = !_fitMode)),
        ],
      );
    } else if (_activeTool == 'Duplicate' ||
        _activeTool == 'Freeze' ||
        _activeTool == 'Capture') {
      content = Row(
        children: [
          ActionChip(
              label: const Text('Duplicate', style: TextStyle(fontSize: 11)),
              onPressed: _duplicateCurrentClip),
          const SizedBox(width: 6),
          ActionChip(
              label: const Text('Freeze 2s', style: TextStyle(fontSize: 11)),
              onPressed: _createFreezeAtCursor),
          const SizedBox(width: 6),
          ActionChip(
              label: const Text('Capture', style: TextStyle(fontSize: 11)),
              onPressed: () => _captureCanvasFrame(saveToGallery: true)),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: content,
    );
  }

  Widget _buildTopToolsBar() {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: Color(0xFF0E1015),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        itemCount: _topTools.length,
        itemBuilder: (ctx, i) {
          final tool = _topTools[i];
          final active = _showToolDrawer && _activeTool == tool.id;
          final color = tool.accentColor ?? Colors.white;
          return GestureDetector(
            onTap: () {
              if (tool.id == 'Split') {
                unawaited(_splitAtCursor());
                return;
              }
              if (tool.id == 'Delete') {
                unawaited(_deleteSelectedSegment());
                return;
              }
              setState(() {
                _showAudioTrackToolbar = false;
                if (_activeTool == tool.id && _showToolDrawer) {
                  _showToolDrawer = false;
                } else {
                  _activeTool = tool.id;
                  _showToolDrawer = true;
                }
              });
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              decoration: BoxDecoration(
                color:
                    active ? color.withValues(alpha: 0.18) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: active ? Border.all(color: color, width: 1.2) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(tool.icon, size: 19, color: active ? color : Colors.white),
                  const SizedBox(height: 2),
                  Text(
                    tool.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: active ? Colors.amber : Colors.white70,
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSegmentFrameStrip(_ClipSegment seg, double width) {
    final thumbs = _clipThumbnailsCache[seg.file.path];
    final firstFrame = _instantFirstFrameCache[seg.file.path];
    if ((thumbs == null || thumbs.isEmpty) && firstFrame == null) {
      unawaited(_extractFirstFrameInstant(seg.file));
      unawaited(_extractClipThumbnailsIfNeeded(seg.file));
    }

    final int tileCount = math.max(1, math.min(20, (width / 54.0).ceil()));

    return Row(
      children: List.generate(tileCount, (tIdx) {
        final hasFullThumbs = thumbs != null && thumbs.isNotEmpty;
        final File? tileFile = hasFullThumbs
            ? thumbs[tIdx % thumbs.length]
            : (firstFrame != null && firstFrame.existsSync()
                ? firstFrame
                : null);
        return Expanded(
          child: tileFile != null && tileFile.existsSync()
              ? Image.file(
                  tileFile,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                )
              : Container(color: const Color(0xFF232836)),
        );
      }),
    );
  }

  Widget _buildTimeRuler(double trackWidth, double pxPerSec) {
    final totalSec = (trackWidth / pxPerSec).ceil();
    final tickCount = math.max(1, (totalSec ~/ 2) + 1);

    return SizedBox(
      width: trackWidth,
      height: 14,
      child: Stack(
        children: List.generate(tickCount, (i) {
          final sec = i * 2;
          final x = (sec * pxPerSec)
              .clamp(0.0, math.max(0.0, trackWidth - 28))
              .toDouble();
          return Positioned(
            left: x,
            top: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 1, height: 5, color: Colors.white38),
                const SizedBox(width: 2),
                Text(
                  _formatRulerSec(sec * 1000.0),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // Slim Mute Clip badge matching patli clip height (42px)
  Widget _buildMovingMuteClipBadge() {
    return GestureDetector(
      onTap: _toggleMuteCurrentClip,
      child: Container(
        key: const ValueKey('moving_mute_clip_badge'),
        width: 46,
        height: 42,
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          color: _isCurrentClipMuted
              ? Colors.amber.withValues(alpha: 0.14)
              : const Color(0xFF1A1E29),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: _isCurrentClipMuted ? Colors.amber : Colors.white24,
            width: 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isCurrentClipMuted ? Icons.volume_off : Icons.volume_up,
              color: _isCurrentClipMuted ? Colors.amber : Colors.white70,
              size: 14,
            ),
            const SizedBox(height: 1),
            Text(
              'Mute Clip',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _isCurrentClipMuted ? Colors.amber : Colors.white70,
                fontSize: 8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioWaveformBars(int barCount, {double height = 14}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(barCount, (i) {
        final hFactor = 0.28 + 0.72 * (0.5 + 0.5 * math.sin(i * 0.85));
        return Container(
          width: 2,
          height: (height * hFactor).clamp(4.0, height),
          margin: const EdgeInsets.only(right: 1.5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

  // InShot-style purple waveform audio strip on the timeline
  Widget _buildTimelineAudioStrip(double pxPerSec) {
    if (_addedAudioTracks.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF131620),
        borderRadius: BorderRadius.circular(5),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _addedAudioTracks.map((tr) {
            final sel = tr.id == _selectedAudioTrackId;
            final w = math.max(
              130.0,
              ((tr.duration.inMilliseconds / 1000.0) * pxPerSec)
                  .clamp(130.0, 280.0),
            );
            return GestureDetector(
              onTap: () => setState(() {
                _selectedAudioTrackId = tr.id;
                _showAudioTrackToolbar = true;
                _showToolDrawer = false;
              }),
              child: Container(
                width: w,
                height: 26,
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: sel
                      ? const Color(0xFF7B4BFF)
                      : const Color(0xFF5D3BC4),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: sel ? Colors.white : Colors.white24,
                    width: sel ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.music_note, color: Colors.white, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      tr.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ClipRect(
                        child: _buildAudioWaveformBars(28, height: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBottomTimelineRow() {
    final totalMs = _totalTimelineMs;
    final clampedCursor =
        _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();
    const double pxPerSec = 92.0;
    final double clipsWidth = math.max(40.0, (totalMs / 1000.0) * pxPerSec);
    const double muteBadgeWidth = 52.0;

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTimelineAudioStrip(pxPerSec),
          Row(
            children: [
              InkWell(
                onTap: _addVideoClip,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 21),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _segments.isEmpty
                    ? const Text(
                        'Tap + to add video clip',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final halfWidth = constraints.maxWidth / 2;
                          final progress = totalMs > 0
                              ? (clampedCursor / totalMs).clamp(0.0, 1.0)
                              : 0.0;
                          final cursorInClipsPx = progress * clipsWidth;
                          final trackLeft =
                              (halfWidth - (muteBadgeWidth + cursorInClipsPx))
                                  .toDouble();

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onHorizontalDragStart: (_) {
                              _isDraggingTimeline = true;
                              if (_controller?.value.isPlaying ?? false) {
                                unawaited(_controller?.pause());
                              }
                            },
                            onHorizontalDragUpdate: (details) {
                              if (totalMs <= 0) return;
                              if (_controller?.value.isPlaying ?? false) {
                                unawaited(_controller?.pause());
                              }
                              final deltaMs =
                                  (-details.delta.dx / pxPerSec) * 1000.0;
                              _previewCursorDuringDrag(clampedCursor + deltaMs);
                            },
                            onHorizontalDragEnd: (_) async {
                              await _commitSeekToCursor(clampedCursor,
                                  selectSegment: true);
                            },
                            onHorizontalDragCancel: () {
                              _isDraggingTimeline = false;
                              unawaited(_controller?.pause());
                            },
                            child: Container(
                              height: 66,
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                color: const Color(0xFF141720),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: trackLeft,
                                    top: 3,
                                    bottom: 2,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 42,
                                          child: Row(
                                            children: [
                                              _buildMovingMuteClipBadge(),
                                              ...List.generate(
                                                  _segments.length, (i) {
                                                final seg = _segments[i];
                                                final w = math.max(
                                                  12.0,
                                                  (seg.durationMs / 1000.0) *
                                                      pxPerSec,
                                                );
                                                final isSelected = i ==
                                                    _selectedSegmentIndex;
                                                final sameSplitPrev =
                                                    _isSplitContinuityWithPrevious(
                                                        i);
                                                final sameSplitNext =
                                                    i + 1 < _segments.length &&
                                                        _isSplitContinuityWithPrevious(
                                                            i + 1);

                                                return GestureDetector(
                                                  onTap: () =>
                                                      _selectSegmentAtIndex(i),
                                                  child: Container(
                                                    key: ValueKey(
                                                        'seg_box_${seg.id}'),
                                                    width: w,
                                                    margin: EdgeInsets.only(
                                                      right: (!sameSplitNext &&
                                                              i <
                                                                  _segments
                                                                          .length -
                                                                      1)
                                                          ? 4.0
                                                          : 0.0,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFF1E222D),
                                                      borderRadius:
                                                          BorderRadius.horizontal(
                                                        left: sameSplitPrev
                                                            ? Radius.zero
                                                            : const Radius
                                                                .circular(4),
                                                        right: sameSplitNext
                                                            ? Radius.zero
                                                            : const Radius
                                                                .circular(4),
                                                      ),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Colors.amber
                                                            : Colors.white24,
                                                        width:
                                                            isSelected ? 1.6 : 1.0,
                                                      ),
                                                    ),
                                                    child: Stack(
                                                      fit: StackFit.expand,
                                                      children: [
                                                        _buildSegmentFrameStrip(
                                                            seg, w),
                                                        if (sameSplitPrev)
                                                          Positioned(
                                                            left: 0,
                                                            top: 0,
                                                            bottom: 0,
                                                            child: Center(
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            2,
                                                                        vertical:
                                                                            3),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .black54,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              3),
                                                                ),
                                                                child: const Icon(
                                                                  Icons
                                                                      .unfold_more,
                                                                  size: 10,
                                                                  color: Colors
                                                                      .white70,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: muteBadgeWidth),
                                          child: _buildTimeRuler(
                                              clipsWidth, pxPerSec),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    left: (halfWidth - 1.25).toDouble(),
                                    top: 0,
                                    bottom: 0,
                                    child: IgnorePointer(
                                      child: Container(
                                        width: 2.5,
                                        color: Colors.white,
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
          if (_segments.isNotEmpty) ...[
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatClock(clampedCursor),
                  style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatClock(totalMs),
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVideoEditorView() {
    final isPlaying = _controller?.value.isPlaying ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: const Row(
          children: [
            Icon(Icons.flash_on, color: Colors.amber, size: 18),
            SizedBox(width: 4),
            Text(
              'ZapCut',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          DropdownButton<String>(
            value: _selectedExportRes,
            dropdownColor: const Color(0xFF1C202B),
            underline: const SizedBox.shrink(),
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
            items: const [
              DropdownMenuItem(value: '720p', child: Text('720p')),
              DropdownMenuItem(value: '1080p', child: Text('1080p')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedExportRes = v);
            },
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: _isSaving ? null : _exportVideo,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.amber),
                  )
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Export',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isSaving && _exportStatusText.isNotEmpty)
            Container(
              width: double.infinity,
              color: Colors.amber.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                _exportStatusText,
                style: const TextStyle(color: Colors.amber, fontSize: 11),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: _buildPreviewCanvas(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: const Color(0xFF0E1015),
            child: Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _undoStack.isEmpty ? null : _undoEdit,
                  icon: Icon(
                    Icons.undo,
                    color: _undoStack.isEmpty ? Colors.white24 : Colors.white70,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _redoStack.isEmpty ? null : _redoEdit,
                  icon: Icon(
                    Icons.redo,
                    color: _redoStack.isEmpty ? Colors.white24 : Colors.white70,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => unawaited(_splitAtCursor()),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.lightBlueAccent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: Colors.lightBlueAccent.withValues(alpha: 0.45)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.content_cut,
                            size: 13, color: Colors.lightBlueAccent),
                        SizedBox(width: 4),
                        Text(
                          'Cut',
                          style: TextStyle(
                            color: Colors.lightBlueAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _togglePlayPauseVideo,
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.amber,
                    size: 26,
                  ),
                ),
                const Spacer(),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _segments.isEmpty
                      ? null
                      : () => unawaited(_deleteSelectedSegment()),
                  icon: Icon(
                    Icons.delete_outline,
                    color: _segments.isEmpty
                        ? Colors.white24
                        : Colors.redAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => setState(() {
                    _activeTool = 'Canvas';
                    _showToolDrawer = !_showToolDrawer;
                  }),
                  icon: const Icon(Icons.crop_free,
                      color: Colors.cyanAccent, size: 19),
                ),
              ],
            ),
          ),
          _buildSelectedAudioTrackToolbar(),
          _buildToolDrawer(),
          _buildTopToolsBar(),
          _buildBottomTimelineRow(),
        ],
      ),
    );
  }

  Widget _buildPhotoEditorView() {
    final ratioOpt =
        _allRatios[_photoRatioIndex.clamp(0, _allRatios.length - 1)];
    final filterPreset =
        _filters[_photoFilterIndex.clamp(0, _filters.length - 1)];
    final blendPreset =
        _blendModesList[_photoBlendIndex.clamp(0, _blendModesList.length - 1)];

    Widget img = _photoFile != null && _photoFile!.existsSync()
        ? Image.file(_photoFile!, fit: BoxFit.contain)
        : const Center(
            child: Text('No photo selected',
                style: TextStyle(color: Colors.white54)));

    if (_photoBrightness.abs() > 0.1) {
      img = ColorFiltered(
        colorFilter: ColorFilter.matrix(<double>[
          1, 0, 0, 0, _photoBrightness,
          0, 1, 0, 0, _photoBrightness,
          0, 0, 1, 0, _photoBrightness,
          0, 0, 0, 1, 0,
        ]),
        child: img,
      );
    }

    if (filterPreset.matrix != null) {
      img = ColorFiltered(
          colorFilter: ColorFilter.matrix(filterPreset.matrix!), child: img);
    }

    img = Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..scaleByDouble(_photoFlipH ? -1.0 : 1.0, 1.0, 1.0, 1.0),
      child: RotatedBox(quarterTurns: _photoQuarterTurns, child: img),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: const Text('ZapCut Photo',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _isSavingPhoto ? null : _saveEditedPhoto,
            child: const Text('Save',
                style: TextStyle(
                    color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: ratioOpt.ratio,
                child: RepaintBoundary(
                  key: _photoBoundaryKey,
                  child: Container(
                    padding: EdgeInsets.all(_photoFrameBorder),
                    color: Colors.black,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        img,
                        if (blendPreset.tint != Colors.transparent)
                          IgnorePointer(child: Container(color: blendPreset.tint)),
                        if (_photoShowText)
                          Positioned(
                            left: (80.0 + _photoTextOffset.dx).toDouble(),
                            top: (80.0 + _photoTextOffset.dy).toDouble(),
                            child: GestureDetector(
                              onPanUpdate: (d) =>
                                  setState(() => _photoTextOffset += d.delta),
                              child: Text(
                                _textInputController.text,
                                style: TextStyle(
                                  color: _photoTextColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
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
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF14161D),
            child: Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _photoBrightness.clamp(-50.0, 50.0),
                    min: -50.0,
                    max: 50.0,
                    activeColor: Colors.amber,
                    onChanged: (v) => setState(() => _photoBrightness = v),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.rotate_90_degrees_cw,
                      color: Colors.white70),
                  onPressed: () => setState(
                      () => _photoQuarterTurns = (_photoQuarterTurns + 1) % 4),
                ),
                IconButton(
                  icon: const Icon(Icons.flip, color: Colors.white70),
                  onPressed: () => setState(() => _photoFlipH = !_photoFlipH),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollageView() {
    final ratioOpt =
        _allRatios[_collageRatioIndex.clamp(0, _allRatios.length - 1)];
    final bgPreset =
        _backgrounds[_collageBgIndex.clamp(0, _backgrounds.length - 1)];
    final blendPreset = _blendModesList[
        _collageBlendIndex.clamp(0, _blendModesList.length - 1)];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: Text('ZapCut Collage (${_collageFiles.length})',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _isSavingCollage ? null : _saveCollageImage,
            child: const Text('Save',
                style: TextStyle(
                    color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: ratioOpt.ratio,
                child: RepaintBoundary(
                  key: _collageBoundaryKey,
                  child: Container(
                    padding: EdgeInsets.all(_collageGap),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: bgPreset.colors)),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _collageFiles.length <= 1 ? 1 : 2,
                            crossAxisSpacing: _collageGap,
                            mainAxisSpacing: _collageGap,
                          ),
                          itemCount: _collageFiles.length,
                          itemBuilder: (ctx, i) => GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCollageSlot = i),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(_collageRadius),
                                border: Border.all(
                                    color: i == _selectedCollageSlot
                                        ? Colors.amber
                                        : Colors.white24),
                              ),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(_collageRadius),
                                child: Image.file(
                                  _collageFiles[i],
                                  fit: _collageSmartFit
                                      ? BoxFit.cover
                                      : BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (blendPreset.tint != Colors.transparent)
                          IgnorePointer(child: Container(color: blendPreset.tint)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF14161D),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Smart Fit', style: TextStyle(fontSize: 11)),
                  selected: _collageSmartFit,
                  onSelected: (v) => setState(() => _collageSmartFit = v),
                ),
                Expanded(
                  child: Slider(
                    value: _collageGap.clamp(0.0, 20.0),
                    min: 0.0,
                    max: 20.0,
                    activeColor: Colors.amber,
                    onChanged: (v) => setState(() => _collageGap = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHubView() {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.flash_on, color: Colors.amber),
            SizedBox(width: 6),
            Text(
              'ZapCut',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'No Ads • No Watermark • Instant Export',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            _HubCard(
              title: 'Video Edit',
              subtitle:
                  'Instant Split & Delete, Smooth Scrubbing, Frame Strip & Export',
              icon: Icons.video_call,
              color: Colors.amber,
              onTap: _addVideoClip,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Photo Edit',
              subtitle: 'Filters, Brightness, Rotate, Flip & Text',
              icon: Icons.photo_library,
              color: Colors.cyanAccent,
              onTap: _pickPhotoForEditor,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Collage',
              subtitle: 'Multi-photo Grid, Spacing & Backgrounds',
              icon: Icons.grid_view,
              color: Colors.pinkAccent,
              onTap: _pickPhotosForCollage,
            ),
            if (_segments.isNotEmpty) ...[
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () async {
                  setState(() => _mode = _StudioMode.video);
                  final idx =
                      _selectedSegmentIndex.clamp(0, _segments.length - 1);
                  await _ensureControllerForSegment(idx,
                      seekLocalMs: _segments[idx].startMs);
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  'Resume Video (${_segments.length} clips)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (_mode) {
      case _StudioMode.hub:
        return _buildHubView();
      case _StudioMode.video:
        return _buildVideoEditorView();
      case _StudioMode.photo:
        return _buildPhotoEditorView();
      case _StudioMode.collage:
        return _buildCollageView();
    }
  }
}

class _ZapCutDeviceSongsSheet extends StatefulWidget {
  final String initialFilter;

  const _ZapCutDeviceSongsSheet({this.initialFilter = 'All'});

  @override
  State<_ZapCutDeviceSongsSheet> createState() => _ZapCutDeviceSongsSheetState();
}

class _ZapCutDeviceSongsSheetState extends State<_ZapCutDeviceSongsSheet> {
  List<_ZapCutAudioTrack> _songs = [];
  bool _loading = true;
  String _search = '';
  late String _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _load();
  }

  Future<void> _load() async {
    final list = await _ZapCutLocalAudioScanner.scanSongs();
    if (!mounted) return;
    setState(() {
      _songs = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.trim().toLowerCase();

    List<_ZapCutAudioTrack> filtered = _songs.where((s) {
      final tabOk = _filter == 'All' ||
          (_filter == 'Hindi' && s.isHindi) ||
          (_filter == 'English' && !s.isHindi);
      if (query.isEmpty) return tabOk;
      return s.title.toLowerCase().contains(query) ||
          s.artist.toLowerCase().contains(query);
    }).toList();

    if (query.isNotEmpty && filtered.isEmpty) {
      filtered = [
        _ZapCutAudioTrack(
          id: 'custom_${query.hashCode.abs()}',
          title: _search.trim(),
          artist: _filter == 'English' ? 'English Song' : 'Hindi Song',
          path: '',
          isHindi: _filter != 'English',
          duration: const Duration(seconds: 180),
        ),
      ];
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(4)),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'My Music • Hindi • English',
              style: TextStyle(
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Koi bhi gana likh kar search karein...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
                filled: true,
                fillColor: const Color(0xFF212634),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['All', 'Hindi', 'English'].map((tab) {
              final sel = _filter == tab;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(tab),
                  selected: sel,
                  selectedColor: Colors.amber,
                  onSelected: (_) => setState(() => _filter = tab),
                ),
              );
            }).toList(),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.amber))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final song = filtered[i];
                      return ListTile(
                        leading:
                            const Icon(Icons.music_note, color: Colors.amber),
                        title: Text(song.title,
                            style: const TextStyle(color: Colors.white)),
                        subtitle: Text(
                          song.artist,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12),
                        ),
                        trailing: const Icon(Icons.add_circle_outline,
                            color: Colors.amber),
                        onTap: () => Navigator.pop(context, song),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HubCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF14161D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
