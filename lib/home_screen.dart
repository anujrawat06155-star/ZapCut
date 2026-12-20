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
  final String? streamUrl;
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
    this.streamUrl,
    this.duration = const Duration(minutes: 3, seconds: 20),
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
    String? streamUrl,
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
      streamUrl: streamUrl ?? this.streamUrl,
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
  static const List<String> _sampleUrls = [
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
  ];

  static List<_ZapCutAudioTrack> buildEnglishSongs() {
    return List.generate(
      8,
      (i) => _ZapCutAudioTrack(
        id: 'eng_$i',
        title: 'Track ${i + 1}',
        artist: '03:00 • English Pop',
        category: 'Featured',
        streamUrl: _sampleUrls[i % _sampleUrls.length],
        duration: const Duration(minutes: 3),
      ),
    );
  }

  static List<_ZapCutAudioTrack> buildHindiSongs() {
    return List.generate(
      8,
      (i) => _ZapCutAudioTrack(
        id: 'hin_$i',
        title: 'Hindi Beat ${i + 1}',
        artist: '03:10 • Hindi Song',
        category: 'Hindi Song',
        streamUrl: _sampleUrls[i % _sampleUrls.length],
        duration: const Duration(minutes: 3, seconds: 10),
      ),
    );
  }

  static List<_ZapCutAudioTrack> buildEffectsList() {
    return List.generate(
      6,
      (i) => _ZapCutAudioTrack(
        id: 'sfx_$i',
        title: 'Effect ${i + 1}',
        artist: '00:02 • Effect',
        category: 'Effects',
        streamUrl: _sampleUrls[i % _sampleUrls.length],
        duration: const Duration(seconds: 2),
      ),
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
  ];

  static Future<List<_ZapCutAudioTrack>> scanAllLocalAudio() async {
    final List<_ZapCutAudioTrack> found = [];
    final List<String> folders = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Music',
    ];
    for (final folderPath in folders) {
      final dir = Directory(folderPath);
      if (!await dir.exists()) continue;
      try {
        int count = 0;
        await for (final entity in dir.list(followLinks: false)) {
          if (count > 50) break;
          if (entity is! File) continue;
          final lower = entity.path.toLowerCase();
          if (!_extensions.any(lower.endsWith)) continue;
          count++;
          final name = entity.path.split(Platform.pathSeparator).last;
          found.add(
            _ZapCutAudioTrack(
              id: 'local_${count}_${entity.path.hashCode.abs()}',
              title: name.replaceAll(RegExp(r'\.[^.]+$'), ''),
              artist: 'Device Audio',
              category: 'My Music',
              filePath: entity.path,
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
  final File? file;
  final bool isBlank;
  double sourceDurationMs;
  double startMs;
  double endMs;
  bool isMuted;
  bool isReversed;
  bool isFrozen;

  _ClipSegment({
    required this.id,
    this.file,
    this.isBlank = false,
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
    bool? isBlank,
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
      isBlank: isBlank ?? this.isBlank,
      sourceDurationMs: sourceDurationMs ?? this.sourceDurationMs,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      isMuted: isMuted ?? this.isMuted,
      isReversed: isReversed ?? this.isReversed,
      isFrozen: isFrozen ?? this.isFrozen,
    );
  }
}

class _EditorSnapshot {
  final List<_ClipSegment> segments;
  final int selectedSegmentIndex;
  final double cursorMs;
  final List<_ZapCutAudioTrack> audioTracks;
  final String? selectedAudioTrackId;
  final int quarterTurns;
  final bool flipHorizontal;
  final bool flipVertical;
  final double playbackSpeed;
  final double volumePercent;
  final int selectedFilterIndex;
  final int selectedBgIndex;
  final bool fitMode;

  const _EditorSnapshot({
    required this.segments,
    required this.selectedSegmentIndex,
    required this.cursorMs,
    required this.audioTracks,
    required this.selectedAudioTrackId,
    required this.quarterTurns,
    required this.flipHorizontal,
    required this.flipVertical,
    required this.playbackSpeed,
    required this.volumePercent,
    required this.selectedFilterIndex,
    required this.selectedBgIndex,
    required this.fitMode,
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

  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final GlobalKey _photoBoundaryKey = GlobalKey();
  final GlobalKey _collageBoundaryKey = GlobalKey();

  _StudioMode _mode = _StudioMode.hub;

  VideoPlayerController? _controller;
  String? _loadedFilePath;
  bool _isAdvancingSegment = false;
  bool _isDraggingTimeline = false;
  bool _isPlayingUi = false;
  bool _hideMuteAfterNaturalEnd = false;
  bool _isSeekingNow = false;
  double? _pendingSeekMs;
  bool _isPickingVideo = false;
  bool _showCenterPlayIndicator = false;
  String _lastActionBanner = '';

  final Map<String, File> _instantFirstFrameCache = {};
  final Set<String> _extractingFirstFramePaths = {};
  final Map<String, List<File>> _clipThumbnailsCache = {};
  final Set<String> _extractingThumbPaths = {};

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;

  final List<_EditorSnapshot> _undoStack = [];
  final List<_EditorSnapshot> _redoStack = [];

  String _selectedExportRes = '1080p';
  final int _selectedExportFps = 30;
  bool _isSaving = false;
  String _exportStatusText = '';

  bool _isInAudioMode = false;
  String _activeAudioSubTool = '';
  final String _audioTab = 'Featured';
  String? _playingTrackId;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 100.0;
  int _extractCounter = 0;

  final List<_ZapCutAudioTrack> _addedAudioTracks = [];
  String? _selectedAudioTrackId;

  late final List<_ZapCutAudioTrack> _featuredSongs =
      _ZapCutCatalogGenerator.buildEnglishSongs();
  late final List<_ZapCutAudioTrack> _hindiSongs =
      _ZapCutCatalogGenerator.buildHindiSongs();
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
      exportHeight: 1280,
    ),
    _RatioOption(
      label: '16:9',
      shortTag: '16:9',
      ratio: 16 / 9,
      exportWidth: 1280,
      exportHeight: 720,
    ),
    _RatioOption(
      label: '1:1',
      shortTag: '1:1',
      ratio: 1 / 1,
      exportWidth: 1080,
      exportHeight: 1080,
    ),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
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
      name: 'Crisp Pop',
      matrix: [
        1.22, 0, 0, 0, 8,
        0, 1.18, 0, 0, 8,
        0, 0, 1.22, 0, 8,
        0, 0, 0, 1, 0,
      ],
    ),
  ];

  static const List<_BackgroundPreset> _backgrounds = [
    _BackgroundPreset(
      name: 'Dark',
      colors: [Color(0xFF0A0B0E), Color(0xFF141720)],
    ),
    _BackgroundPreset(
      name: 'Sunset',
      colors: [Color(0xFFFF512F), Color(0xFFDD2476)],
    ),
  ];

  static const List<_ToolButtonSpec> _mainVideoTools = [
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note),
    _ToolButtonSpec(
      id: 'Sticker',
      label: 'Sticker',
      icon: Icons.emoji_emotions_outlined,
    ),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.title),
    _ToolButtonSpec(id: 'Filter', label: 'Filter', icon: Icons.filter_vintage),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(
      id: 'Rotate',
      label: 'Rotate',
      icon: Icons.rotate_90_degrees_cw,
    ),
    _ToolButtonSpec(id: 'Flip', label: 'Flip', icon: Icons.flip),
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

  void _showStatusBanner(String msg) {
    setState(() => _lastActionBanner = msg);
    Timer(const Duration(seconds: 2), () {
      if (mounted && _lastActionBanner == msg) {
        setState(() => _lastActionBanner = '');
      }
    });
  }

  _EditorSnapshot _captureSnapshot() {
    return _EditorSnapshot(
      segments: _segments.map((s) => s.copyWith()).toList(),
      selectedSegmentIndex: _selectedSegmentIndex,
      cursorMs: _cursorMs,
      audioTracks: List<_ZapCutAudioTrack>.from(_addedAudioTracks),
      selectedAudioTrackId: _selectedAudioTrackId,
      quarterTurns: _quarterTurns,
      flipHorizontal: _flipHorizontal,
      flipVertical: _flipVertical,
      playbackSpeed: _playbackSpeed,
      volumePercent: _volumePercent,
      selectedFilterIndex: _selectedFilterIndex,
      selectedBgIndex: _selectedBgIndex,
      fitMode: _fitMode,
    );
  }

  void _pushUndoSnapshot() {
    _undoStack.add(_captureSnapshot());
    if (_undoStack.length > 30) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _applySnapshot(_EditorSnapshot snap) {
    setState(() {
      _segments
        ..clear()
        ..addAll(snap.segments);
      _selectedSegmentIndex = snap.selectedSegmentIndex;
      _cursorMs = snap.cursorMs;
      _addedAudioTracks
        ..clear()
        ..addAll(snap.audioTracks);
      _selectedAudioTrackId = snap.selectedAudioTrackId;
      _quarterTurns = snap.quarterTurns;
      _flipHorizontal = snap.flipHorizontal;
      _flipVertical = snap.flipVertical;
      _playbackSpeed = snap.playbackSpeed;
      _volumePercent = snap.volumePercent;
      _selectedFilterIndex = snap.selectedFilterIndex;
      _selectedBgIndex = snap.selectedBgIndex;
      _fitMode = snap.fitMode;
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_captureSnapshot());
    _applySnapshot(_undoStack.removeLast());
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_captureSnapshot());
    _applySnapshot(_redoStack.removeLast());
  }

  _ClipSegment? get _currentSegment {
    if (_segments.isEmpty) return null;
    return _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
  }

  bool get _isCurrentClipMuted => _currentSegment?.isMuted ?? false;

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

  String _formatClock(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999);
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$mins:$secs';
  }

  // Fixed ruler formatting: always MM:SS (never 1:00:00)
  String _formatRulerSec(double ms) {
    final sec = (ms / 1000).clamp(0, 359999).floor();
    final mins = (sec ~/ 60).toString().padLeft(2, '0');
    final secs = (sec % 60).toString().padLeft(2, '0');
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
    return (index: _segments.length - 1, localMs: _segments.last.endMs);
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
    if (seg.isBlank || seg.file == null) return;

    final segGain = (seg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);

    if (_loadedFilePath == seg.file!.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      await _controller!.setVolume(segGain);
      await _controller!.setPlaybackSpeed(_effectiveSpeed());
      if (shouldSeek && seekLocalMs != null) {
        final targetMs = seekLocalMs.clamp(seg.startMs, seg.endMs).round();
        final currentPosMs = _controller!.value.position.inMilliseconds;
        if ((currentPosMs - targetMs).abs() > 45) {
          await _controller!.seekTo(Duration(milliseconds: targetMs));
        }
      }
      return;
    }

    final oldCtrl = _controller;
    _controller = null;
    _loadedFilePath = null;
    oldCtrl?.removeListener(_onPlayerTick);
    unawaited(oldCtrl?.dispose());

    final ctrl = VideoPlayerController.file(seg.file!);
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
    _loadedFilePath = seg.file!.path;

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
        _isSeekingNow ||
        _pendingSeekMs != null ||
        _isAdvancingSegment ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }
    if (!_controller!.value.isPlaying) {
      if (_isPlayingUi) setState(() => _isPlayingUi = false);
      return;
    }
    if (_segments.isEmpty) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (posMs >= seg.endMs - 25.0) {
      _advanceToNextSegmentOrStop(idx);
      return;
    }

    final currentGlobal =
        (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
            .clamp(0.0, _totalTimelineMs)
            .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 8.0) {
      setState(() => _cursorMs = currentGlobal);
    }
  }

  void _advanceToNextSegmentOrStop(int currentIdx) {
    if (_isAdvancingSegment) return;
    _isAdvancingSegment = true;

    if (currentIdx + 1 < _segments.length) {
      final nextIdx = currentIdx + 1;
      final nextSeg = _segments[nextIdx];
      setState(() {
        _selectedSegmentIndex = nextIdx;
        _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
      });
      _ensureControllerForSegment(nextIdx, seekLocalMs: nextSeg.startMs).then((_) {
        if (mounted) unawaited(_controller?.play());
        _isAdvancingSegment = false;
      });
    } else {
      unawaited(_controller?.pause());
      unawaited(_audioPlayer.pause());
      setState(() {
        _cursorMs = _totalTimelineMs;
        _isDraggingTimeline = false;
        _isPlayingUi = false;
        _hideMuteAfterNaturalEnd = true;
      });
      _isAdvancingSegment = false;
    }
  }

  Future<void> _startPlaybackFromCurrentState() async {
    if (_segments.isEmpty) return;
    _hideMuteAfterNaturalEnd = false;
    final loc = _locateAtTimeline(_cursorMs);
    final seg = _segments[loc.index];

    if (seg.isBlank || seg.file == null) {
      if (mounted) setState(() => _isPlayingUi = true);
      return;
    }

    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    await ctrl.setVolume(_effectivePlayerGain());
    await ctrl.setPlaybackSpeed(_effectiveSpeed());
    await ctrl.play();
    if (mounted) setState(() => _isPlayingUi = true);
  }

  Future<void> _togglePlayPauseVideo({bool showIndicator = false}) async {
    if (_segments.isEmpty) {
      await _addVideoClip();
      return;
    }
    if (showIndicator) {
      setState(() => _showCenterPlayIndicator = true);
      Timer(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _showCenterPlayIndicator = false);
      });
    }
    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying) {
      await ctrl.pause();
      await _audioPlayer.pause();
      if (mounted) setState(() => _isPlayingUi = false);
      return;
    }
    if (_totalTimelineMs > 0 && _cursorMs >= _totalTimelineMs - 40.0) {
      _cursorMs = 0.0;
      _selectedSegmentIndex = 0;
    }
    await _startPlaybackFromCurrentState();
  }

  Future<void> _toggleMuteCurrentClip() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final seg = _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
    setState(() => seg.isMuted = !seg.isMuted);
    await _controller?.setVolume(_effectivePlayerGain());
    _showStatusBanner(seg.isMuted ? 'Clip Muted' : 'Clip Unmuted');
  }

  void _pumpSeekQueue(double localMs) {
    _pendingSeekMs = localMs;
    if (_isSeekingNow) return;
    _isSeekingNow = true;
    Future<void>(() async {
      while (_pendingSeekMs != null && mounted) {
        final target = _pendingSeekMs!;
        _pendingSeekMs = null;
        final ctrl = _controller;
        if (ctrl != null && ctrl.value.isInitialized) {
          try {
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
    final seg = _segments[loc.index];

    setState(() {
      _isDraggingTimeline = true;
      _isPlayingUi = false;
      _hideMuteAfterNaturalEnd = false;
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
    });

    if (!seg.isBlank && seg.file != null) {
      if (_loadedFilePath == seg.file!.path &&
          _controller != null &&
          _controller!.value.isInitialized) {
        _pumpSeekQueue(loc.localMs);
      } else {
        unawaited(_ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs));
      }
    }
  }

  Future<void> _commitSeekToCursor(double globalMs,
      {bool selectSegment = false}) async {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);
    _isDraggingTimeline = false;
    _isPlayingUi = false;
    setState(() {
      _cursorMs = clamped;
      if (selectSegment) _selectedSegmentIndex = loc.index;
    });
    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
    await _controller?.pause();
  }

  Future<void> _selectSegmentAtIndex(int index) async {
    if (index < 0 || index >= _segments.length) return;
    await _controller?.pause();
    final seg = _segments[index];
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = _timelineOffsetOfSegmentStart(index);
      _hideMuteAfterNaturalEnd = false;
      _isPlayingUi = false;
    });
    await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
    await _controller?.pause();
    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    double cutLocalMs = loc.localMs;
    if ((cutLocalMs - seg.startMs) < 120 || (seg.endMs - cutLocalMs) < 120) {
      cutLocalMs = (seg.startMs + (seg.durationMs * 0.5))
          .clamp(seg.startMs + 150.0, seg.endMs - 150.0);
    }
    final firstPart = seg.copyWith(
      id: '${seg.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      endMs: cutLocalMs,
    );
    final secondPart = seg.copyWith(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      startMs: cutLocalMs,
    );
    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx) + firstPart.durationMs;
      _isPlayingUi = false;
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: secondPart.startMs);
    _showStatusBanner('Split Done');
  }

  Future<void> _deleteSelectedSegment() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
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
      await _ensureControllerForSegment(_selectedSegmentIndex,
          seekLocalMs: _segments[_selectedSegmentIndex].startMs);
    } else {
      await _controller?.dispose();
      _controller = null;
    }
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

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
          '-y -i ${_escapeFfArg(key)} -vframes 1 -vf "scale=88:104:force_original_aspect_ratio=increase,crop=88:104" -q:v 8 ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      final outFile = File(outPath);
      if (ReturnCode.isSuccess(rc) && outFile.existsSync() && mounted) {
        setState(() => _instantFirstFrameCache[key] = outFile);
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
          '-y -i ${_escapeFfArg(key)} -vf "fps=2.0,scale=88:104:force_original_aspect_ratio=increase,crop=88:104" -q:v 8 ${_escapeFfArg(outPattern)}';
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
          setState(() => _clipThumbnailsCache[key] = found.take(28).toList());
        }
      }
    } catch (_) {
    } finally {
      _extractingThumbPaths.remove(key);
    }
  }

  Future<void> _addVideoClip() async {
    if (_isPickingVideo) return;
    _isPickingVideo = true;
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      final file = File(picked.path);
      final tempCtrl = VideoPlayerController.file(file);
      await tempCtrl.initialize();
      final durMs = tempCtrl.value.duration.inMilliseconds
          .clamp(1000, 3600000)
          .toDouble();
      await tempCtrl.dispose();
      if (!mounted) return;

      _pushUndoSnapshot();
      await _controller?.pause();

      final insertIdx = _segments.isEmpty
          ? 0
          : (_selectedSegmentIndex.clamp(0, _segments.length - 1) + 1);
      final seg = _ClipSegment(
        id: 'seg_${DateTime.now().microsecondsSinceEpoch}',
        file: file,
        sourceDurationMs: durMs,
        startMs: 0.0,
        endMs: durMs,
      );

      setState(() {
        _mode = _StudioMode.video;
        _hideMuteAfterNaturalEnd = false;
        _segments.insert(insertIdx, seg);
        _selectedSegmentIndex = insertIdx;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIdx);
        _isPlayingUi = false;
      });

      unawaited(_extractFirstFrameInstant(file));
      unawaited(_extractClipThumbnailsIfNeeded(file));
      await _ensureControllerForSegment(insertIdx, seekLocalMs: 0.0);
      await _controller?.pause();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video add nahi ho paaya: $e')),
      );
    } finally {
      _isPickingVideo = false;
    }
  }

  Future<void> _exportVideo() async {
    if (_segments.isEmpty || _isSaving) return;
    await _controller?.pause();
    await _audioPlayer.pause();
    setState(() {
      _isSaving = true;
      _isPlayingUi = false;
      _exportStatusText =
          'Exporting ${_selectedRatio.shortTag} ($_selectedExportRes)...';
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final renderedParts = <String>[];
      final w = _selectedRatio.exportWidth;
      final h = _selectedRatio.exportHeight;

      for (int i = 0; i < _segments.length; i++) {
        final seg = _segments[i];
        final partPath =
            '${tempDir.path}/ZapCut_part_${i}_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final durSec = (seg.durationMs / 1000.0).toStringAsFixed(2);
        final ssSec = (seg.startMs / 1000.0).toStringAsFixed(2);
        final segMuted = seg.isMuted || _volumePercent <= 0.0;
        final gain = (_volumePercent / 100.0).clamp(0.0, 2.0);
        final vf =
            'scale=$w:$h:force_original_aspect_ratio=decrease,pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black';
        final audioArg = segMuted ? ' -an' : ' -af volume=${gain.toStringAsFixed(2)}';
        final cmd = seg.isBlank || seg.file == null
            ? '-y -f lavfi -i color=c=black:s=${w}x${h}:r=$_selectedExportFps:d=$durSec -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}'
            : '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(seg.file!.path)} -vf ${_escapeFfArg(vf)} -r $_selectedExportFps$audioArg -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc) && File(partPath).existsSync()) {
          renderedParts.add(partPath);
        }
      }

      if (renderedParts.isNotEmpty) {
        await Gal.putVideo(renderedParts.first);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video gallery mein save ho gayi!')),
        );
      }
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
      final bytes = await _captureBoundaryPng(_photoBoundaryKey);
      if (bytes != null && mounted) {
        await Gal.putImageBytes(bytes,
            name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}');
      }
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
      final bytes = await _captureBoundaryPng(_collageBoundaryKey);
      if (bytes != null && mounted) {
        await Gal.putImageBytes(bytes,
            name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}');
      }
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

  Widget _buildSegmentFrameStrip(_ClipSegment seg, double width) {
    if (seg.isBlank || seg.file == null) {
      return Container(color: const Color(0xFF141720));
    }
    final thumbs = _clipThumbnailsCache[seg.file!.path];
    final firstFrame = _instantFirstFrameCache[seg.file!.path];
    final tileCount = math.max(1, math.min(18, (width / 56.0).ceil()));
    return Row(
      children: List.generate(tileCount, (tIdx) {
        final File? tileFile = (thumbs != null && thumbs.isNotEmpty)
            ? thumbs[tIdx % thumbs.length]
            : firstFrame;
        return Expanded(
          child: tileFile != null && tileFile.existsSync()
              ? Image.file(tileFile, fit: BoxFit.cover, gaplessPlayback: true)
              : Container(color: const Color(0xFF232836)),
        );
      }),
    );
  }

  Widget _buildRulerScrubBarAndTicks(double trackWidth, double pxPerSec) {
    final totalSec = (trackWidth / pxPerSec).ceil();
    final tickCount = math.max(1, (totalSec ~/ 2) + 1);
    return SizedBox(
      width: trackWidth,
      height: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: trackWidth,
            height: 2,
            color: Colors.white.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: trackWidth,
            height: 13,
            child: Stack(
              clipBehavior: Clip.none,
              children: List.generate(tickCount, (i) {
                final sec = i * 2;
                return Positioned(
                  left: (sec * pxPerSec).toDouble(),
                  top: 0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 1, height: 5, color: Colors.white54),
                      const SizedBox(width: 2),
                      Text(
                        _formatRulerSec(sec * 1000.0),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontFeatures: [ui.FontFeature.tabularFigures()],
                        ),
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

  Widget _buildMuteClipTile() {
    return GestureDetector(
      onTap: _toggleMuteCurrentClip,
      child: Container(
        width: 52,
        height: 43,
        decoration: BoxDecoration(
          color: _isCurrentClipMuted
              ? Colors.amber.withValues(alpha: 0.22)
              : const Color(0xFF1A1D26),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: _isCurrentClipMuted ? Colors.amber : Colors.white24,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isCurrentClipMuted ? Icons.volume_off : Icons.volume_up,
              color: _isCurrentClipMuted ? Colors.amber : Colors.white,
              size: 16,
            ),
            const SizedBox(height: 1),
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

  // InShot-style timeline: Mute Clip + Clips + Ruler move together as one track
  // and clip cleanly behind the red '+' button.
  Widget _buildBottomTimelineRow() {
    final totalMs = _totalTimelineMs;
    final clampedCursor =
        _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();
    final bool isPaused = !_isDraggingTimeline && !_isPlayingUi && !_isAudioPlaying;
    final bool showMuteClip = isPaused && !_hideMuteAfterNaturalEnd;

    const double pxPerSec = 46.0;
    const double muteWidth = 56.0;
    final double clipsWidth = math.max(48.0, (totalMs / 1000.0) * pxPerSec);

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              InkWell(
                onTap: _addVideoClip,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _segments.isEmpty
                    ? Container(
                        height: 64,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141720),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Tap + to add video clip',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      )
                    : SizedBox(
                        height: 66,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double headX = 12.0;
                            final double progress = totalMs > 0
                                ? (clampedCursor / totalMs).clamp(0.0, 1.0)
                                : 0.0;
                            final double clipScrollOffset = progress * clipsWidth;
                            final double muteOffset =
                                showMuteClip ? muteWidth : 0.0;
                            final double trackLeft = headX - clipScrollOffset;

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragStart: (_) {
                                setState(() {
                                  _isDraggingTimeline = true;
                                  _isPlayingUi = false;
                                });
                                unawaited(_controller?.pause());
                              },
                              onHorizontalDragUpdate: (details) {
                                if (totalMs <= 0) return;
                                final deltaMs =
                                    (-details.delta.dx / pxPerSec) * 1000.0;
                                _previewCursorDuringDrag(_cursorMs + deltaMs);
                              },
                              onHorizontalDragEnd: (_) => unawaited(
                                _commitSeekToCursor(_cursorMs,
                                    selectSegment: true),
                              ),
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    AnimatedPositioned(
                                      duration: const Duration(milliseconds: 70),
                                      curve: Curves.linear,
                                      left: trackLeft,
                                      top: 1,
                                      bottom: 1,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (showMuteClip) ...[
                                            _buildMuteClipTile(),
                                            const SizedBox(width: 4),
                                          ],
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height: 43,
                                                child: Row(
                                                  children: List.generate(
                                                    _segments.length,
                                                    (i) {
                                                      final seg = _segments[i];
                                                      final w = math.max(
                                                        20.0,
                                                        (seg.durationMs /
                                                                1000.0) *
                                                            pxPerSec,
                                                      );
                                                      final isSelected = i ==
                                                          _selectedSegmentIndex;
                                                      return GestureDetector(
                                                        onTap: () =>
                                                            _selectSegmentAtIndex(
                                                                i),
                                                        child: Container(
                                                          width: w,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: const Color(
                                                                0xFF1E222D),
                                                            border: Border.all(
                                                              color: isSelected
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .white24,
                                                              width: isSelected
                                                                  ? 1.5
                                                                  : 0.8,
                                                            ),
                                                          ),
                                                          child:
                                                              _buildSegmentFrameStrip(
                                                                  seg, w),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                              _buildRulerScrubBarAndTicks(
                                                clipsWidth + muteOffset,
                                                pxPerSec,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      left: headX,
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
              ),
            ],
          ),
          if (_segments.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatClock(clampedCursor),
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                Text(
                  '${_segments.length} clip • ${_formatClock(totalMs)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewCanvas() {
    final isPlaying = _isPlayingUi || _isAudioPlaying;
    final bg = _backgrounds[_selectedBgIndex.clamp(0, _backgrounds.length - 1)];
    final filter = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];
    final seg = _currentSegment;

    Widget mediaWidget;
    if (seg != null && seg.isBlank) {
      mediaWidget = Container(color: Colors.black);
    } else if (_controller != null && _controller!.value.isInitialized) {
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
        transform: Matrix4.diagonal3Values(
          _flipHorizontal ? -1.0 : 1.0,
          _flipVertical ? -1.0 : 1.0,
          1.0,
        ),
        child: vp,
      );
      mediaWidget = RotatedBox(quarterTurns: _quarterTurns, child: vp);
    } else {
      final firstFrame =
          seg?.file != null ? _instantFirstFrameCache[seg!.file!.path] : null;
      mediaWidget = (firstFrame != null && firstFrame.existsSync())
          ? Image.file(firstFrame, fit: BoxFit.contain)
          : const Center(
              child: CircularProgressIndicator(
                  color: Colors.amber, strokeWidth: 2),
            );
    }

    if (filter.matrix != null) {
      mediaWidget = ColorFiltered(
        colorFilter: ColorFilter.matrix(filter.matrix!),
        child: mediaWidget,
      );
    }

    return SizedBox.expand(
      child: Center(
        child: AspectRatio(
          aspectRatio: _selectedRatio.ratio,
          child: RepaintBoundary(
            key: _canvasBoundaryKey,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => unawaited(_togglePlayPauseVideo(showIndicator: true)),
              child: Container(
                decoration:
                    BoxDecoration(gradient: LinearGradient(colors: bg.colors)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    mediaWidget,
                    if (_lastActionBanner.isNotEmpty)
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _lastActionBanner,
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_showCenterPlayIndicator)
                      Center(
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMainVideoToolTap(String id) {
    switch (id) {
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
        setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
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

  Widget _buildToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();
    Widget body;
    if (_activeTool == 'Canvas') {
      body = Row(
        children: _allRatios
            .map((r) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(r.shortTag, style: const TextStyle(fontSize: 11)),
                    selected: _selectedRatio.shortTag == r.shortTag,
                    selectedColor: Colors.amber,
                    onSelected: (_) => setState(() => _selectedRatio = r),
                  ),
                ))
            .toList(),
      );
    } else if (_activeTool == 'Filter') {
      body = Row(
        children: List.generate(
          _filters.length,
          (i) => Padding(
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
    } else if (_activeTool == 'Volume') {
      body = Row(
        children: [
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
        ],
      );
    } else if (_activeTool == 'Speed') {
      body = Row(
        children: [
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
          Text('${_playbackSpeed.toStringAsFixed(1)}x',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      );
    } else if (_activeTool == 'Flip') {
      body = Row(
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
    } else {
      body = Row(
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
          TextButton(
            onPressed: () => setState(() => _showToolDrawer = false),
            child: const Text('Done', style: TextStyle(color: Colors.amber)),
          ),
        ],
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
          Expanded(child: body),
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

  Widget _buildVideoEditorView() {
    final isPlaying = _isPlayingUi || _isAudioPlaying;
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
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          DropdownButton<String>(
            value: _selectedExportRes,
            dropdownColor: const Color(0xFF1C202B),
            underline: const SizedBox.shrink(),
            style: const TextStyle(
                color: Colors.cyanAccent, fontSize: 11.5, fontWeight: FontWeight.bold),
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
                          fontSize: 12),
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
                child: Text(_exportStatusText,
                    style: const TextStyle(color: Colors.amber, fontSize: 11)),
              ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: _buildPreviewCanvas(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _undoStack.isNotEmpty ? _undo : null,
                    icon: Icon(Icons.undo,
                        color:
                            _undoStack.isNotEmpty ? Colors.white70 : Colors.white24,
                        size: 19),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _redoStack.isNotEmpty ? _redo : null,
                    icon: Icon(Icons.redo,
                        color:
                            _redoStack.isNotEmpty ? Colors.white70 : Colors.white24,
                        size: 19),
                  ),
                  Expanded(
                    child: Center(
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: _togglePlayPauseVideo,
                        icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white, size: 28),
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
                        size: 20),
                  ),
                ],
              ),
            ),
            _buildToolDrawer(),
            Container(
              height: 52,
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
                  final active = _showToolDrawer && _activeTool == tool.id;
                  return GestureDetector(
                    onTap: () => _handleMainVideoToolTap(tool.id),
                    child: Container(
                      width: 58,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 3, vertical: 3),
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
                              size: 19,
                              color: active ? Colors.amber : Colors.white),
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
            ),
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
    img = Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(_photoFlipH ? -1.0 : 1.0, 1.0, 1.0),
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
                style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
                child: RepaintBoundary(key: _photoBoundaryKey, child: img)),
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
                style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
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
                          fit: _collageSmartFit ? BoxFit.cover : BoxFit.contain,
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
            Text('ZapCut',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('No Ads • No Watermark • Instant Export',
                style: TextStyle(
                    color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            _HubCard(
              title: 'Video Edit',
              subtitle: 'InShot-style Timeline, Mute Clip & Export',
              icon: Icons.video_call,
              color: Colors.amber,
              onTap: _addVideoClip,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Photo Edit',
              subtitle: 'Rotate & Flip',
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
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
