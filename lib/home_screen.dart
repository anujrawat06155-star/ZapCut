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
import 'package:video_player/video_player.dart';

enum _StudioMode { hub, video, photo, collage }

class _RatioOption {
  final String label;
  final String shortTag;
  final double ratio;
  final int exportWidth;
  final int exportHeight;

  const _RatioOption({
    required this.label,
    required this.shortTag,
    required this.ratio,
    required this.exportWidth,
    required this.exportHeight,
  });
}

class _FilterPreset {
  final String name;
  final List<double>? matrix;

  const _FilterPreset({required this.name, this.matrix});
}

class _BackgroundPreset {
  final String name;
  final List<Color> colors;

  const _BackgroundPreset({required this.name, required this.colors});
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

class _OverlayItem {
  final String id;
  final bool isSticker;
  String content;
  Color color;
  double fontSize;
  Offset normalizedPos;

  _OverlayItem({
    required this.id,
    required this.isSticker,
    required this.content,
    this.color = Colors.white,
    this.fontSize = 24.0,
    this.normalizedPos = const Offset(0.5, 0.35),
  });
}

class _ZapCutAudioTrack {
  final String id;
  final String title;
  final String artist;
  final String category;
  final String? filePath;
  final String? assetPath;
  final Duration duration;
  final Duration startOffset;
  final double volumePercent;
  final double speed;
  final bool loop;
  final bool denoise;
  final bool voiceEnhance;
  final String eqPreset;
  final String voiceEffect;

  const _ZapCutAudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.category,
    this.filePath,
    this.assetPath,
    this.duration = const Duration(minutes: 3, seconds: 40),
    this.startOffset = Duration.zero,
    this.volumePercent = 100.0,
    this.speed = 1.0,
    this.loop = false,
    this.denoise = false,
    this.voiceEnhance = false,
    this.eqPreset = 'Normal',
    this.voiceEffect = 'None',
  });

  _ZapCutAudioTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? category,
    String? filePath,
    String? assetPath,
    Duration? duration,
    Duration? startOffset,
    double? volumePercent,
    double? speed,
    bool? loop,
    bool? denoise,
    bool? voiceEnhance,
    String? eqPreset,
    String? voiceEffect,
  }) {
    return _ZapCutAudioTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      category: category ?? this.category,
      filePath: filePath ?? this.filePath,
      assetPath: assetPath ?? this.assetPath,
      duration: duration ?? this.duration,
      startOffset: startOffset ?? this.startOffset,
      volumePercent: volumePercent ?? this.volumePercent,
      speed: speed ?? this.speed,
      loop: loop ?? this.loop,
      denoise: denoise ?? this.denoise,
      voiceEnhance: voiceEnhance ?? this.voiceEnhance,
      eqPreset: eqPreset ?? this.eqPreset,
      voiceEffect: voiceEffect ?? this.voiceEffect,
    );
  }
}

class _ZapCutCatalogGenerator {
  static const List<String> _featuredTitles = [
    'Slip And Slide',
    'Piya',
    'Believe',
    'Rise',
    'Take Flight',
    'Let the Mystery Unfold',
    'Neon Pulse',
    'Midnight Drift',
    'Golden Horizon',
    'Electric Mirage',
    'Velvet Echo',
    'Skyline Runner',
  ];

  static const List<String> _featuredGenres = [
    'Electronic',
    'Ethnic',
    'Trailer',
    'Ambient',
    'Game',
    'Pop',
    'Hip Hop',
  ];

  static const List<String> _hindiTitles = [
    'Dil Dhadakne Do',
    'Kesariya Vibe',
    'Raat Ki Baatein',
    'Desi Beat Dhamaka',
    'Safar Zindagi Ka',
    'Tere Bin Saansein',
    'Ishq Wala Groove',
    'Chandni Raat',
    'Dhol Nagada',
    'Mehfil-e-Mohabbat',
    'Banjara Safar',
    'Mast Malang',
  ];

  static const List<String> _hindiGenres = [
    'Hindi Reel',
    'Hindi Romantic',
    'Hindi Lofi',
    'Hindi Dance',
    'Hindi Acoustic',
    'Hindi Sufi',
  ];

  static const List<String> _sfxPrefixes = [
    'Whoosh Fast Cut',
    'Bass Impact Drop',
    'Pop Notification Ding',
    'Cinematic Risers',
    'Glitch Sweep',
    'Comedy Boing',
    'Laser Zap',
    'Sub Boom Hit',
    'Sparkle Chime',
    'Camera Shutter',
  ];

  static const List<String> _sfxGenres = [
    'Transition',
    'Beat FX',
    'Alert',
    'Cinematic',
    'Comedy',
    'Gaming',
  ];

  static List<_ZapCutAudioTrack> buildFeatured10000() {
    return List.generate(10000, (i) {
      final base = _featuredTitles[i % _featuredTitles.length];
      final genre = _featuredGenres[i % _featuredGenres.length];
      final sec = 110 + ((i * 19) % 145);
      final title = i < _featuredTitles.length ? base : '$base #${i + 1}';
      return _ZapCutAudioTrack(
        id: 'feat_$i',
        title: title,
        artist: '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
        category: 'Featured',
        duration: Duration(seconds: sec),
      );
    });
  }

  static List<_ZapCutAudioTrack> buildHindi10000() {
    return List.generate(10000, (i) {
      final base = _hindiTitles[i % _hindiTitles.length];
      final genre = _hindiGenres[i % _hindiGenres.length];
      final sec = 120 + ((i * 17) % 130);
      final title = i < _hindiTitles.length ? base : '$base #${i + 1}';
      return _ZapCutAudioTrack(
        id: 'hindi_$i',
        title: title,
        artist: '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
        category: 'Hindi Song',
        duration: Duration(seconds: sec),
      );
    });
  }

  static List<_ZapCutAudioTrack> buildEffectsList() {
    return List.generate(300, (i) {
      final base = _sfxPrefixes[i % _sfxPrefixes.length];
      final genre = _sfxGenres[i % _sfxGenres.length];
      final sec = 1 + (i % 5);
      final title = i < _sfxPrefixes.length ? base : '$base ${i + 1}';
      return _ZapCutAudioTrack(
        id: 'sfx_$i',
        title: title,
        artist: '0:0$sec • $genre',
        category: 'Effects',
        duration: Duration(seconds: sec),
      );
    });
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
    '.opus',
    '.amr',
    '.3gp',
  ];

  static Future<List<_ZapCutAudioTrack>> scanAllLocalAudio() async {
    final List<_ZapCutAudioTrack> found = [];
    final Set<String> seenPaths = {};

    final List<String> folders = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Recordings',
      '/storage/emulated/0/Audio',
      '/storage/emulated/0/Ringtones',
      '/storage/emulated/0/Notifications',
      '/storage/emulated/0/Alarms',
      '/storage/emulated/0/MIUI/sound_recorder',
      '/storage/emulated/0/Sounds',
      '/storage/emulated/0/Android/media',
    ];

    try {
      final appDoc = await getApplicationDocumentsDirectory();
      final extDir = await getExternalStorageDirectory();
      if (extDir != null) folders.add(extDir.path);
      folders.add(appDoc.path);
    } catch (_) {}

    int counter = 0;
    for (final folderPath in folders) {
      final dir = Directory(folderPath);
      if (!await dir.exists()) continue;

      try {
        await for (final entity
            in dir.list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;
          if (seenPaths.contains(entity.path)) continue;

          final lower = entity.path.toLowerCase();
          if (!_extensions.any(lower.endsWith)) continue;

          seenPaths.add(entity.path);
          final fileName = entity.path.split(Platform.pathSeparator).last;
          final title = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');

          String label = 'All • Audio';
          if (lower.contains('record') ||
              lower.contains('voice') ||
              lower.contains('call') ||
              lower.contains('aud')) {
            label = 'All • Recording';
          } else if (lower.contains('ringtone') ||
              lower.contains('alarm') ||
              lower.contains('notif')) {
            label = 'All • Ringtone';
          }

          counter++;
          found.add(
            _ZapCutAudioTrack(
              id: 'local_${counter}_${entity.path.hashCode.abs()}',
              title: title,
              artist: label,
              category: 'My Music',
              filePath: entity.path,
              duration: const Duration(minutes: 1, seconds: 0),
            ),
          );
        }
      } catch (_) {}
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
  bool isMuted;
  bool isReversed;
  bool isFrozen;

  _ClipSegment({
    required this.id,
    required this.file,
    required this.sourceDurationMs,
    required this.startMs,
    required this.endMs,
    this.isMuted = false,
    this.isReversed = false,
    this.isFrozen = false,
  });

  double get durationMs => (endMs - startMs).clamp(100.0, sourceDurationMs);

  _ClipSegment copyWith({
    String? id,
    File? file,
    double? sourceDurationMs,
    double? startMs,
    double? endMs,
    bool? isMuted,
    bool? isReversed,
    bool? isFrozen,
  }) {
    return _ClipSegment(
      id: id ?? this.id,
      file: file ?? this.file,
      sourceDurationMs: sourceDurationMs ?? this.sourceDurationMs,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      isMuted: isMuted ?? this.isMuted,
      isReversed: isReversed ?? this.isReversed,
      isFrozen: isFrozen ?? this.isFrozen,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final GlobalKey _photoBoundaryKey = GlobalKey();
  final GlobalKey _collageBoundaryKey = GlobalKey();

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
  final Map<String, dynamic> _clipThumbnailsCache = {};
  final Set<String> _extractingThumbPaths = {};

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;

  final List<dynamic> _undoStack = [];
  final List<dynamic> _redoStack = [];

  String _selectedExportRes = '1080p';
  final int _selectedExportFps = 30;
  bool _isSaving = false;
  String _exportStatusText = '';

  bool _isInAudioMode = false;
  String _activeAudioSubTool = '';
  String _audioTab = 'Featured';
  String? _playingTrackId;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 100.0;
  int _extractCounter = 0;

  final List<_ZapCutAudioTrack> _addedAudioTracks = [];
  String? _selectedAudioTrackId;

  late final List<_ZapCutAudioTrack> _featuredSongs =
      _ZapCutCatalogGenerator.buildFeatured10000();
  late final List<_ZapCutAudioTrack> _hindiSongs =
      _ZapCutCatalogGenerator.buildHindi10000();
  late final List<_ZapCutAudioTrack> _soundEffects =
      _ZapCutCatalogGenerator.buildEffectsList();

  double _volumePercent = 100.0;
  double _playbackSpeed = 1.0;
  int _selectedBgIndex = 0;
  int _selectedFilterIndex = 0;
  int _quarterTurns = 0;
  bool _fitMode = true;
  bool _flipHorizontal = false;
  bool _flipVertical = false;
  String _animationPreset = 'None';
  String _maskMode = 'None';
  String _cutoutMode = 'None';
  String _voiceEffectName = 'None';
  bool _aiCutActive = false;
  bool _stabilizerActive = false;
  bool _enhanceActive = false;

  final List<_OverlayItem> _overlays = [];
  String? _selectedOverlayId;
  final TextEditingController _textOverlayController =
      TextEditingController(text: 'ZapCut');

  String _activeTool = 'Canvas';
  bool _showToolDrawer = false;

  File? _photoFile;
  double _photoBrightness = 0.0;
  int _photoQuarterTurns = 0;
  bool _photoFlipH = false;
  bool _isSavingPhoto = false;

  List<File> _collageFiles = [];
  int _selectedCollageSlot = 0;
  bool _collageSmartFit = true;
  double _collageGap = 6.0;
  bool _isSavingCollage = false;

  static const List<_RatioOption> _allRatios = [
    _RatioOption(
        label: '9:16',
        shortTag: '9:16',
        ratio: 9 / 16,
        exportWidth: 720,
        exportHeight: 1280),
    _RatioOption(
        label: '16:9',
        shortTag: '16:9',
        ratio: 16 / 9,
        exportWidth: 1280,
        exportHeight: 720),
    _RatioOption(
        label: '1:1',
        shortTag: '1:1',
        ratio: 1 / 1,
        exportWidth: 1080,
        exportHeight: 1080),
    _RatioOption(
        label: '4:5',
        shortTag: '4:5',
        ratio: 4 / 5,
        exportWidth: 864,
        exportHeight: 1080),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
    _FilterPreset(
      name: 'Warm Reel',
      matrix: [
        1.26, 0.05, 0, 0, 10,
        0, 1.08, 0, 0, 5,
        0, 0, 0.86, 0, -5,
        0, 0, 0, 1, 0
      ],
    ),
    _FilterPreset(
      name: 'Crisp Pop',
      matrix: [
        1.22, 0, 0, 0, 8,
        0, 1.18, 0, 0, 8,
        0, 0, 1.22, 0, 8,
        0, 0, 0, 1, 0
      ],
    ),
    _FilterPreset(
      name: 'Dramatic B&W',
      matrix: [
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
        0, 0, 0, 1, 0
      ],
    ),
  ];

  static const List<_BackgroundPreset> _backgrounds = [
    _BackgroundPreset(
        name: 'Dark', colors: [Color(0xFF0A0B0E), Color(0xFF141720)]),
    _BackgroundPreset(
        name: 'Sunset', colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
    _BackgroundPreset(
        name: 'Ocean', colors: [Color(0xFF1FA2FF), Color(0xFF12D8FA)]),
    _BackgroundPreset(
        name: 'Violet', colors: [Color(0xFF833AB4), Color(0xFFFD1D1D)]),
  ];

  static const List<String> _stickerPacks = [
    '🔥',
    '⚡',
    '👑',
    '🎯',
    '❤️',
    '😂',
    '🚀',
    '🏏',
  ];

  static const List<_ToolButtonSpec> _mainVideoTools = [
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note),
    _ToolButtonSpec(
        id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.title),
    _ToolButtonSpec(id: 'Effect', label: 'Effect', icon: Icons.auto_awesome),
    _ToolButtonSpec(id: 'Filter', label: 'Filter', icon: Icons.filter_vintage),
    _ToolButtonSpec(id: 'PIP', label: 'PIP', icon: Icons.picture_in_picture_alt),
    _ToolButtonSpec(id: 'Precut', label: 'Precut', icon: Icons.content_cut),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Background', label: 'BG', icon: Icons.wallpaper),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(
        id: 'Animation', label: 'Animation', icon: Icons.animation),
    _ToolButtonSpec(id: 'AI Cut', label: 'AI Cut', icon: Icons.auto_fix_high),
    _ToolButtonSpec(id: 'Voice', label: 'Voice', icon: Icons.record_voice_over),
    _ToolButtonSpec(id: 'Replace', label: 'Replace', icon: Icons.swap_horiz),
    _ToolButtonSpec(
        id: 'Voice Effect', label: 'Voice FX', icon: Icons.graphic_eq),
    _ToolButtonSpec(
        id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all_outlined),
    _ToolButtonSpec(
        id: 'Rotate', label: 'Rotate', icon: Icons.rotate_90_degrees_cw),
    _ToolButtonSpec(id: 'Flip', label: 'Flip', icon: Icons.flip),
    _ToolButtonSpec(id: 'Freeze', label: 'Freeze', icon: Icons.ac_unit),
    _ToolButtonSpec(id: 'Capture', label: 'Capture', icon: Icons.camera_alt),
    _ToolButtonSpec(id: 'Reverse', label: 'Reverse', icon: Icons.fast_rewind),
    _ToolButtonSpec(id: 'Crop', label: 'Crop', icon: Icons.crop),
    _ToolButtonSpec(id: 'Switch', label: 'Switch', icon: Icons.sync),
    _ToolButtonSpec(id: 'Enhance', label: 'Enhance', icon: Icons.hd),
    _ToolButtonSpec(
        id: 'Stabilizer', label: 'Stabilize', icon: Icons.vibration),
    _ToolButtonSpec(id: 'Cutout', label: 'Cutout', icon: Icons.person_remove),
    _ToolButtonSpec(id: 'Mask', label: 'Mask', icon: Icons.gradient),
  ];

  static const List<_ToolButtonSpec> _audioTopFourTools = [
    _ToolButtonSpec(
      id: 'Music',
      label: 'Music+',
      icon: Icons.library_music,
      accentColor: Color(0xFFB57BFF),
    ),
    _ToolButtonSpec(
      id: 'Effects',
      label: 'Effects+',
      icon: Icons.auto_awesome_motion,
      accentColor: Colors.pinkAccent,
    ),
    _ToolButtonSpec(
      id: 'Record',
      label: 'Record+',
      icon: Icons.mic,
      accentColor: Colors.redAccent,
    ),
    _ToolButtonSpec(
      id: 'AI Speech',
      label: 'AI Speech',
      icon: Icons.spatial_audio_off,
      accentColor: Colors.orangeAccent,
    ),
  ];

  static const List<_ToolButtonSpec> _audioModeTools = [
    _ToolButtonSpec(
      id: 'Music',
      label: 'Music+',
      icon: Icons.library_music,
      accentColor: Color(0xFFB57BFF),
    ),
    _ToolButtonSpec(
      id: 'Effects',
      label: 'Effects+',
      icon: Icons.auto_awesome_motion,
      accentColor: Colors.pinkAccent,
    ),
    _ToolButtonSpec(
      id: 'Record',
      label: 'Record+',
      icon: Icons.mic,
      accentColor: Colors.redAccent,
    ),
    _ToolButtonSpec(
      id: 'AI Speech',
      label: 'AI Speech',
      icon: Icons.spatial_audio_off,
      accentColor: Colors.orangeAccent,
    ),
    _ToolButtonSpec(id: 'Edit', label: 'Edit', icon: Icons.edit),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline),
    _ToolButtonSpec(id: 'Pick', label: 'Pick...', icon: Icons.audiotrack),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(
      id: 'Voice Enhance',
      label: 'Enhance',
      icon: Icons.tune,
    ),
    _ToolButtonSpec(id: 'EQ', label: 'EQ', icon: Icons.equalizer),
    _ToolButtonSpec(id: 'Beat', label: 'Beat', icon: Icons.album),
    _ToolButtonSpec(
      id: 'Voice Effect',
      label: 'Voice FX',
      icon: Icons.record_voice_over,
    ),
    _ToolButtonSpec(
      id: 'Denoise',
      label: 'Denoise',
      icon: Icons.noise_control_off,
    ),
    _ToolButtonSpec(id: 'Loop', label: 'Loop', icon: Icons.repeat),
    _ToolButtonSpec(
      id: 'Move Here',
      label: 'Move Here',
      icon: Icons.open_with,
    ),
    _ToolButtonSpec(
      id: 'Edit Tracks',
      label: 'Edit Tracks',
      icon: Icons.checklist,
    ),
    _ToolButtonSpec(id: 'Copy', label: 'Copy', icon: Icons.content_copy),
    _ToolButtonSpec(
      id: 'Duplicate',
      label: 'Duplicate',
      icon: Icons.copy_all_outlined,
    ),
  ];

  _RatioOption _selectedRatio = _allRatios.first;

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isAudioPlaying = state == PlayerState.playing;
        if (state == PlayerState.completed || state == PlayerState.stopped) {
          _playingTrackId = null;
        }
      });
    });
  }

  void _pushUndoSnapshot() {
    _undoStack.add({
      'segments': _segments
          .map((s) => s.copyWith(
              startMs: s.startMs,
              endMs: s.endMs,
              isMuted: s.isMuted,
              isReversed: s.isReversed,
              isFrozen: s.isFrozen))
          .toList(),
      'selectedSegmentIndex': _selectedSegmentIndex,
      'cursorMs': _cursorMs,
      'audioTracks': List<_ZapCutAudioTrack>.from(_addedAudioTracks),
      'selectedAudioTrackId': _selectedAudioTrackId,
      'quarterTurns': _quarterTurns,
      'flipHorizontal': _flipHorizontal,
      'flipVertical': _flipVertical,
      'playbackSpeed': _playbackSpeed,
      'volumePercent': _volumePercent,
      'selectedFilterIndex': _selectedFilterIndex,
      'selectedBgIndex': _selectedBgIndex,
      'fitMode': _fitMode,
    });
    if (_undoStack.length > 30) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _applySnapshot(Map<String, dynamic> snap) {
    setState(() {
      _segments
        ..clear()
        ..addAll(List<_ClipSegment>.from(snap['segments'] as List));
      _selectedSegmentIndex = snap['selectedSegmentIndex'] as int? ?? 0;
      _cursorMs = snap['cursorMs'] as double? ?? 0.0;
      _addedAudioTracks
        ..clear()
        ..addAll(List<_ZapCutAudioTrack>.from(snap['audioTracks'] as List));
      _selectedAudioTrackId = snap['selectedAudioTrackId'] as String?;
      _quarterTurns = snap['quarterTurns'] as int? ?? 0;
      _flipHorizontal = snap['flipHorizontal'] as bool? ?? false;
      _flipVertical = snap['flipVertical'] as bool? ?? false;
      _playbackSpeed = snap['playbackSpeed'] as double? ?? 1.0;
      _volumePercent = snap['volumePercent'] as double? ?? 100.0;
      _selectedFilterIndex = snap['selectedFilterIndex'] as int? ?? 0;
      _selectedBgIndex = snap['selectedBgIndex'] as int? ?? 0;
      _fitMode = snap['fitMode'] as bool? ?? true;
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add({
      'segments': List<_ClipSegment>.from(_segments),
      'selectedSegmentIndex': _selectedSegmentIndex,
      'cursorMs': _cursorMs,
      'audioTracks': List<_ZapCutAudioTrack>.from(_addedAudioTracks),
      'selectedAudioTrackId': _selectedAudioTrackId,
      'quarterTurns': _quarterTurns,
      'flipHorizontal': _flipHorizontal,
      'flipVertical': _flipVertical,
      'playbackSpeed': _playbackSpeed,
      'volumePercent': _volumePercent,
      'selectedFilterIndex': _selectedFilterIndex,
      'selectedBgIndex': _selectedBgIndex,
      'fitMode': _fitMode,
    });
    _applySnapshot(_undoStack.removeLast() as Map<String, dynamic>);
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add({
      'segments': List<_ClipSegment>.from(_segments),
      'selectedSegmentIndex': _selectedSegmentIndex,
      'cursorMs': _cursorMs,
      'audioTracks': List<_ZapCutAudioTrack>.from(_addedAudioTracks),
      'selectedAudioTrackId': _selectedAudioTrackId,
      'quarterTurns': _quarterTurns,
      'flipHorizontal': _flipHorizontal,
      'flipVertical': _flipVertical,
      'playbackSpeed': _playbackSpeed,
      'volumePercent': _volumePercent,
      'selectedFilterIndex': _selectedFilterIndex,
      'selectedBgIndex': _selectedBgIndex,
      'fitMode': _fitMode,
    });
    _applySnapshot(_redoStack.removeLast() as Map<String, dynamic>);
  }

  _ClipSegment? get _currentSegment {
    if (_segments.isEmpty) return null;
    return _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
  }

  bool get _isCurrentClipMuted => _currentSegment?.isMuted ?? false;

  _ZapCutAudioTrack? get _selectedAudioTrack {
    if (_selectedAudioTrackId != null) {
      for (final t in _addedAudioTracks) {
        if (t.id == _selectedAudioTrackId) return t;
      }
    }
    return _addedAudioTracks.isNotEmpty ? _addedAudioTracks.last : null;
  }

  int _findTargetAudioTrackIndex() {
    if (_addedAudioTracks.isEmpty) return -1;
    if (_selectedAudioTrackId != null) {
      final selIdx =
          _addedAudioTracks.indexWhere((t) => t.id == _selectedAudioTrackId);
      if (selIdx != -1) return selIdx;
    }
    final cMs = _cursorMs.round();
    for (int i = 0; i < _addedAudioTracks.length; i++) {
      final tr = _addedAudioTracks[i];
      final start = tr.startOffset.inMilliseconds;
      final end = start + tr.duration.inMilliseconds;
      if (cMs >= start && cMs <= end) return i;
    }
    return _addedAudioTracks.length - 1;
  }

  double get _totalTimelineMs {
    double sum = 0;
    for (final s in _segments) {
      sum += s.durationMs;
    }
    return sum;
  }

  double _effectivePlayerGain() {
    if (_isCurrentClipMuted || _volumePercent <= 0.0) return 0.0;
    return (_volumePercent / 100.0).clamp(0.0, 1.0);
  }

  double _effectiveSpeed() => _playbackSpeed.clamp(0.25, 4.0).toDouble();

  void _updateSelectedTrack(_ZapCutAudioTrack Function(_ZapCutAudioTrack) fn) {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    setState(() {
      _selectedAudioTrackId = _addedAudioTracks[idx].id;
      _addedAudioTracks[idx] = fn(_addedAudioTracks[idx]);
    });
  }

  void _enterAudioSubMode({String initialTab = 'Featured'}) {
    unawaited(_controller?.pause());
    setState(() {
      _isInAudioMode = true;
      _activeAudioSubTool = '';
      _audioTab = initialTab;
      _showToolDrawer = false;
      if (_selectedAudioTrackId == null && _addedAudioTracks.isNotEmpty) {
        _selectedAudioTrackId = _addedAudioTracks.last.id;
      }
    });
  }

  void _confirmAndExitAudioSubMode() {
    setState(() {
      _isInAudioMode = false;
      _activeAudioSubTool = '';
      _showToolDrawer = false;
    });
  }

  Future<String?> _ensurePlayableAudioFile(_ZapCutAudioTrack track) async {
    if (track.filePath != null && track.filePath!.isNotEmpty) {
      final f = File(track.filePath!);
      if (await f.exists() && await f.length() > 0) {
        return f.path;
      }
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final bucket = track.title.hashCode.abs() % 12;
      final toneFile = File('${tempDir.path}/zapcut_melody_$bucket.wav');
      if (!await toneFile.exists() || await toneFile.length() == 0) {
        const int sampleRate = 22050;
        const int seconds = 6;
        const int numSamples = sampleRate * seconds;
        const int numChannels = 1;
        const int bitsPerSample = 16;
        final int byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
        const int blockAlign = numChannels * (bitsPerSample ~/ 8);
        final int dataSize = numSamples * blockAlign;

        final bytes = ByteData(44 + dataSize);
        bytes.setUint8(0, 0x52);
        bytes.setUint8(1, 0x49);
        bytes.setUint8(2, 0x46);
        bytes.setUint8(3, 0x46);
        bytes.setUint32(4, 36 + dataSize, Endian.little);
        bytes.setUint8(8, 0x57);
        bytes.setUint8(9, 0x41);
        bytes.setUint8(10, 0x56);
        bytes.setUint8(11, 0x45);
        bytes.setUint8(12, 0x66);
        bytes.setUint8(13, 0x6D);
        bytes.setUint8(14, 0x74);
        bytes.setUint8(15, 0x20);
        bytes.setUint32(16, 16, Endian.little);
        bytes.setUint16(20, 1, Endian.little);
        bytes.setUint16(22, numChannels, Endian.little);
        bytes.setUint32(24, sampleRate, Endian.little);
        bytes.setUint32(28, byteRate, Endian.little);
        bytes.setUint16(32, blockAlign, Endian.little);
        bytes.setUint16(34, bitsPerSample, Endian.little);
        bytes.setUint8(36, 0x64);
        bytes.setUint8(37, 0x61);
        bytes.setUint8(38, 0x74);
        bytes.setUint8(39, 0x61);
        bytes.setUint32(40, dataSize, Endian.little);

        const notes = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25];
        final baseFreq = notes[bucket % notes.length];
        for (int i = 0; i < numSamples; i++) {
          final double t = i / sampleRate;
          final noteFreq =
              baseFreq * ((i ~/ (sampleRate ~/ 2)) % 2 == 0 ? 1.0 : 1.25);
          final double env = math.min(1.0, i / (sampleRate * 0.06)) *
              math.min(1.0, (numSamples - i) / (sampleRate * 0.1));
          final double sampleVal =
              math.sin(2 * math.pi * noteFreq * t) * 0.25 * env;
          final int pcm = (sampleVal * 32767).round().clamp(-32768, 32767);
          bytes.setInt16(44 + i * 2, pcm, Endian.little);
        }
        await toneFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      }
      return toneFile.path;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _playFullTrack(_ZapCutAudioTrack track,
      {Duration? position}) async {
    await _audioPlayer.stop();
    final vol = (track.volumePercent / 100.0).clamp(0.0, 1.0);
    await _audioPlayer.setVolume(vol > 0 ? vol : 0.9);
    await _audioPlayer.setPlaybackRate(track.speed.clamp(0.5, 2.0));
    await _audioPlayer.setReleaseMode(
      track.loop ? ReleaseMode.loop : ReleaseMode.stop,
    );

    try {
      if (track.assetPath != null && track.assetPath!.isNotEmpty) {
        await _audioPlayer.play(
          AssetSource(track.assetPath!),
          position: position ?? Duration.zero,
        );
        return true;
      }
      final playablePath = await _ensurePlayableAudioFile(track);
      if (playablePath != null && playablePath.isNotEmpty) {
        await _audioPlayer.play(
          DeviceFileSource(playablePath),
          position: position ?? Duration.zero,
        );
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> _syncAudioWithTimeline({required bool shouldPlay}) async {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    final activeTrack = _addedAudioTracks[idx];

    if (shouldPlay) {
      final offsetMs = (_cursorMs - activeTrack.startOffset.inMilliseconds)
          .clamp(0.0, activeTrack.duration.inMilliseconds.toDouble())
          .round();
      final started = await _playFullTrack(
        activeTrack,
        position: Duration(milliseconds: offsetMs),
      );
      if (mounted) {
        setState(() {
          _selectedAudioTrackId = activeTrack.id;
          _isAudioPlaying = started;
          _playingTrackId = started ? activeTrack.id : null;
        });
      }
    } else {
      await _audioPlayer.pause();
      if (mounted) {
        setState(() {
          _isAudioPlaying = false;
          _playingTrackId = null;
        });
      }
    }
  }

  Future<void> _toggleTrackPreview(_ZapCutAudioTrack track) async {
    if (_playingTrackId == track.id && _isAudioPlaying) {
      await _audioPlayer.pause();
      if (mounted) {
        setState(() {
          _playingTrackId = null;
          _isAudioPlaying = false;
        });
      }
      return;
    }

    final started = await _playFullTrack(track, position: Duration.zero);
    if (!mounted) return;
    setState(() {
      _playingTrackId = started ? track.id : null;
      _isAudioPlaying = started;
    });
  }

  Future<void> _addTrackToTimeline(_ZapCutAudioTrack chosen,
      {bool isExtracted = false}) async {
    if (!mounted) return;
    _pushUndoSnapshot();
    final ensuredPath = await _ensurePlayableAudioFile(chosen);
    final track = chosen.copyWith(
      id: 'track_${DateTime.now().microsecondsSinceEpoch}',
      category: isExtracted ? 'Extracted' : chosen.category,
      filePath: ensuredPath ?? chosen.filePath,
      startOffset: Duration(milliseconds: _cursorMs.round()),
      volumePercent: _bgMusicVolumePercent,
    );

    setState(() {
      _isInAudioMode = true;
      _activeAudioSubTool = '';
      _addedAudioTracks.add(track);
      _selectedAudioTrackId = track.id;
      _showToolDrawer = false;
    });

    final started = await _playFullTrack(track, position: Duration.zero);
    if (mounted) {
      setState(() {
        _isAudioPlaying = started;
        _playingTrackId = started ? track.id : null;
      });
    }
  }

  Future<void> _openAudioScreen({String? startTab}) async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _playingTrackId = null;
      _isAudioPlaying = false;
    });

    final chosen = await showModalBottomSheet<_ZapCutAudioTrack>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141519),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ZapCutAudioPickerSheet(
        initialTab: startTab ?? _audioTab,
        featuredSongs: _featuredSongs,
        hindiSongs: _hindiSongs,
        effectsSongs: _soundEffects,
        onPreviewTrack: _toggleTrackPreview,
        onPickFromFiles: _pickPhoneAudioFileAndReturnTrack,
        onExtractFromVideo: _extractAudioFromPickedVideo,
      ),
    );

    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _playingTrackId = null;
      _isAudioPlaying = false;
    });

    if (chosen != null) {
      await _addTrackToTimeline(chosen,
          isExtracted: chosen.category == 'Extracted');
    }
  }

  Future<_ZapCutAudioTrack?> _pickPhoneAudioFileAndReturnTrack() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return null;
      final path = result.files.single.path;
      if (path == null || !File(path).existsSync()) return null;

      final name = result.files.single.name;
      final title = name.replaceAll(RegExp(r'\.[^.]+$'), '');
      return _ZapCutAudioTrack(
        id: 'picked_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        artist: 'My Music',
        category: 'My Music',
        filePath: path,
        duration: const Duration(minutes: 1, seconds: 0),
        startOffset: Duration(milliseconds: _cursorMs.round()),
        volumePercent: _bgMusicVolumePercent,
      );
    } catch (_) {
      return null;
    }
  }

  Future<_ZapCutAudioTrack?> _extractAudioFromPickedVideo() async {
    try {
      final XFile? vid = await _picker.pickVideo(source: ImageSource.gallery);
      if (vid == null || !mounted) return null;
      final tempDir = await getTemporaryDirectory();
      _extractCounter++;
      final label = 'Extract ${_extractCounter.toString().padLeft(2, '0')}';
      final outPath =
          '${tempDir.path}/ZapCut_${label.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final cmd =
          '-y -i ${_escapeFfArg(vid.path)} -vn -c:a aac ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      final outFile = File(outPath);
      if (ReturnCode.isSuccess(rc) && outFile.existsSync()) {
        return _ZapCutAudioTrack(
          id: 'extract_${DateTime.now().microsecondsSinceEpoch}',
          title: label,
          artist: 'Extracted Audio',
          category: 'Extracted',
          filePath: outPath,
          duration: const Duration(minutes: 1, seconds: 30),
          startOffset: Duration(milliseconds: _cursorMs.round()),
        );
      }
    } catch (_) {}
    return null;
  }

  Future<void> _extractAudioFromCurrentVideoClip() async {
    final seg = _currentSegment;
    if (seg == null) return;
    try {
      final tempDir = await getTemporaryDirectory();
      _extractCounter++;
      final label = 'Extract ${_extractCounter.toString().padLeft(2, '0')}';
      final outPath =
          '${tempDir.path}/ZapCut_ClipExtract_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final cmd =
          '-y -i ${_escapeFfArg(seg.file.path)} -vn -c:a aac ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      final outFile = File(outPath);
      if (ReturnCode.isSuccess(rc) && outFile.existsSync()) {
        await _addTrackToTimeline(
          _ZapCutAudioTrack(
            id: 'clip_extract_${DateTime.now().microsecondsSinceEpoch}',
            title: label,
            artist: 'Extracted from Video',
            category: 'Extracted',
            filePath: outPath,
            duration: Duration(milliseconds: seg.durationMs.round()),
            startOffset: Duration(milliseconds: _cursorMs.round()),
          ),
          isExtracted: true,
        );
      }
    } catch (_) {}
  }

  void _splitSelectedAudioTrack() {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    _pushUndoSnapshot();
    final track = _addedAudioTracks[idx];

    final cursorDur = Duration(milliseconds: _cursorMs.round());
    final startDur = track.startOffset;
    final endDur = track.startOffset + track.duration;

    final Duration splitPoint;
    if (cursorDur > startDur + const Duration(milliseconds: 150) &&
        cursorDur < endDur - const Duration(milliseconds: 150)) {
      splitPoint = cursorDur;
    } else {
      splitPoint = startDur + (track.duration ~/ 2);
    }

    final leftDur = splitPoint - startDur;
    final rightDur = endDur - splitPoint;
    if (leftDur.inMilliseconds < 100 || rightDur.inMilliseconds < 100) return;

    final left = track.copyWith(
      id: '${track.id}_L_${DateTime.now().microsecondsSinceEpoch}',
      duration: leftDur,
    );
    final right = track.copyWith(
      id: '${track.id}_R_${DateTime.now().microsecondsSinceEpoch}',
      startOffset: splitPoint,
      duration: rightDur,
    );

    setState(() {
      _addedAudioTracks.removeAt(idx);
      _addedAudioTracks.insertAll(idx, [left, right]);
      _selectedAudioTrackId = right.id;
      _activeAudioSubTool = '';
    });
  }

  void _deleteSelectedAudioTrack() {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    _pushUndoSnapshot();
    setState(() {
      _addedAudioTracks.removeAt(idx);
      _selectedAudioTrackId =
          _addedAudioTracks.isNotEmpty ? _addedAudioTracks.last.id : null;
      _activeAudioSubTool = '';
      if (_addedAudioTracks.isEmpty) {
        _isAudioPlaying = false;
        _playingTrackId = null;
      }
    });
    if (_addedAudioTracks.isEmpty) {
      unawaited(_audioPlayer.stop());
    }
  }

  void _duplicateSelectedAudioTrack() {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    _pushUndoSnapshot();
    final track = _addedAudioTracks[idx];
    final copy = track.copyWith(
      id: 'dup_${DateTime.now().microsecondsSinceEpoch}',
      startOffset: track.startOffset + track.duration,
    );
    setState(() {
      _addedAudioTracks.add(copy);
      _selectedAudioTrackId = copy.id;
      _activeAudioSubTool = '';
    });
  }

  void _toggleLoopSelectedAudioTrack() {
    final idx = _findTargetAudioTrackIndex();
    if (idx == -1) return;
    final track = _addedAudioTracks[idx];
    final nextLoop = !track.loop;
    setState(() {
      _selectedAudioTrackId = track.id;
      _addedAudioTracks[idx] = track.copyWith(loop: nextLoop);
      _activeAudioSubTool = '';
    });
    unawaited(_audioPlayer
        .setReleaseMode(nextLoop ? ReleaseMode.loop : ReleaseMode.stop));
  }

  void _addStickerOverlay(String emoji) {
    final item = _OverlayItem(
      id: 'stk_${DateTime.now().microsecondsSinceEpoch}',
      isSticker: true,
      content: emoji,
      fontSize: 38.0,
      normalizedPos: const Offset(0.5, 0.3),
    );
    setState(() {
      _overlays.add(item);
      _selectedOverlayId = item.id;
    });
  }

  void _addTextOverlay() {
    final txt = _textOverlayController.text.trim();
    if (txt.isEmpty) return;
    final item = _OverlayItem(
      id: 'txt_${DateTime.now().microsecondsSinceEpoch}',
      isSticker: false,
      content: txt,
      color: Colors.amber,
      fontSize: 24.0,
      normalizedPos: const Offset(0.5, 0.45),
    );
    setState(() {
      _overlays.add(item);
      _selectedOverlayId = item.id;
    });
  }

  void _deleteSelectedOverlay() {
    if (_selectedOverlayId == null) return;
    setState(() {
      _overlays.removeWhere((o) => o.id == _selectedOverlayId);
      _selectedOverlayId = _overlays.isNotEmpty ? _overlays.last.id : null;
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

  Future<void> _toggleMuteCurrentClip() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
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

    if (ctrl.value.isPlaying || _isAudioPlaying) {
      await ctrl.pause();
      await _syncAudioWithTimeline(shouldPlay: false);
      if (mounted) setState(() {});
    } else {
      await ctrl.setVolume(_effectivePlayerGain());
      await ctrl.setPlaybackSpeed(_effectiveSpeed());
      await ctrl.play();
      await _syncAudioWithTimeline(shouldPlay: true);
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
      final rawTarget = seekLocalMs ?? seg.startMs;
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
    if (_segments.isEmpty || !_controller!.value.isPlaying) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (posMs >= seg.endMs - 8.0) {
      _advanceToNextSegmentOrStop(idx);
      return;
    }

    final currentGlobal =
        (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
            .clamp(0.0, _totalTimelineMs)
            .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 24.0) {
      setState(() => _cursorMs = currentGlobal);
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

      setState(() {
        _selectedSegmentIndex = nextIdx;
        _cursorMs = nextStartGlobal;
      });

      if (_loadedFilePath == nextSeg.file.path &&
          _controller != null &&
          _controller!.value.isInitialized) {
        _controller!.setVolume(gain);
        _controller!.setPlaybackSpeed(_effectiveSpeed());
        _controller!
            .seekTo(Duration(milliseconds: nextSeg.startMs.round()))
            .then((_) {
          if (wasPlaying && mounted) _controller?.play();
          _isAdvancingSegment = false;
        });
      } else {
        _ensureControllerForSegment(nextIdx, seekLocalMs: nextSeg.startMs)
            .then((_) {
          if (wasPlaying && mounted) _controller?.play();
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
        _isAudioPlaying = false;
        _playingTrackId = null;
      });
      _ensureControllerForSegment(0, seekLocalMs: firstSeg.startMs).then((_) {
        _isAdvancingSegment = false;
      });
    }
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
        _isInAudioMode = false;
        _segments.insert(insertIndex, newSeg);
        _selectedSegmentIndex = insertIndex;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
        _showToolDrawer = false;
        _controller = ctrl;
        _loadedFilePath = videoFile.path;
      });

      unawaited(_extractClipThumbnailsIfNeeded(videoFile));
      await ctrl.play();
      await _syncAudioWithTimeline(shouldPlay: true);
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video add nahi ho paayi: $e')),
      );
    }
  }

  Future<void> _replaceCurrentSegment() async {
    if (_segments.isEmpty) return;
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      _pushUndoSnapshot();
      final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
      final f = File(picked.path);
      final ctrl = VideoPlayerController.file(f);
      await ctrl.initialize();
      final durMs =
          ctrl.value.duration.inMilliseconds.clamp(1000, 600000).toDouble();
      await ctrl.dispose();

      setState(() {
        _segments[idx] = _ClipSegment(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          file: f,
          sourceDurationMs: durMs,
          startMs: 0.0,
          endMs: durMs,
        );
      });
      await _ensureControllerForSegment(idx, seekLocalMs: 0.0);
    } catch (_) {}
  }

  void _duplicateCurrentSegment() {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final copy = seg.copyWith(
      id: '${seg.id}_dup_${DateTime.now().microsecondsSinceEpoch}',
    );
    setState(() {
      _segments.insert(idx + 1, copy);
      _selectedSegmentIndex = idx + 1;
    });
  }

  void _freezeAtCursor() {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final seg = _segments[loc.index];
    final freezeSlice = _ClipSegment(
      id: '${seg.id}_frz_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: loc.localMs,
      endMs: (loc.localMs + 1500.0)
          .clamp(loc.localMs + 200.0, seg.sourceDurationMs),
      isMuted: true,
      isFrozen: true,
    );
    setState(() {
      _segments.insert(loc.index + 1, freezeSlice);
      _selectedSegmentIndex = loc.index + 1;
    });
  }

  Future<void> _captureCurrentFrame() async {
    final bytes = await _captureBoundaryPng(_canvasBoundaryKey, pixelRatio: 2.0);
    if (bytes == null || !mounted) return;
    await Gal.putImageBytes(
      bytes,
      name: 'ZapCut_Frame_${DateTime.now().millisecondsSinceEpoch}',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Frame capture ho kar gallery mein save hua!')),
    );
  }

  void _toggleReverseCurrentSegment() {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final seg = _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
    setState(() {
      seg.isReversed = !seg.isReversed;
    });
  }

  void _switchSegmentOrder() {
    if (_segments.length < 2) return;
    _pushUndoSnapshot();
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final nextIdx = (idx + 1) % _segments.length;
    setState(() {
      final item = _segments.removeAt(idx);
      _segments.insert(nextIdx, item);
      _selectedSegmentIndex = nextIdx;
    });
  }

  void _pumpSeekQueue(double localMs) {
    _pendingSeekMs = localMs;
    if (_isSeekingNow) return;
    final now = DateTime.now();
    if (now.difference(_lastSeekDispatch).inMilliseconds < 10) return;
    _lastSeekDispatch = now;
    _isSeekingNow = true;

    Future<void>(() async {
      while (_pendingSeekMs != null && mounted) {
        final target = _pendingSeekMs!;
        _pendingSeekMs = null;
        final ctrl = _controller;
        if (ctrl != null && ctrl.value.isInitialized) {
          try {
            if (ctrl.value.isPlaying) await ctrl.pause();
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
      unawaited(_audioPlayer.pause());
    }
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);

    setState(() {
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
      _isAudioPlaying = false;
    });

    if (_loadedFilePath == _segments[loc.index].file.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      _pumpSeekQueue(loc.localMs);
    } else {
      unawaited(_ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs));
    }
  }

  Future<void> _commitSeekToCursor(double globalMs,
      {bool selectSegment = false}) async {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);

    setState(() {
      _cursorMs = clamped;
      if (selectSegment) _selectedSegmentIndex = loc.index;
    });

    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
    await _controller?.pause();
    await _syncAudioWithTimeline(shouldPlay: false);
    _isDraggingTimeline = false;
    if (mounted) setState(() {});
  }

  Future<void> _selectSegmentAtIndex(int index) async {
    if (index < 0 || index >= _segments.length) return;
    await _controller?.pause();
    await _audioPlayer.pause();
    final seg = _segments[index];
    final startGlobal = _timelineOffsetOfSegmentStart(index);
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = startGlobal;
      _isInAudioMode = false;
      _activeAudioSubTool = '';
      _isAudioPlaying = false;
    });
    await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final cutLocalMs = loc.localMs;

    if ((cutLocalMs - seg.startMs) < 120 || (seg.endMs - cutLocalMs) < 120) {
      return;
    }

    final firstPart = _ClipSegment(
      id: '${seg.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutLocalMs,
      isMuted: seg.isMuted,
      isReversed: seg.isReversed,
    );
    final secondPart = _ClipSegment(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutLocalMs,
      endMs: seg.endMs,
      isMuted: seg.isMuted,
      isReversed: seg.isReversed,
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
      } else {
        _selectedSegmentIndex = idx.clamp(0, _segments.length - 1);
        _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
      }
    });

    if (_segments.isNotEmpty) {
      final nextSeg = _segments[_selectedSegmentIndex];
      await _ensureControllerForSegment(_selectedSegmentIndex,
          seekLocalMs: nextSeg.startMs);
      if (wasPlaying && mounted) {
        await _controller?.play();
      }
    } else {
      await _controller?.pause();
      await _controller?.dispose();
      _controller = null;
      await _audioPlayer.stop();
    }
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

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

    if (_fitMode) {
      parts.add('scale=$w:$h:force_original_aspect_ratio=decrease');
      parts.add('pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black');
    } else {
      parts.add('scale=$w:$h:force_original_aspect_ratio=increase');
      parts.add('crop=$w:$h');
    }

    final filterName =
        _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)].name;
    if (filterName == 'Dramatic B&W') {
      parts.add('hue=s=0');
    }

    if ((_playbackSpeed - 1.0).abs() > 0.02) {
      final ptsFactor = (1.0 / _playbackSpeed).clamp(0.25, 4.0);
      parts.add('setpts=${ptsFactor.toStringAsFixed(4)}*PTS');
    }

    return parts.join(',');
  }

  Future<void> _exportVideo() async {
    if (_segments.isEmpty || _isSaving) return;
    await _controller?.pause();
    await _audioPlayer.pause();

    setState(() {
      _isSaving = true;
      _exportStatusText =
          'Exporting ${_selectedRatio.shortTag} ($_selectedExportRes)...';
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

        final cmd =
            '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(seg.file.path)} -vf ${_escapeFfArg(vf)} -r $_selectedExportFps$audioArg -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc) && File(partPath).existsSync()) {
          renderedParts.add(partPath);
        }
      }

      String? videoOnlyPath;
      if (renderedParts.length == 1) {
        videoOnlyPath = renderedParts.first;
      } else if (renderedParts.length > 1) {
        final listFile = File(
            '${tempDir.path}/ZapCut_concat_${DateTime.now().millisecondsSinceEpoch}.txt');
        final lines = renderedParts
            .map((p) => "file '${p.replaceAll("'", "'\\''")}'")
            .join('\n');
        await listFile.writeAsString(lines);
        final mergedPath =
            '${tempDir.path}/ZapCut_merged_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final mergeCmd =
            '-y -f concat -safe 0 -i ${_escapeFfArg(listFile.path)} -c copy ${_escapeFfArg(mergedPath)}';
        final mergeSession = await FFmpegKit.execute(mergeCmd);
        final mergeRc = await mergeSession.getReturnCode();
        if (ReturnCode.isSuccess(mergeRc) && File(mergedPath).existsSync()) {
          videoOnlyPath = mergedPath;
        } else {
          videoOnlyPath = renderedParts.first;
        }
      }

      String? finalOutput = videoOnlyPath;
      final activeAudio = _selectedAudioTrack;
      final audioPath = activeAudio != null
          ? await _ensurePlayableAudioFile(activeAudio)
          : null;

      if (videoOnlyPath != null &&
          audioPath != null &&
          audioPath.isNotEmpty &&
          File(audioPath).existsSync()) {
        final outWithAudio =
            '${tempDir.path}/ZapCut_Final_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final totalDurSec = (_totalTimelineMs / 1000.0).toStringAsFixed(2);
        final muxCmd =
            '-y -i ${_escapeFfArg(videoOnlyPath)} -i ${_escapeFfArg(audioPath)} -t $totalDurSec -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -shortest ${_escapeFfArg(outWithAudio)}';
        final muxSession = await FFmpegKit.execute(muxCmd);
        final muxRc = await muxSession.getReturnCode();
        if (ReturnCode.isSuccess(muxRc) && File(outWithAudio).existsSync()) {
          finalOutput = outWithAudio;
        }
      }

      if (finalOutput != null && File(finalOutput).existsSync()) {
        await Gal.putVideo(finalOutput);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video gallery mein save ho gayi!')),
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

  Future<void> _pickPhotoForEditor() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    setState(() {
      _mode = _StudioMode.photo;
      _photoFile = File(picked.path);
      _photoBrightness = 0.0;
      _photoQuarterTurns = 0;
      _photoFlipH = false;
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
        const SnackBar(content: Text('Photo gallery mein save ho gayi!')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  Future<void> _pickPhotosForCollage() async {
    final List<XFile> picked = await _picker.pickMultiImage();
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _mode = _StudioMode.collage;
      _collageFiles = picked.take(6).map((x) => File(x.path)).toList();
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
        const SnackBar(content: Text('Collage gallery mein save ho gayi!')),
      );
    } finally {
      if (mounted) setState(() => _isSavingCollage = false);
    }
  }

  @override
  void dispose() {
    _textOverlayController.dispose();
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Widget _buildPreviewCanvas() {
    final isPlaying = (_controller?.value.isPlaying ?? false) || _isAudioPlaying;
    final bg = _backgrounds[_selectedBgIndex.clamp(0, _backgrounds.length - 1)];
    final filter = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];

    Widget mediaWidget;
    if (_controller != null && _controller!.value.isInitialized) {
      final w = _controller!.value.size.width > 0
          ? _controller!.value.size.width
          : 1080.0;
      final h = _controller!.value.size.height > 0
          ? _controller!.value.size.height
          : 1920.0;
      Widget vp = SizedBox(width: w, height: h, child: VideoPlayer(_controller!));
      vp = _fitMode
          ? FittedBox(fit: BoxFit.contain, child: vp)
          : SizedBox.expand(child: FittedBox(fit: BoxFit.cover, child: vp));
      vp = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scaleByDouble(
            _flipHorizontal ? -1.0 : 1.0,
            _flipVertical ? -1.0 : 1.0,
            1.0,
            1.0,
          ),
        child: vp,
      );
      mediaWidget = RotatedBox(quarterTurns: _quarterTurns, child: vp);
    } else {
      final seg = _currentSegment;
      final firstFrame =
          seg != null ? _instantFirstFrameCache[seg.file.path] : null;
      mediaWidget = firstFrame != null && firstFrame.existsSync()
          ? Image.file(firstFrame, fit: BoxFit.contain, gaplessPlayback: true)
          : const SizedBox.shrink();
    }

    if (filter.matrix != null) {
      mediaWidget = ColorFiltered(
        colorFilter: ColorFilter.matrix(filter.matrix!),
        child: mediaWidget,
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: _selectedRatio.ratio,
        child: RepaintBoundary(
          key: _canvasBoundaryKey,
          child: LayoutBuilder(
            builder: (context, box) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    unawaited(_togglePlayPauseVideo(showIndicator: true)),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: bg.colors),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      mediaWidget,
                      ..._overlays.map((ov) {
                        final sel = ov.id == _selectedOverlayId;
                        return Positioned(
                          left: (ov.normalizedPos.dx * box.maxWidth - 36)
                              .clamp(0.0, math.max(0.0, box.maxWidth - 70)),
                          top: (ov.normalizedPos.dy * box.maxHeight - 16)
                              .clamp(0.0, math.max(0.0, box.maxHeight - 36)),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedOverlayId = ov.id),
                            onPanUpdate: (d) {
                              setState(() {
                                _selectedOverlayId = ov.id;
                                ov.normalizedPos = Offset(
                                  ((ov.normalizedPos.dx * box.maxWidth +
                                              d.delta.dx) /
                                          math.max(1.0, box.maxWidth))
                                      .clamp(0.05, 0.95),
                                  ((ov.normalizedPos.dy * box.maxHeight +
                                              d.delta.dy) /
                                          math.max(1.0, box.maxHeight))
                                      .clamp(0.05, 0.95),
                                );
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: sel
                                  ? BoxDecoration(
                                      border: Border.all(
                                          color: Colors.amber, width: 1.2),
                                      borderRadius: BorderRadius.circular(4),
                                    )
                                  : null,
                              child: Text(
                                ov.content,
                                style: TextStyle(
                                  color: ov.color,
                                  fontSize: ov.fontSize,
                                  fontWeight: FontWeight.w800,
                                  shadows: const [
                                    Shadow(blurRadius: 4, color: Colors.black)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_showCenterPlayIndicator)
                        Center(
                          child: IgnorePointer(
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 30,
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
      ),
    );
  }

  Widget _buildAudioSubToolPanel() {
    if (!_isInAudioMode || _activeAudioSubTool.isEmpty) {
      return const SizedBox.shrink();
    }
    final track = _selectedAudioTrack;

    Widget panelBody;
    if (_activeAudioSubTool == 'Volume') {
      final currentVol = track?.volumePercent ?? _bgMusicVolumePercent;
      panelBody = Row(
        children: [
          const Icon(Icons.volume_up, color: Colors.white70, size: 18),
          Expanded(
            child: Slider(
              value: currentVol.clamp(0.0, 200.0),
              min: 0.0,
              max: 200.0,
              activeColor: Colors.white,
              inactiveColor: Colors.white24,
              onChanged: (v) async {
                _bgMusicVolumePercent = v;
                if (track != null) {
                  _updateSelectedTrack((t) => t.copyWith(volumePercent: v));
                }
                await _audioPlayer.setVolume((v / 100.0).clamp(0.0, 1.0));
              },
            ),
          ),
          Text('${currentVol.round()}',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      );
    } else if (_activeAudioSubTool == 'Speed' && track != null) {
      panelBody = Row(
        children: [
          Text(
            'Speed ${track.speed.toStringAsFixed(1)}x',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          Expanded(
            child: Slider(
              value: track.speed.clamp(0.5, 2.0),
              min: 0.5,
              max: 2.0,
              activeColor: Colors.white,
              onChanged: (v) async {
                _updateSelectedTrack((t) => t.copyWith(speed: v));
                await _audioPlayer.setPlaybackRate(v);
              },
            ),
          ),
        ],
      );
    } else if (_activeAudioSubTool == 'EQ' && track != null) {
      panelBody = SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['Normal', 'Bass', 'Vocal', 'Pop', 'Cinema']
              .map((eq) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(eq, style: const TextStyle(fontSize: 11)),
                      selected: track.eqPreset == eq,
                      selectedColor: const Color(0xFFB57BFF),
                      onSelected: (_) =>
                          _updateSelectedTrack((t) => t.copyWith(eqPreset: eq)),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeAudioSubTool == 'Voice Effect' && track != null) {
      panelBody = SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['None', 'Deep', 'Chipmunk', 'Echo', 'Radio']
              .map((vx) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(vx, style: const TextStyle(fontSize: 11)),
                      selected: track.voiceEffect == vx,
                      selectedColor: Colors.pinkAccent,
                      onSelected: (_) => _updateSelectedTrack(
                          (t) => t.copyWith(voiceEffect: vx)),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeAudioSubTool == 'Denoise' && track != null) {
      panelBody = Row(
        children: [
          const Text('Denoise',
              style: TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(width: 10),
          Switch(
            value: track.denoise,
            activeTrackColor: const Color(0xFFB57BFF),
            onChanged: (v) =>
                _updateSelectedTrack((t) => t.copyWith(denoise: v)),
          ),
        ],
      );
    } else if (_activeAudioSubTool == 'Voice Enhance' && track != null) {
      panelBody = Row(
        children: [
          const Text('Voice Enhance',
              style: TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(width: 10),
          Switch(
            value: track.voiceEnhance,
            activeTrackColor: Colors.amber,
            onChanged: (v) =>
                _updateSelectedTrack((t) => t.copyWith(voiceEnhance: v)),
          ),
        ],
      );
    } else if (_activeAudioSubTool == 'Edit' && track != null) {
      panelBody = Row(
        children: [
          Expanded(
            child: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: () {
              _updateSelectedTrack((t) => t.copyWith(
                  startOffset: Duration(milliseconds: _cursorMs.round())));
              setState(() => _activeAudioSubTool = '');
            },
            child: const Text('Snap to Cursor',
                style: TextStyle(color: Colors.amber, fontSize: 11)),
          ),
        ],
      );
    } else {
      panelBody = Text(
        'Audio Tool: $_activeAudioSubTool',
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(child: panelBody),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _activeAudioSubTool = ''),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildMainToolDrawer() {
    if (_isInAudioMode || !_showToolDrawer) return const SizedBox.shrink();

    Widget content;
    if (_activeTool == 'Canvas') {
      content = SizedBox(
        height: 34,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _allRatios.length + 1,
          itemBuilder: (ctx, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: const Text('Fit', style: TextStyle(fontSize: 11)),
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
                label: Text(opt.shortTag, style: const TextStyle(fontSize: 11)),
                selected: sel,
                selectedColor: Colors.amber,
                onSelected: (_) => setState(() {
                  _fitMode = false;
                  _selectedRatio = opt;
                }),
              ),
            );
          },
        ),
      );
    } else if (_activeTool == 'Sticker') {
      content = Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _stickerPacks
                    .map((em) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => _addStickerOverlay(em),
                            child: Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E222D),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(em,
                                  style: const TextStyle(fontSize: 18)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),
          if (_selectedOverlayId != null)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _deleteSelectedOverlay,
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent, size: 18),
            ),
        ],
      );
    } else if (_activeTool == 'Text') {
      content = Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textOverlayController,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Text likhein...',
                hintStyle: TextStyle(color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            ),
            onPressed: _addTextOverlay,
            child: const Text('+ Add', style: TextStyle(fontSize: 11)),
          ),
          if (_selectedOverlayId != null)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _deleteSelectedOverlay,
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent, size: 18),
            ),
        ],
      );
    } else if (_activeTool == 'Filter' || _activeTool == 'Effect') {
      content = SizedBox(
        height: 34,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _filters.length,
          itemBuilder: (ctx, i) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label:
                  Text(_filters[i].name, style: const TextStyle(fontSize: 11)),
              selected: _selectedFilterIndex == i,
              selectedColor: Colors.pinkAccent,
              onSelected: (_) => setState(() => _selectedFilterIndex = i),
            ),
          ),
        ),
      );
    } else if (_activeTool == 'Volume' || _activeTool == 'Voice') {
      content = Row(
        children: [
          const Icon(Icons.volume_up, color: Colors.white70, size: 18),
          Expanded(
            child: Slider(
              value: _volumePercent.clamp(0.0, 200.0),
              min: 0.0,
              max: 200.0,
              activeColor: Colors.amber,
              onChanged: (v) async {
                setState(() => _volumePercent = v);
                await _controller?.setVolume(_effectivePlayerGain());
              },
            ),
          ),
          Text('${_volumePercent.round()}%',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => unawaited(_extractAudioFromCurrentVideoClip()),
            child: const Text('Extract',
                style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
          ),
        ],
      );
    } else if (_activeTool == 'Speed') {
      content = Row(
        children: [
          Text(
            '${_playbackSpeed.toStringAsFixed(1)}x',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          Expanded(
            child: Slider(
              value: _playbackSpeed.clamp(0.25, 4.0),
              min: 0.25,
              max: 4.0,
              activeColor: Colors.amber,
              onChanged: (v) async {
                setState(() => _playbackSpeed = v);
                await _controller?.setPlaybackSpeed(_effectiveSpeed());
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Background') {
      content = SizedBox(
        height: 34,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _backgrounds.length,
          itemBuilder: (ctx, i) => GestureDetector(
            onTap: () => setState(() => _selectedBgIndex = i),
            child: Container(
              width: 56,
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
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );
    } else if (_activeTool == 'Flip') {
      content = Row(
        children: [
          FilterChip(
            label: const Text('Horizontal', style: TextStyle(fontSize: 11)),
            selected: _flipHorizontal,
            onSelected: (v) => setState(() => _flipHorizontal = v),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Vertical', style: TextStyle(fontSize: 11)),
            selected: _flipVertical,
            onSelected: (v) => setState(() => _flipVertical = v),
          ),
        ],
      );
    } else if (_activeTool == 'Animation') {
      content = SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['None', 'Fade In', 'Zoom Pop', 'Slide Up']
              .map((a) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(a, style: const TextStyle(fontSize: 11)),
                      selected: _animationPreset == a,
                      selectedColor: Colors.amber,
                      onSelected: (_) => setState(() => _animationPreset = a),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeTool == 'Voice Effect') {
      content = SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['None', 'Deep', 'Bright', 'Echo']
              .map((vx) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(vx, style: const TextStyle(fontSize: 11)),
                      selected: _voiceEffectName == vx,
                      selectedColor: Colors.pinkAccent,
                      onSelected: (_) => setState(() => _voiceEffectName = vx),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeTool == 'Mask' || _activeTool == 'Cutout') {
      content = SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['None', 'Circle', 'Linear', 'Smart']
              .map((m) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(m, style: const TextStyle(fontSize: 11)),
                      selected:
                          (_activeTool == 'Mask' ? _maskMode : _cutoutMode) ==
                              m,
                      selectedColor: Colors.cyanAccent,
                      onSelected: (_) => setState(() {
                        if (_activeTool == 'Mask') {
                          _maskMode = m;
                        } else {
                          _cutoutMode = m;
                        }
                      }),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeTool == 'Crop' || _activeTool == 'Precut') {
      content = Row(
        children: [
          FilterChip(
            label: const Text('Fit', style: TextStyle(fontSize: 11)),
            selected: _fitMode,
            onSelected: (_) => setState(() => _fitMode = true),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Fill Crop', style: TextStyle(fontSize: 11)),
            selected: !_fitMode,
            onSelected: (_) => setState(() => _fitMode = false),
          ),
        ],
      );
    } else {
      content = Text(
        '$_activeTool ready',
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(child: content),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      ),
    );
  }

  void _handleAudioModeToolTap(String id) {
    switch (id) {
      case 'Music':
        setState(() {
          _audioTab = 'Featured';
          _activeAudioSubTool = '';
        });
        unawaited(_openAudioScreen(startTab: 'Featured'));
        return;
      case 'Effects':
        setState(() {
          _audioTab = 'Effects';
          _activeAudioSubTool = '';
        });
        unawaited(_openAudioScreen(startTab: 'Effects'));
        return;
      case 'Record':
      case 'Pick':
        setState(() => _activeAudioSubTool = '');
        unawaited(_pickPhoneAudioFileAndReturnTrack().then((t) {
          if (t != null) unawaited(_addTrackToTimeline(t));
        }));
        return;
      case 'AI Speech':
        setState(() => _activeAudioSubTool = '');
        unawaited(_openAudioScreen(startTab: 'My Music'));
        return;
      case 'Split':
        _splitSelectedAudioTrack();
        return;
      case 'Delete':
        _deleteSelectedAudioTrack();
        return;
      case 'Copy':
      case 'Duplicate':
        _duplicateSelectedAudioTrack();
        return;
      case 'Loop':
        _toggleLoopSelectedAudioTrack();
        return;
      case 'Move Here':
        _updateSelectedTrack((t) =>
            t.copyWith(startOffset: Duration(milliseconds: _cursorMs.round())));
        setState(() => _activeAudioSubTool = '');
        return;
      case 'Beat':
      case 'Edit Tracks':
        setState(() {
          _activeAudioSubTool = _activeAudioSubTool == id ? '' : id;
        });
        return;
      default:
        setState(() {
          _activeAudioSubTool = _activeAudioSubTool == id ? '' : id;
        });
    }
  }

  void _handleMainVideoToolTap(String id) {
    switch (id) {
      case 'Audio':
        _enterAudioSubMode(initialTab: 'Featured');
        return;
      case 'PIP':
        unawaited(_addVideoClip());
        return;
      case 'Split':
        setState(() => _showToolDrawer = false);
        unawaited(_splitAtCursor());
        return;
      case 'Delete':
        setState(() => _showToolDrawer = false);
        unawaited(_deleteSelectedSegment());
        return;
      case 'Rotate':
        _pushUndoSnapshot();
        setState(() {
          _showToolDrawer = false;
          _quarterTurns = (_quarterTurns + 1) % 4;
        });
        return;
      case 'Duplicate':
        _duplicateCurrentSegment();
        return;
      case 'Freeze':
        _freezeAtCursor();
        return;
      case 'Capture':
        unawaited(_captureCurrentFrame());
        return;
      case 'Reverse':
        _toggleReverseCurrentSegment();
        return;
      case 'Replace':
        unawaited(_replaceCurrentSegment());
        return;
      case 'Switch':
        _switchSegmentOrder();
        return;
      case 'AI Cut':
        setState(() {
          _aiCutActive = !_aiCutActive;
          _showToolDrawer = false;
        });
        return;
      case 'Enhance':
        setState(() {
          _enhanceActive = !_enhanceActive;
          _showToolDrawer = false;
        });
        return;
      case 'Stabilizer':
        setState(() {
          _stabilizerActive = !_stabilizerActive;
          _showToolDrawer = false;
        });
        return;
      default:
        setState(() {
          if (_activeTool == id && _showToolDrawer) {
            _showToolDrawer = false;
          } else {
            _activeTool = id;
            _showToolDrawer = true;
          }
        });
    }
  }

  Widget _buildAboveToolsActionRow() {
    final isPlaying = (_controller?.value.isPlaying ?? false) || _isAudioPlaying;

    if (_isInAudioMode) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _undoStack.isNotEmpty ? _undo : null,
              icon: Icon(
                Icons.undo,
                color: _undoStack.isNotEmpty ? Colors.white : Colors.white24,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _redoStack.isNotEmpty ? _redo : null,
              icon: Icon(
                Icons.redo,
                color: _redoStack.isNotEmpty ? Colors.white : Colors.white24,
                size: 20,
              ),
            ),
            Expanded(
              child: Center(
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _togglePlayPauseVideo,
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: _confirmAndExitAudioSubMode,
              icon: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _undoStack.isNotEmpty ? _undo : null,
            icon: Icon(
              Icons.undo,
              color: _undoStack.isNotEmpty ? Colors.white70 : Colors.white24,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _redoStack.isNotEmpty ? _redo : null,
            icon: Icon(
              Icons.redo,
              color: _redoStack.isNotEmpty ? Colors.white70 : Colors.white24,
              size: 19,
            ),
          ),
          Expanded(
            child: Center(
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: _togglePlayPauseVideo,
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _fitMode = !_fitMode),
            icon: Icon(
              _fitMode ? Icons.fullscreen_exit : Icons.fullscreen,
              color: Colors.white70,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsBar() {
    if (_isInAudioMode) {
      if (_addedAudioTracks.isEmpty) {
        return Container(
          height: 66,
          decoration: const BoxDecoration(
            color: Color(0xFF0E1015),
            border: Border(top: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _audioTopFourTools.map((tool) {
              final color = tool.accentColor ?? Colors.white;
              return GestureDetector(
                onTap: () => _handleAudioModeToolTap(tool.id),
                child: SizedBox(
                  width: 68,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(tool.icon, size: 22, color: color),
                      const SizedBox(height: 4),
                      Text(
                        tool.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }

      return Container(
        height: 54,
        decoration: const BoxDecoration(
          color: Color(0xFF0E1015),
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          itemCount: _audioModeTools.length,
          itemBuilder: (ctx, i) {
            final tool = _audioModeTools[i];
            final active = _activeAudioSubTool == tool.id ||
                (tool.id == 'Loop' && (_selectedAudioTrack?.loop ?? false));
            final color = tool.accentColor ?? Colors.white;
            return GestureDetector(
              onTap: () => _handleAudioModeToolTap(tool.id),
              child: Container(
                width: 60,
                margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                decoration: BoxDecoration(
                  color: active
                      ? color.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tool.icon, size: 19, color: color),
                    const SizedBox(height: 2),
                    Text(
                      tool.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        color: active ? Colors.amber : Colors.white70,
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

    return Container(
      height: 54,
      decoration: const BoxDecoration(
        color: Color(0xFF0E1015),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        itemCount: _mainVideoTools.length,
        itemBuilder: (ctx, i) {
          final tool = _mainVideoTools[i];
          final active = (_showToolDrawer && _activeTool == tool.id) ||
              (tool.id == 'AI Cut' && _aiCutActive) ||
              (tool.id == 'Enhance' && _enhanceActive) ||
              (tool.id == 'Stabilizer' && _stabilizerActive);
          return GestureDetector(
            onTap: () => _handleMainVideoToolTap(tool.id),
            child: Container(
              width: 58,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              decoration: BoxDecoration(
                color: active
                    ? Colors.amber.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(tool.icon,
                      size: 19, color: active ? Colors.amber : Colors.white),
                  const SizedBox(height: 2),
                  Text(
                    tool.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: active ? Colors.amber : Colors.white70,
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

  Widget _buildSegmentFrameStrip(_ClipSegment seg, double width,
      {bool blurred = false}) {
    final rawThumbs = _clipThumbnailsCache[seg.file.path];
    final List<File>? thumbs =
        rawThumbs is List ? rawThumbs.whereType<File>().toList() : null;
    final firstFrame = _instantFirstFrameCache[seg.file.path];
    if ((thumbs == null || thumbs.isEmpty) && firstFrame == null) {
      unawaited(_extractFirstFrameInstant(seg.file));
      unawaited(_extractClipThumbnailsIfNeeded(seg.file));
    }

    final int tileCount = math.max(1, math.min(20, (width / 54.0).ceil()));
    final strip = Row(
      children: List.generate(tileCount, (tIdx) {
        final hasFullThumbs = thumbs != null && thumbs.isNotEmpty;
        final File? tileFile = hasFullThumbs
            ? thumbs[tIdx % thumbs.length]
            : (firstFrame != null && firstFrame.existsSync()
                ? firstFrame
                : null);
        return Expanded(
          child: tileFile != null && tileFile.existsSync()
              ? Image.file(tileFile, fit: BoxFit.cover, gaplessPlayback: true)
              : Container(color: const Color(0xFF232836)),
        );
      }),
    );

    if (!blurred) return strip;
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
      child: Opacity(opacity: 0.78, child: strip),
    );
  }

  Widget _buildRulerScrubBarAndTicks(double trackWidth, double pxPerSec) {
    final totalSec = (trackWidth / pxPerSec).ceil();
    final tickCount = math.max(1, (totalSec ~/ 2) + 1);

    return SizedBox(
      width: trackWidth,
      height: 19,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: trackWidth,
            height: 4.5,
            decoration: BoxDecoration(
              color: const Color(0xFF2B2E36),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.75),
                width: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 1.5),
          SizedBox(
            width: trackWidth,
            height: 13,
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
                        style:
                            const TextStyle(color: Colors.white54, fontSize: 9),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovingMuteClipBadge() {
    return GestureDetector(
      onTap: _toggleMuteCurrentClip,
      child: Container(
        width: 46,
        height: 38,
        margin: const EdgeInsets.only(left: 10, right: 6),
        decoration: BoxDecoration(
          color: _isCurrentClipMuted
              ? Colors.amber.withValues(alpha: 0.14)
              : const Color(0xFF1A1E29),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: _isCurrentClipMuted ? Colors.amber : Colors.white24,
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
            Text(
              'Mute Clip',
              maxLines: 1,
              style: TextStyle(
                color: _isCurrentClipMuted ? Colors.amber : Colors.white70,
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineAudioStrip(double pxPerSec) {
    if (!_isInAudioMode || _addedAudioTracks.isEmpty) {
      return const SizedBox.shrink();
    }
    final cursorSec = _cursorMs / 1000.0;

    return Container(
      height: 22,
      margin: const EdgeInsets.only(bottom: 1),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: const Color(0xFF131620),
        borderRadius: BorderRadius.circular(5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final halfWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              ..._addedAudioTracks.map((tr) {
                final startSec = tr.startOffset.inMilliseconds / 1000.0;
                final durSec = tr.duration.inMilliseconds / 1000.0;
                final leftPx = halfWidth + ((startSec - cursorSec) * pxPerSec);
                final w = math.max(88.0, durSec * pxPerSec);
                final sel = tr.id == _selectedAudioTrackId;

                return Positioned(
                  left: leftPx,
                  top: 1,
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedAudioTrackId = tr.id;
                      _isInAudioMode = true;
                      _showToolDrawer = false;
                    }),
                    onHorizontalDragUpdate: (details) {
                      final idx = _addedAudioTracks
                          .indexWhere((item) => item.id == tr.id);
                      if (idx == -1) return;
                      final deltaMs =
                          ((details.delta.dx / pxPerSec) * 1000.0).round();
                      final nextOffsetMs =
                          (tr.startOffset.inMilliseconds + deltaMs)
                              .clamp(0, math.max(0, _totalTimelineMs.round()))
                              .round();
                      setState(() {
                        _selectedAudioTrackId = tr.id;
                        _addedAudioTracks[idx] = tr.copyWith(
                          startOffset: Duration(milliseconds: nextOffsetMs),
                        );
                      });
                    },
                    child: Container(
                      width: w,
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF8C52FF)
                            : const Color(0xFF6B3FD9),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: sel ? Colors.white : Colors.white24,
                          width: sel ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.music_note,
                              color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              tr.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomTimelineRow() {
    final totalMs = _totalTimelineMs;
    final clampedCursor =
        _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();
    const double pxPerSec = 48.0;
    final double clipsWidth = math.max(40.0, (totalMs / 1000.0) * pxPerSec);
    final bool showMuteAndPlus = !_isInAudioMode;
    final bool blurClipInAudioPickerState =
        _isInAudioMode && _addedAudioTracks.isEmpty;
    const double muteBadgeWidth = 62.0;
    final double leftOffsetBeforeClips = showMuteAndPlus ? muteBadgeWidth : 0.0;
    final bool showAudioStripRow = _isInAudioMode && _addedAudioTracks.isNotEmpty;

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (blurClipInAudioPickerState) const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showMuteAndPlus) ...[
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
              ],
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
                          final trackLeft = (halfWidth -
                                  (leftOffsetBeforeClips + cursorInClipsPx))
                              .toDouble();

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onHorizontalDragStart: (_) {
                              _isDraggingTimeline = true;
                              if ((_controller?.value.isPlaying ?? false) ||
                                  _isAudioPlaying) {
                                unawaited(_controller?.pause());
                                unawaited(_audioPlayer.pause());
                              }
                            },
                            onHorizontalDragUpdate: (details) {
                              if (totalMs <= 0) return;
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
                            child: SizedBox(
                              height: showAudioStripRow ? 84 : 62,
                              child: Stack(
                                children: [
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildTimelineAudioStrip(pxPerSec),
                                      Container(
                                        height: 62,
                                        clipBehavior: Clip.hardEdge,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF141720),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              left: trackLeft,
                                              top: 2,
                                              bottom: 2,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                    height: 38,
                                                    child: Row(
                                                      children: [
                                                        if (showMuteAndPlus)
                                                          _buildMovingMuteClipBadge(),
                                                        ...List.generate(
                                                            _segments.length,
                                                            (i) {
                                                          final seg =
                                                              _segments[i];
                                                          final w = math.max(
                                                            12.0,
                                                            (seg.durationMs /
                                                                    1000.0) *
                                                                pxPerSec,
                                                          );
                                                          final isSelected =
                                                              i ==
                                                                  _selectedSegmentIndex;
                                                          return GestureDetector(
                                                            onTap: () =>
                                                                _selectSegmentAtIndex(
                                                                    i),
                                                            child: Container(
                                                              width: w,
                                                              margin:
                                                                  EdgeInsets
                                                                      .only(
                                                                right: i <
                                                                        _segments
                                                                                .length -
                                                                            1
                                                                    ? 4.0
                                                                    : 0.0,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: const Color(
                                                                    0xFF1E222D),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            4),
                                                                border: Border
                                                                    .all(
                                                                  color: isSelected &&
                                                                          !blurClipInAudioPickerState
                                                                      ? Colors
                                                                          .amber
                                                                      : Colors
                                                                          .white24,
                                                                  width: isSelected &&
                                                                          !blurClipInAudioPickerState
                                                                      ? 1.6
                                                                      : 1.0,
                                                                ),
                                                              ),
                                                              child:
                                                                  _buildSegmentFrameStrip(
                                                                seg,
                                                                w,
                                                                blurred:
                                                                    blurClipInAudioPickerState,
                                                              ),
                                                            ),
                                                          );
                                                        }),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        left:
                                                            leftOffsetBeforeClips),
                                                    child:
                                                        _buildRulerScrubBarAndTicks(
                                                            clipsWidth,
                                                            pxPerSec),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Positioned(
                                    left: (halfWidth - 1.25).toDouble(),
                                    top: blurClipInAudioPickerState ? -8 : 0,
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
            const SizedBox(height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatClock(clampedCursor),
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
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
      body: SafeArea(
        child: Column(
          children: [
            if (_isSaving && _exportStatusText.isNotEmpty)
              Container(
                width: double.infinity,
                color: Colors.amber.withValues(alpha: 0.16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  _exportStatusText,
                  style: const TextStyle(color: Colors.amber, fontSize: 11),
                ),
              ),
            Expanded(
              flex: _isInAudioMode ? 4 : 5,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: _isInAudioMode ? 4 : 6,
                ),
                child: _buildPreviewCanvas(),
              ),
            ),
            _buildAboveToolsActionRow(),
            _buildAudioSubToolPanel(),
            _buildMainToolDrawer(),
            _buildToolsBar(),
            _buildBottomTimelineRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoEditorView() {
    Widget img = _photoFile != null && _photoFile!.existsSync()
        ? Image.file(_photoFile!, fit: BoxFit.contain)
        : const Center(
            child: Text('No photo', style: TextStyle(color: Colors.white54)));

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
                style:
                    TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: RepaintBoundary(key: _photoBoundaryKey, child: img),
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
                style:
                    TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: RepaintBoundary(
                key: _collageBoundaryKey,
                child: Container(
                  padding: EdgeInsets.all(_collageGap),
                  color: const Color(0xFF14161D),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _collageFiles.length <= 1 ? 1 : 2,
                      crossAxisSpacing: _collageGap,
                      mainAxisSpacing: _collageGap,
                    ),
                    itemCount: _collageFiles.length,
                    itemBuilder: (ctx, i) => GestureDetector(
                      onTap: () => setState(() => _selectedCollageSlot = i),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: i == _selectedCollageSlot
                                ? Colors.amber
                                : Colors.white24,
                          ),
                        ),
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
              subtitle: 'Simple Timeline, Audio Track & Export',
              icon: Icons.video_call,
              color: Colors.amber,
              onTap: _addVideoClip,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Photo Edit',
              subtitle: 'Brightness, Rotate & Flip',
              icon: Icons.photo_library,
              color: Colors.cyanAccent,
              onTap: _pickPhotoForEditor,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Collage',
              subtitle: 'Multi-photo Grid & Spacing',
              icon: Icons.grid_view,
              color: Colors.pinkAccent,
              onTap: _pickPhotosForCollage,
            ),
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

class _ZapCutAudioPickerSheet extends StatefulWidget {
  final String initialTab;
  final List<_ZapCutAudioTrack> featuredSongs;
  final List<_ZapCutAudioTrack> hindiSongs;
  final List<_ZapCutAudioTrack> effectsSongs;
  final Future<void> Function(_ZapCutAudioTrack track) onPreviewTrack;
  final Future<_ZapCutAudioTrack?> Function() onPickFromFiles;
  final Future<_ZapCutAudioTrack?> Function() onExtractFromVideo;

  const _ZapCutAudioPickerSheet({
    required this.initialTab,
    required this.featuredSongs,
    required this.hindiSongs,
    required this.effectsSongs,
    required this.onPreviewTrack,
    required this.onPickFromFiles,
    required this.onExtractFromVideo,
  });

  @override
  State<_ZapCutAudioPickerSheet> createState() => _ZapCutAudioPickerSheetState();
}

class _ZapCutAudioPickerSheetState extends State<_ZapCutAudioPickerSheet> {
  late String _activeTab;
  String _moodFilter = 'Hot';
  String _myMusicSubFilter = 'All';
  List<_ZapCutAudioTrack> _myMusicSongs = [];
  bool _loadingLocal = true;
  bool _showSearch = false;
  String _query = '';
  String? _previewingId;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _loadMyMusic();
  }

  Future<void> _loadMyMusic() async {
    final songs = await _ZapCutLocalAudioScanner.scanAllLocalAudio();
    if (!mounted) return;
    setState(() {
      _myMusicSongs = songs;
      _loadingLocal = false;
    });
  }

  String _formatDur(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    List<_ZapCutAudioTrack> sourceList;
    if (_activeTab == 'My Music') {
      if (_myMusicSubFilter == 'Recording') {
        sourceList = _myMusicSongs
            .where((t) => t.artist.toLowerCase().contains('recording'))
            .toList();
      } else if (_myMusicSubFilter == 'Ringtone') {
        sourceList = _myMusicSongs
            .where((t) => t.artist.toLowerCase().contains('ringtone'))
            .toList();
      } else {
        sourceList = _myMusicSongs;
      }
    } else if (_activeTab == 'Hindi Song') {
      sourceList = widget.hindiSongs;
    } else if (_activeTab == 'Effects') {
      sourceList = widget.effectsSongs;
    } else {
      sourceList = widget.featuredSongs;
    }

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? sourceList
        : sourceList
            .where((t) =>
                t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q))
            .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      color: const Color(0xFF141519),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(4)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                _TabHeaderItem(
                  label: 'Featured',
                  selected: _activeTab == 'Featured',
                  onTap: () => setState(() => _activeTab = 'Featured'),
                ),
                const SizedBox(width: 14),
                _TabHeaderItem(
                  label: 'My Music',
                  selected: _activeTab == 'My Music',
                  onTap: () => setState(() => _activeTab = 'My Music'),
                ),
                const SizedBox(width: 14),
                _TabHeaderItem(
                  label: 'Hindi Song',
                  selected: _activeTab == 'Hindi Song',
                  onTap: () => setState(() => _activeTab = 'Hindi Song'),
                ),
                const SizedBox(width: 14),
                _TabHeaderItem(
                  label: 'Effects',
                  selected: _activeTab == 'Effects',
                  onTap: () => setState(() => _activeTab = 'Effects'),
                ),
                const SizedBox(width: 12),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) _query = '';
                  }),
                  icon: const Icon(Icons.search, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white, size: 22),
                ),
              ],
            ),
          ),
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search song or audio...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF22252F),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: InkWell(
              onTap: () async {
                final extracted = await widget.onExtractFromVideo();
                if (extracted != null && context.mounted) {
                  Navigator.pop(context, extracted);
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF22252F),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Extract audio from video',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.play_arrow_outlined,
                        color: Colors.white70, size: 20),
                    SizedBox(width: 14),
                    Icon(Icons.folder_open_outlined,
                        color: Colors.white70, size: 20),
                  ],
                ),
              ),
            ),
          ),
          if (_activeTab == 'Featured' || _activeTab == 'Hindi Song')
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: ['Hot', 'Chill', 'Happy', 'Romantic', 'Dreamy']
                    .map((m) {
                  final sel = _moodFilter == m;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(m, style: const TextStyle(fontSize: 12)),
                      selected: sel,
                      selectedColor: Colors.white,
                      backgroundColor: const Color(0xFF22252F),
                      labelStyle: TextStyle(
                        color: sel ? Colors.black : Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _moodFilter = m),
                    ),
                  );
                }).toList(),
              ),
            )
          else if (_activeTab == 'My Music')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  ...['All', 'Recording', 'Ringtone'].map((sub) {
                    final sel = _myMusicSubFilter == sub;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(sub, style: const TextStyle(fontSize: 11.5)),
                        selected: sel,
                        selectedColor: Colors.white,
                        backgroundColor: const Color(0xFF22252F),
                        labelStyle: TextStyle(
                          color: sel ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _myMusicSubFilter = sub),
                      ),
                    );
                  }),
                  const Spacer(),
                  InkWell(
                    onTap: () async {
                      final picked = await widget.onPickFromFiles();
                      if (picked != null && context.mounted) {
                        Navigator.pop(context, picked);
                      }
                    },
                    child: const Text(
                      'OPEN FROM',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _activeTab == 'My Music' && _loadingLocal
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.amber))
                : filtered.isEmpty
                    ? Center(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF2E7E),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final picked = await widget.onPickFromFiles();
                            if (picked != null && context.mounted) {
                              Navigator.pop(context, picked);
                            }
                          },
                          icon: const Icon(Icons.library_music, size: 18),
                          label: const Text('Select Audio File'),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) {
                          final song = filtered[i];
                          final isPlaying = _previewingId == song.id;
                          return ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFF22252F),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                onPressed: () async {
                                  setState(() {
                                    _previewingId = isPlaying ? null : song.id;
                                  });
                                  await widget.onPreviewTrack(song);
                                },
                              ),
                            ),
                            title: Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            subtitle: Text(
                              song.artist.contains('•')
                                  ? song.artist
                                  : '${_formatDur(song.duration)} • ${song.artist}',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 11.5),
                            ),
                            trailing: InkWell(
                              onTap: () => Navigator.pop(context, song),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF2E7E),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.add,
                                    color: Colors.white, size: 20),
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
}

class _TabHeaderItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabHeaderItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white54,
              fontSize: 14.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2.5,
            width: 36,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFF2E7E) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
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
