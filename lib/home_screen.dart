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
  final Duration duration;
  final Duration startOffset;
  final double volumePercent;
  final double speed;
  final bool loop;

  const _ZapCutAudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.category,
    this.filePath,
    this.duration = const Duration(minutes: 2, seconds: 30),
    this.startOffset = Duration.zero,
    this.volumePercent = 100.0,
    this.speed = 1.0,
    this.loop = false,
  });

  _ZapCutAudioTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? category,
    String? filePath,
    Duration? duration,
    Duration? startOffset,
    double? volumePercent,
    double? speed,
    bool? loop,
  }) {
    return _ZapCutAudioTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      category: category ?? this.category,
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      startOffset: startOffset ?? this.startOffset,
      volumePercent: volumePercent ?? this.volumePercent,
      speed: speed ?? this.speed,
      loop: loop ?? this.loop,
    );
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

  _ClipSegment({
    required this.id,
    this.file,
    this.isBlank = false,
    required this.sourceDurationMs,
    required this.startMs,
    required this.endMs,
    this.isMuted = false,
    this.isReversed = false,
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
  bool _isDraggingTimeline = false;
  bool _isPlayingUi = false;
  bool _hideMuteAfterNaturalEnd = false;
  bool _isAudioPlaying = false;
  bool _isSaving = false;
  String _selectedExportRes = '1080p';
  final int _selectedExportFps = 30;

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;
  double _volumePercent = 100.0;
  double _playbackSpeed = 1.0;
  int _quarterTurns = 0;
  bool _flipHorizontal = false;
  bool _flipVertical = false;
  bool _fitMode = true;
  int _selectedFilterIndex = 0;
  int _selectedBgIndex = 0;

  final List<_ZapCutAudioTrack> _addedAudioTracks = [];
  String? _selectedAudioTrackId;
  final List<_OverlayItem> _overlays = [];
  String? _selectedOverlayId;
  final TextEditingController _textOverlayController =
      TextEditingController(text: 'ZapCut');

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
      name: 'Dramatic B&W',
      matrix: [
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
        0.35, 0.35, 0.35, 0, -6,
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

  _RatioOption _selectedRatio = _allRatios.first;

  double get _totalTimelineMs {
    double sum = 0;
    for (final s in _segments) {
      sum += s.durationMs;
    }
    return sum;
  }

  _ClipSegment? get _currentSegment {
    if (_segments.isEmpty) return null;
    return _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
  }

  bool get _isCurrentClipMuted => _currentSegment?.isMuted ?? false;

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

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

  double _timelineOffsetOfSegmentStart(int segIndex) {
    double acc = 0.0;
    for (int i = 0; i < segIndex && i < _segments.length; i++) {
      acc += _segments[i].durationMs;
    }
    return acc;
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

  Future<void> _ensureControllerForSegment(
    int index, {
    double? seekLocalMs,
    bool shouldSeek = true,
  }) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];
    if (seg.isBlank || seg.file == null) return;

    final gain = (seg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);

    if (_loadedFilePath == seg.file!.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      await _controller!.setVolume(gain);
      await _controller!.setPlaybackSpeed(_playbackSpeed.clamp(0.25, 4.0));
      if (shouldSeek && seekLocalMs != null) {
        await _controller!.seekTo(
          Duration(milliseconds: seekLocalMs.clamp(seg.startMs, seg.endMs).round()),
        );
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
    await ctrl.setVolume(gain);
    await ctrl.setPlaybackSpeed(_playbackSpeed.clamp(0.25, 4.0));
    ctrl.addListener(_onPlayerTick);

    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    _controller = ctrl;
    _loadedFilePath = seg.file!.path;
    if (shouldSeek) {
      final target = (seekLocalMs ?? seg.startMs).clamp(seg.startMs, seg.endMs);
      await _controller?.seekTo(Duration(milliseconds: target.round()));
    }
    if (mounted) setState(() {});
  }

  void _onPlayerTick() {
    if (!mounted ||
        _isDraggingTimeline ||
        _controller == null ||
        !_controller!.value.isInitialized ||
        !_controller!.value.isPlaying ||
        _segments.isEmpty) {
      return;
    }
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    if (posMs >= seg.endMs - 25.0) {
      unawaited(_controller?.pause());
      setState(() {
        _cursorMs = _totalTimelineMs;
        _isPlayingUi = false;
        _hideMuteAfterNaturalEnd = true;
      });
      return;
    }
    final currentGlobal = (_timelineOffsetOfSegmentStart(idx) +
            (posMs - seg.startMs).clamp(0.0, seg.durationMs))
        .clamp(0.0, _totalTimelineMs)
        .toDouble();
    if ((currentGlobal - _cursorMs).abs() >= 12.0) {
      setState(() => _cursorMs = currentGlobal);
    }
  }

  Future<void> _togglePlayPauseVideo() async {
    if (_segments.isEmpty) {
      await _addVideoClip();
      return;
    }
    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying) {
      await ctrl.pause();
      await _audioPlayer.pause();
      if (mounted) setState(() => _isPlayingUi = false);
      return;
    }
    _hideMuteAfterNaturalEnd = false;
    final loc = _locateAtTimeline(_cursorMs);
    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
    await _controller?.play();
    if (mounted) setState(() => _isPlayingUi = true);
  }

  Future<void> _addVideoClip() async {
    final picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final file = File(picked.path);
    final ctrl = VideoPlayerController.file(file);
    await ctrl.initialize();
    final durMs =
        ctrl.value.duration.inMilliseconds.clamp(1000, 3600000).toDouble();
    await ctrl.dispose();
    if (!mounted) return;

    setState(() {
      _mode = _StudioMode.video;
      _segments.add(
        _ClipSegment(
          id: 'seg_${DateTime.now().microsecondsSinceEpoch}',
          file: file,
          sourceDurationMs: durMs,
          startMs: 0.0,
          endMs: durMs,
        ),
      );
      _selectedSegmentIndex = _segments.length - 1;
      _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
      _hideMuteAfterNaturalEnd = false;
    });
    await _ensureControllerForSegment(_selectedSegmentIndex, seekLocalMs: 0.0);
  }

  Future<void> _pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = result?.files.single.path;
    if (path == null || !File(path).existsSync() || !mounted) return;
    final track = _ZapCutAudioTrack(
      id: 'aud_${DateTime.now().microsecondsSinceEpoch}',
      title: result!.files.single.name.replaceAll(RegExp(r'\.[^.]+$'), ''),
      artist: 'My Music',
      category: 'My Music',
      filePath: path,
    );
    setState(() {
      _addedAudioTracks
        ..clear()
        ..add(track);
      _selectedAudioTrackId = track.id;
    });
  }

  void _toggleMuteCurrentClip() {
    final seg = _currentSegment;
    if (seg == null) return;
    setState(() => seg.isMuted = !seg.isMuted);
    unawaited(_controller?.setVolume(seg.isMuted ? 0.0 : _volumePercent / 100.0));
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final cut = loc.localMs.clamp(seg.startMs + 150.0, seg.endMs - 150.0);
    final first = seg.copyWith(id: '${seg.id}_a', endMs: cut);
    final second = seg.copyWith(id: '${seg.id}_b', startMs: cut);
    setState(() {
      _segments.replaceRange(idx, idx + 1, [first, second]);
      _selectedSegmentIndex = idx + 1;
    });
  }

  void _deleteSelectedSegment() {
    if (_segments.isEmpty) return;
    setState(() {
      _segments.removeAt(_selectedSegmentIndex.clamp(0, _segments.length - 1));
      _selectedSegmentIndex =
          _segments.isEmpty ? 0 : _selectedSegmentIndex.clamp(0, _segments.length - 1);
      _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
    });
  }

  Future<void> _exportVideo() async {
    final seg = _currentSegment;
    if (seg == null || seg.file == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final tempDir = await getTemporaryDirectory();
      final outPath =
          '${tempDir.path}/ZapCut_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final ss = (seg.startMs / 1000.0).toStringAsFixed(2);
      final dur = (seg.durationMs / 1000.0).toStringAsFixed(2);
      final audioArg = seg.isMuted ? ' -an' : '';
      final cmd =
          '-y -ss $ss -t $dur -i ${_escapeFfArg(seg.file!.path)} -r $_selectedExportFps$audioArg -c:v libx264 -preset ultrafast ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc) && File(outPath).existsSync()) {
        await Gal.putVideo(outPath);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video gallery mein save ho gayi!')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<Uint8List?> _captureBoundaryPng(GlobalKey key) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _pickPhotoForEditor() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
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
      if (bytes == null || !mounted) return;
      await Gal.putImageBytes(bytes,
          name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo save ho gayi!')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  Future<void> _pickPhotosForCollage() async {
    final picked = await _picker.pickMultiImage();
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
      if (bytes == null || !mounted) return;
      await Gal.putImageBytes(bytes,
          name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collage save ho gaya!')),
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
    final bg = _backgrounds[_selectedBgIndex.clamp(0, _backgrounds.length - 1)];
    final filter = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];

    Widget media = (_controller != null && _controller!.value.isInitialized)
        ? FittedBox(
            fit: _fitMode ? BoxFit.contain : BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          )
        : const Center(
            child: Text('Tap + to add video',
                style: TextStyle(color: Colors.white54)),
          );

    media = Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(
        _flipHorizontal ? -1.0 : 1.0,
        _flipVertical ? -1.0 : 1.0,
        1.0,
      ),
      child: RotatedBox(quarterTurns: _quarterTurns, child: media),
    );

    if (filter.matrix != null) {
      media = ColorFiltered(
        colorFilter: ColorFilter.matrix(filter.matrix!),
        child: media,
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: _selectedRatio.ratio,
        child: RepaintBoundary(
          key: _canvasBoundaryKey,
          child: GestureDetector(
            onTap: () => unawaited(_togglePlayPauseVideo()),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: bg.colors),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  media,
                  ..._overlays.map((ov) {
                    final selected = ov.id == _selectedOverlayId;
                    return Positioned(
                      left: ov.normalizedPos.dx * 160,
                      top: ov.normalizedPos.dy * 220,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedOverlayId = ov.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: selected
                              ? BoxDecoration(
                                  border: Border.all(color: Colors.amber),
                                )
                              : null,
                          child: Text(
                            ov.content,
                            style: TextStyle(
                              color: ov.color,
                              fontSize: ov.fontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMuteClipTile() {
    return SizedBox(
      width: 52,
      height: 56,
      child: GestureDetector(
        onTap: _toggleMuteCurrentClip,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isCurrentClipMuted ? Icons.volume_off : Icons.volume_up,
              color: _isCurrentClipMuted ? Colors.amber : Colors.white,
              size: 19,
            ),
            const SizedBox(height: 2),
            Text(
              'Mute Clip',
              style: TextStyle(
                color: _isCurrentClipMuted ? Colors.amber : Colors.white70,
                fontSize: 8.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRulerScrubBarAndTicks(double trackWidth, double pxPerSec) {
    final totalSec = (trackWidth / pxPerSec).ceil();
    final tickCount = math.max(1, (totalSec ~/ 2) + 1);
    return SizedBox(
      width: trackWidth,
      height: 18,
      child: Stack(
        children: List.generate(tickCount, (i) {
          final sec = i * 2;
          return Positioned(
            left: sec * pxPerSec,
            top: 0,
            child: Text(
              _formatRulerSec(sec * 1000.0),
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomTimelineRow() {
    final totalMs = _totalTimelineMs;
    final clampedCursor =
        _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();
    final bool isPaused =
        !_isDraggingTimeline && !_isPlayingUi && !_isAudioPlaying;
    final bool showMuteClip =
        isPaused && !_hideMuteAfterNaturalEnd && clampedCursor <= 150.0;

    const double pxPerSec = 46.0;
    const double muteWidth = 52.0;
    final double clipsWidth = math.max(48.0, (totalMs / 1000.0) * pxPerSec);
    final double stripHeight = _addedAudioTracks.isNotEmpty ? 92.0 : 64.0;

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 42,
                height: 56,
                child: InkWell(
                  onTap: _addVideoClip,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF3B30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _segments.isEmpty
                    ? Container(
                        height: 54,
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
                        height: stripHeight,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final halfWidth = constraints.maxWidth / 2;
                            final progress = totalMs > 0
                                ? (clampedCursor / totalMs).clamp(0.0, 1.0)
                                : 0.0;
                            final clipLeft =
                                (halfWidth - (progress * clipsWidth)).toDouble();
                            final double trackLeft =
                                clipLeft + (showMuteClip ? muteWidth : 0.0);

                            return GestureDetector(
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
                                final next = (_cursorMs + deltaMs)
                                    .clamp(0.0, totalMs)
                                    .toDouble();
                                final loc = _locateAtTimeline(next);
                                setState(() {
                                  _cursorMs = next;
                                  _selectedSegmentIndex = loc.index;
                                });
                                unawaited(_ensureControllerForSegment(
                                    loc.index,
                                    seekLocalMs: loc.localMs));
                              },
                              onHorizontalDragEnd: (_) =>
                                  setState(() => _isDraggingTimeline = false),
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF141720),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Stack(
                                        children: [
                                          if (showMuteClip)
                                            Positioned(
                                              left: clipLeft,
                                              top: 4,
                                              child: _buildMuteClipTile(),
                                            ),
                                          Positioned(
                                            left: trackLeft,
                                            top: 1,
                                            bottom: 1,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(
                                                  height: 43,
                                                  child: Row(
                                                    children: List.generate(
                                                      _segments.length,
                                                      (i) {
                                                        final seg =
                                                            _segments[i];
                                                        final w = math.max(
                                                          24.0,
                                                          (seg.durationMs /
                                                                  1000.0) *
                                                              pxPerSec,
                                                        );
                                                        return Container(
                                                          width: w,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: const Color(
                                                                0xFF1E222D),
                                                            border: Border.all(
                                                              color: i ==
                                                                      _selectedSegmentIndex
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .white24,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                _buildRulerScrubBarAndTicks(
                                                  clipsWidth,
                                                  pxPerSec,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      left: halfWidth - 1.25,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatClock(clampedCursor),
                  style: const TextStyle(color: Colors.white70, fontSize: 10)),
              Text(
                '${_segments.length} clip • ${_formatClock(totalMs)}',
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVideoEditorView() {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: const Text('ZapCut', style: TextStyle(color: Colors.white)),
        actions: [
          DropdownButton<String>(
            value: _selectedExportRes,
            dropdownColor: const Color(0xFF1C202B),
            underline: const SizedBox.shrink(),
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
            child: const Text('Export',
                style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _buildPreviewCanvas(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(
                    _isPlayingUi ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  onPressed: _togglePlayPauseVideo,
                ),
                IconButton(
                  icon: const Icon(Icons.music_note, color: Colors.white),
                  onPressed: _pickAudioFile,
                ),
                IconButton(
                  icon: const Icon(Icons.vertical_split, color: Colors.white),
                  onPressed: _splitAtCursor,
                ),
                IconButton(
                  icon: const Icon(Icons.rotate_90_degrees_cw,
                      color: Colors.white),
                  onPressed: () =>
                      setState(() => _quarterTurns = (_quarterTurns + 1) % 4),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: _deleteSelectedSegment,
                ),
              ],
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
        : const Center(child: Text('No photo'));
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
        title: const Text('ZapCut Photo'),
        actions: [
          TextButton(
            onPressed: _isSavingPhoto ? null : _saveEditedPhoto,
            child: const Text('Save', style: TextStyle(color: Colors.amber)),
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
          Slider(
            value: _photoBrightness.clamp(-50.0, 50.0),
            min: -50.0,
            max: 50.0,
            onChanged: (v) => setState(() => _photoBrightness = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.rotate_90_degrees_cw, color: Colors.white),
                onPressed: () => setState(
                    () => _photoQuarterTurns = (_photoQuarterTurns + 1) % 4),
              ),
              IconButton(
                icon: const Icon(Icons.flip, color: Colors.white),
                onPressed: () => setState(() => _photoFlipH = !_photoFlipH),
              ),
            ],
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
        title: Text('ZapCut Collage (${_collageFiles.length})'),
        actions: [
          TextButton(
            onPressed: _isSavingCollage ? null : _saveCollageImage,
            child: const Text('Save', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RepaintBoundary(
              key: _collageBoundaryKey,
              child: GridView.builder(
                padding: EdgeInsets.all(_collageGap),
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
          Row(
            children: [
              FilterChip(
                label: const Text('Smart Fit'),
                selected: _collageSmartFit,
                onSelected: (v) => setState(() => _collageSmartFit = v),
              ),
              Expanded(
                child: Slider(
                  value: _collageGap.clamp(0.0, 20.0),
                  min: 0.0,
                  max: 20.0,
                  onChanged: (v) => setState(() => _collageGap = v),
                ),
              ),
            ],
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
        title: const Text('ZapCut', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            tileColor: const Color(0xFF14161D),
            leading: const Icon(Icons.video_call, color: Colors.amber),
            title: const Text('Video Edit', style: TextStyle(color: Colors.white)),
            onTap: _addVideoClip,
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: const Color(0xFF14161D),
            leading: const Icon(Icons.photo_library, color: Colors.cyanAccent),
            title: const Text('Photo Edit', style: TextStyle(color: Colors.white)),
            onTap: _pickPhotoForEditor,
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: const Color(0xFF14161D),
            leading: const Icon(Icons.grid_view, color: Colors.pinkAccent),
            title: const Text('Collage', style: TextStyle(color: Colors.white)),
            onTap: _pickPhotosForCollage,
          ),
        ],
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
