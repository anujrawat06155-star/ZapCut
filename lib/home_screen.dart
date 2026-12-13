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

class _ZapCutAudioTrack {
  final String id;
  final String title;
  final String artist;
  final String category; // 'Music' | 'My Music' | 'Hindi Song'
  final String? filePath;
  final String? assetPath;
  final Duration duration;
  final Duration startOffset;
  final double volumePercent;

  const _ZapCutAudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.category,
    this.filePath,
    this.assetPath,
    this.duration = const Duration(minutes: 3, seconds: 30),
    this.startOffset = Duration.zero,
    this.volumePercent = 100.0,
  });

  bool get hasPlayableSource =>
      (filePath != null && filePath!.isNotEmpty && File(filePath!).existsSync()) ||
      (assetPath != null && assetPath!.isNotEmpty);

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
    '.opus',
    '.amr',
  ];

  static Future<List<_ZapCutAudioTrack>> scanAllLocalAudio() async {
    final List<_ZapCutAudioTrack> found = [];
    final Set<String> seenPaths = {};

    const List<String> folders = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Recordings',
      '/storage/emulated/0/Audio',
      '/storage/emulated/0/Ringtones',
      '/storage/emulated/0/Notifications',
      '/storage/emulated/0/MIUI/sound_recorder',
      '/storage/emulated/0/Sounds',
    ];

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

          String label = 'Downloaded / Local Audio';
          if (lower.contains('record') ||
              lower.contains('voice') ||
              lower.contains('call')) {
            label = 'Recording • My Music';
          } else if (lower.contains('ringtone') ||
              lower.contains('alarm') ||
              lower.contains('notif')) {
            label = 'Ringtone • My Music';
          } else if (lower.contains('download')) {
            label = 'Download • My Music';
          }

          counter++;
          found.add(
            _ZapCutAudioTrack(
              id: 'local_${counter}_${entity.path.hashCode.abs()}',
              title: title,
              artist: label,
              category: 'My Music',
              filePath: entity.path,
              duration: const Duration(minutes: 3, seconds: 30),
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

  _ClipSegment({
    required this.id,
    required this.file,
    required this.sourceDurationMs,
    required this.startMs,
    required this.endMs,
    this.isMuted = false,
  });

  double get durationMs => (endMs - startMs).clamp(100.0, sourceDurationMs);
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
  final Map<String, List<File>> _clipThumbnailsCache = {};
  final Set<String> _extractingThumbPaths = {};

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;

  String _selectedExportRes = '1080p';
  final int _selectedExportFps = 30;
  bool _isSaving = false;
  String _exportStatusText = '';

  // Audio state
  String _audioTab = 'Music'; // 'Music' | 'My Music' | 'Hindi Song'
  String? _playingTrackId;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 100.0;

  final List<_ZapCutAudioTrack> _addedAudioTracks = [];
  String? _selectedAudioTrackId;
  bool _showAudioTrackToolbar = false;

  // Video visual settings
  double _volumePercent = 200.0;
  double _playbackSpeed = 1.0;
  int _selectedBgIndex = 0;
  int _selectedFilterIndex = 0;
  int _quarterTurns = 0;
  bool _fitMode = true;

  String _activeTool = 'Audio';
  bool _showToolDrawer = false;

  // Photo & Collage state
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
        name: 'Dark', colors: [Color(0xFF0E1117), Color(0xFF1A202C)]),
    _BackgroundPreset(
        name: 'Sunset', colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
    _BackgroundPreset(
        name: 'Ocean', colors: [Color(0xFF1FA2FF), Color(0xFF12D8FA)]),
    _BackgroundPreset(
        name: 'Violet', colors: [Color(0xFF833AB4), Color(0xFFFD1D1D)]),
  ];

  static const List<_ZapCutAudioTrack> _englishAndRingtoneSongs = [
    _ZapCutAudioTrack(
      id: 'eng_1',
      title: 'Slip And Slide',
      artist: 'English Song • Pop',
      category: 'Music',
      duration: Duration(minutes: 3, seconds: 40),
    ),
    _ZapCutAudioTrack(
      id: 'eng_2',
      title: 'Night Vibes',
      artist: 'English Song • Chill',
      category: 'Music',
      duration: Duration(minutes: 3, seconds: 15),
    ),
    _ZapCutAudioTrack(
      id: 'eng_3',
      title: 'Rise Epic Beat',
      artist: 'English Song • Energetic',
      category: 'Music',
      duration: Duration(minutes: 2, seconds: 50),
    ),
    _ZapCutAudioTrack(
      id: 'ring_1',
      title: 'Classic Flute Ringtone',
      artist: 'Ringtone • Melody',
      category: 'Music',
      duration: Duration(seconds: 42),
    ),
    _ZapCutAudioTrack(
      id: 'ring_2',
      title: 'Modern Vibe Ringtone',
      artist: 'Ringtone • Alert',
      category: 'Music',
      duration: Duration(seconds: 35),
    ),
  ];

  static const List<_ZapCutAudioTrack> _hindiSongs = [
    _ZapCutAudioTrack(
      id: 'hin_1',
      title: 'Dil Yamla Pagla Diwana',
      artist: 'Hindi Song • Classic',
      category: 'Hindi Song',
      duration: Duration(minutes: 4, seconds: 12),
    ),
    _ZapCutAudioTrack(
      id: 'hin_2',
      title: 'Dil Se Re',
      artist: 'Hindi Song • Soulful',
      category: 'Hindi Song',
      duration: Duration(minutes: 5, seconds: 20),
    ),
    _ZapCutAudioTrack(
      id: 'hin_3',
      title: 'Tere Sang Yaara',
      artist: 'Hindi Song • Romantic',
      category: 'Hindi Song',
      duration: Duration(minutes: 4, seconds: 45),
    ),
    _ZapCutAudioTrack(
      id: 'hin_4',
      title: 'Kesariya Ishq',
      artist: 'Hindi Song • Melody',
      category: 'Hindi Song',
      duration: Duration(minutes: 4, seconds: 28),
    ),
    _ZapCutAudioTrack(
      id: 'hin_5',
      title: 'Sufi Lo-Fi Raat',
      artist: 'Hindi Song • Lo-Fi',
      category: 'Hindi Song',
      duration: Duration(minutes: 3, seconds: 50),
    ),
  ];

  static const List<_ToolButtonSpec> _topTools = [
    _ToolButtonSpec(
        id: 'Split',
        label: 'Split',
        icon: Icons.vertical_split,
        accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(
        id: 'Delete',
        label: 'Delete',
        icon: Icons.delete_outline,
        accentColor: Colors.redAccent),
    _ToolButtonSpec(
        id: 'Audio',
        label: 'Audio',
        icon: Icons.music_note,
        accentColor: Colors.cyanAccent),
    _ToolButtonSpec(
        id: 'Canvas',
        label: 'Canvas',
        icon: Icons.aspect_ratio,
        accentColor: Colors.amber),
    _ToolButtonSpec(
        id: 'Filter',
        label: 'Filter',
        icon: Icons.filter_vintage,
        accentColor: Colors.pinkAccent),
    _ToolButtonSpec(
        id: 'Volume',
        label: 'Volume',
        icon: Icons.volume_up,
        accentColor: Colors.greenAccent),
    _ToolButtonSpec(
        id: 'Speed',
        label: 'Speed',
        icon: Icons.speed,
        accentColor: Colors.orangeAccent),
    _ToolButtonSpec(
        id: 'Background',
        label: 'BG',
        icon: Icons.wallpaper,
        accentColor: Colors.amber),
    _ToolButtonSpec(
        id: 'Rotate',
        label: 'Rotate',
        icon: Icons.rotate_90_degrees_cw,
        accentColor: Colors.orangeAccent),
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

  double _effectivePlayerGain() {
    if (_isCurrentClipMuted || _volumePercent <= 0.0) return 0.0;
    return (_volumePercent / 100.0).clamp(0.0, 1.0);
  }

  double _effectiveSpeed() => _playbackSpeed.clamp(0.25, 4.0).toDouble();

  Future<void> _playFullTrack(_ZapCutAudioTrack track,
      {Duration? position}) async {
    await _audioPlayer.stop();
    final vol = (track.volumePercent / 100.0).clamp(0.0, 1.0);
    await _audioPlayer.setVolume(vol > 0 ? vol : 1.0);

    if (track.filePath != null &&
        track.filePath!.isNotEmpty &&
        File(track.filePath!).existsSync()) {
      await _audioPlayer.play(
        DeviceFileSource(track.filePath!),
        position: position ?? Duration.zero,
      );
    } else if (track.assetPath != null && track.assetPath!.isNotEmpty) {
      await _audioPlayer.play(
        AssetSource(track.assetPath!),
        position: position ?? Duration.zero,
      );
    }
  }

  Future<void> _syncAudioWithTimeline({required bool shouldPlay}) async {
    final activeTrack = _selectedAudioTrack ??
        (_addedAudioTracks.isNotEmpty ? _addedAudioTracks.last : null);
    if (activeTrack == null || !activeTrack.hasPlayableSource) return;

    if (shouldPlay) {
      final offsetMs = (_cursorMs - activeTrack.startOffset.inMilliseconds)
          .clamp(0.0, activeTrack.duration.inMilliseconds.toDouble())
          .round();
      await _playFullTrack(
        activeTrack,
        position: Duration(milliseconds: offsetMs),
      );
    } else {
      await _audioPlayer.pause();
    }
  }

  Future<void> _toggleTrackPreview(_ZapCutAudioTrack track) async {
    if (!track.hasPlayableSource) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${track.title} ke liye My Music ya Files se apna gaana chunein taaki pura gana baje.',
          ),
        ),
      );
      return;
    }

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

    if (mounted) {
      setState(() {
        _playingTrackId = track.id;
        _isAudioPlaying = true;
      });
    }
    await _playFullTrack(track, position: Duration.zero);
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
      _showAudioTrackToolbar = true;
      _showToolDrawer = false;
    });

    if (track.hasPlayableSource) {
      await _playFullTrack(track, position: Duration.zero);
    }
  }

  Future<void> _openAudioScreen() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() => _playingTrackId = null);

    final chosen = await showModalBottomSheet<_ZapCutAudioTrack>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141720),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _ZapCutAudioPickerSheet(
        initialTab: _audioTab,
        musicSongs: _englishAndRingtoneSongs,
        hindiSongs: _hindiSongs,
        onPreviewTrack: _toggleTrackPreview,
        onPickFromFiles: _pickPhoneAudioFileAndReturnTrack,
      ),
    );

    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() => _playingTrackId = null);

    if (chosen != null) {
      await _addTrackToTimeline(chosen);
    }
  }

  Future<_ZapCutAudioTrack?> _pickPhoneAudioFileAndReturnTrack() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'mp3',
          'm4a',
          'wav',
          'aac',
          'ogg',
          'flac',
          'opus',
          'amr'
        ],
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
        duration: const Duration(minutes: 3, seconds: 30),
        startOffset: Duration(milliseconds: _cursorMs.round()),
        volumePercent: _bgMusicVolumePercent,
      );
    } catch (_) {
      return null;
    }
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
    if (_addedAudioTracks.isEmpty) {
      unawaited(_audioPlayer.stop());
    }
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
      _showAudioTrackToolbar = false;
    });
    await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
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
    );
    final secondPart = _ClipSegment(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutLocalMs,
      endMs: seg.endMs,
      isMuted: seg.isMuted,
    );

    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
    });
  }

  Future<void> _deleteSelectedSegment() async {
    if (_segments.isEmpty) return;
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
      final activeAudio = _selectedAudioTrack ??
          (_addedAudioTracks.isNotEmpty ? _addedAudioTracks.last : null);
      final audioPath = activeAudio?.filePath;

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
          const SnackBar(
            content: Text('Video song ke saath gallery mein save ho gayi!'),
          ),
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
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Widget _buildPreviewCanvas() {
    final isPlaying = _controller?.value.isPlaying ?? false;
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => unawaited(_togglePlayPauseVideo(showIndicator: true)),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: bg.colors),
                borderRadius: BorderRadius.circular(4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    mediaWidget,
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudioInlineBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Music', style: TextStyle(fontSize: 11)),
            selected: _audioTab == 'Music',
            selectedColor: Colors.amber,
            onSelected: (_) async {
              setState(() => _audioTab = 'Music');
              await _openAudioScreen();
            },
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('My Music', style: TextStyle(fontSize: 11)),
            selected: _audioTab == 'My Music',
            selectedColor: Colors.amber,
            onSelected: (_) async {
              setState(() => _audioTab = 'My Music');
              await _openAudioScreen();
            },
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: const Text('Hindi Song', style: TextStyle(fontSize: 11)),
            selected: _audioTab == 'Hindi Song',
            selectedColor: Colors.amber,
            onSelected: (_) async {
              setState(() => _audioTab = 'Hindi Song');
              await _openAudioScreen();
            },
          ),
          const Spacer(),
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
    if (_activeTool == 'Audio') return _buildAudioInlineBar();

    Widget content;
    if (_activeTool == 'Canvas') {
      content = SizedBox(
        height: 40,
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
    } else if (_activeTool == 'Filter') {
      content = SizedBox(
        height: 36,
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
    } else if (_activeTool == 'Volume') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Video Volume: ${_volumePercent.round()}%',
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
              await _controller?.setVolume(_effectivePlayerGain());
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
              await _controller?.setPlaybackSpeed(_effectiveSpeed());
            },
          ),
        ],
      );
    } else if (_activeTool == 'Background') {
      content = SizedBox(
        height: 36,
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
    } else {
      content = Row(
        children: [
          ActionChip(
            label: const Text('Rotate 90°', style: TextStyle(fontSize: 11)),
            onPressed: () =>
                setState(() => _quarterTurns = (_quarterTurns + 1) % 4),
          ),
          const Spacer(),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      );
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
      height: 54,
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
              if (tool.id == 'Audio') {
                setState(() {
                  _activeTool = 'Audio';
                  _showToolDrawer = true;
                  _showAudioTrackToolbar = false;
                });
                unawaited(_openAudioScreen());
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
                  Icon(tool.icon,
                      size: 19, color: active ? color : Colors.white),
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
              ? Image.file(tileFile, fit: BoxFit.cover, gaplessPlayback: true)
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
                  style: const TextStyle(color: Colors.white54, fontSize: 9),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMovingMuteClipBadge() {
    return GestureDetector(
      onTap: _toggleMuteCurrentClip,
      child: Container(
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
            color: Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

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
              140.0,
              ((tr.duration.inMilliseconds / 1000.0) * pxPerSec)
                  .clamp(140.0, 280.0),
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
                  color:
                      sel ? const Color(0xFF7B4BFF) : const Color(0xFF5D3BC4),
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
                            child: Container(
                              height: 64,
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
                                          height: 40,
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
                                                final isSelected =
                                                    i == _selectedSegmentIndex;
                                                return GestureDetector(
                                                  onTap: () =>
                                                      _selectSegmentAtIndex(i),
                                                  child: Container(
                                                    width: w,
                                                    margin: EdgeInsets.only(
                                                      right: i <
                                                              _segments.length -
                                                                  1
                                                          ? 4.0
                                                          : 0.0,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFF1E222D),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Colors.amber
                                                            : Colors.white24,
                                                        width: isSelected
                                                            ? 1.6
                                                            : 1.0,
                                                      ),
                                                    ),
                                                    child: _buildSegmentFrameStrip(
                                                        seg, w),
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
          SizedBox(
            height: 250,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: _buildPreviewCanvas(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: const Color(0xFF0E1015),
            child: Row(
              children: [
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
                    color:
                        _segments.isEmpty ? Colors.white24 : Colors.redAccent,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          _buildSelectedAudioTrackToolbar(),
          _buildToolDrawer(),
          _buildTopToolsBar(),
          Expanded(child: _buildBottomTimelineRow()),
        ],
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
              subtitle:
                  'Full Song Playback, My Music & Hindi Song, Split & Export',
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
  final List<_ZapCutAudioTrack> musicSongs;
  final List<_ZapCutAudioTrack> hindiSongs;
  final Future<void> Function(_ZapCutAudioTrack track) onPreviewTrack;
  final Future<_ZapCutAudioTrack?> Function() onPickFromFiles;

  const _ZapCutAudioPickerSheet({
    required this.initialTab,
    required this.musicSongs,
    required this.hindiSongs,
    required this.onPreviewTrack,
    required this.onPickFromFiles,
  });

  @override
  State<_ZapCutAudioPickerSheet> createState() => _ZapCutAudioPickerSheetState();
}

class _ZapCutAudioPickerSheetState extends State<_ZapCutAudioPickerSheet> {
  late String _activeTab;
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
    final sourceList = _activeTab == 'My Music'
        ? _myMusicSongs
        : (_activeTab == 'Hindi Song' ? widget.hindiSongs : widget.musicSongs);

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? sourceList
        : sourceList
            .where((t) =>
                t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q))
            .toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(4)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _TabHeaderItem(
                  label: 'Music',
                  selected: _activeTab == 'Music',
                  onTap: () => setState(() => _activeTab = 'Music'),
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
                const Spacer(),
                IconButton(
                  onPressed: () => setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) _query = '';
                  }),
                  icon: const Icon(Icons.search, color: Colors.white, size: 22),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await widget.onPickFromFiles();
                    if (picked != null && context.mounted) {
                      Navigator.pop(context, picked);
                    }
                  },
                  child: const Text('Files',
                      style: TextStyle(color: Colors.amber, fontSize: 12)),
                ),
              ],
            ),
          ),
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Song, ringtone ya recording search karein...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.amber),
                  filled: true,
                  fillColor: const Color(0xFF1F2433),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Expanded(
            child: _activeTab == 'My Music' && _loadingLocal
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.amber))
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _activeTab == 'My Music'
                                  ? 'Phone mein downloaded songs ya recordings nahi dikh rahe.'
                                  : 'Is tab mein koi song nahi mila.',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12.5),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () async {
                                final picked = await widget.onPickFromFiles();
                                if (picked != null && context.mounted) {
                                  Navigator.pop(context, picked);
                                }
                              },
                              icon: const Icon(Icons.folder_open, size: 18),
                              label: const Text('Files Se Song Chunein'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) {
                          final song = filtered[i];
                          final isPlaying = _previewingId == song.id;
                          return ListTile(
                            leading: IconButton(
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill,
                                color: Colors.amber,
                                size: 30,
                              ),
                              onPressed: () async {
                                setState(() {
                                  _previewingId = isPlaying ? null : song.id;
                                });
                                await widget.onPreviewTrack(song);
                              },
                            ),
                            title: Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${song.artist} • ${_formatDur(song.duration)}',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 11.5),
                            ),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7B4BFF),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                              ),
                              onPressed: () => Navigator.pop(context, song),
                              child: const Text('Use',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold)),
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
              color: selected ? Colors.amber : Colors.white60,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 2,
            width: 34,
            color: selected ? Colors.amber : Colors.transparent,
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
