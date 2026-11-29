import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class _RatioOption {
  final String label;
  final String shortTag;
  final double ratio;
  final bool isQuick;

  const _RatioOption({
    required this.label,
    required this.shortTag,
    required this.ratio,
    this.isQuick = false,
  });
}

class _FilterPreset {
  final String name;
  final List<double>? matrix;

  const _FilterPreset({required this.name, this.matrix});
}

class _StickerItem {
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const _StickerItem({
    required this.id,
    required this.label,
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController _textInputController =
      TextEditingController(text: 'ZapCut Reel');

  File? _selectedVideo;
  VideoPlayerController? _controller;
  bool _isVideoSelectedOnCanvas = true;
  bool _expandPreview = false;

  // Trim & Split state (in milliseconds)
  double _totalDurationMs = 15000;
  double _trimStartMs = 0;
  double _trimEndMs = 15000;
  double? _splitPointMs;
  int _activeSegment = 1;

  static const List<_RatioOption> _allRatios = [
    _RatioOption(label: '9:16', shortTag: '9:16', ratio: 9 / 16, isQuick: true),
    _RatioOption(label: '4:5', shortTag: '4:5', ratio: 4 / 5, isQuick: true),
    _RatioOption(label: '1:1', shortTag: '1:1', ratio: 1 / 1, isQuick: true),
    _RatioOption(label: '16:9', shortTag: '16:9', ratio: 16 / 9, isQuick: true),
    _RatioOption(label: '3:4', shortTag: '3:4', ratio: 3 / 4),
    _RatioOption(label: '4:3', shortTag: '4:3', ratio: 4 / 3),
    _RatioOption(label: '2:3', shortTag: '2:3', ratio: 2 / 3),
    _RatioOption(label: '3:2', shortTag: '3:2', ratio: 3 / 2),
    _RatioOption(label: '2.35:1', shortTag: '2.35:1', ratio: 2.35 / 1),
    _RatioOption(label: '2.1:1', shortTag: '2.1:1', ratio: 2.1 / 1),
    _RatioOption(label: '1:2', shortTag: '1:2', ratio: 1 / 2),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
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
    _StickerItem(id: 'fire', label: 'Fire', icon: Icons.local_fire_department, color: Colors.deepOrange),
    _StickerItem(id: 'crown', label: 'Crown', icon: Icons.workspace_premium, color: Colors.amber),
    _StickerItem(id: 'share', label: 'Share', icon: Icons.share, color: Colors.greenAccent),
    _StickerItem(id: 'rec', label: 'REC', icon: Icons.fiber_manual_record, color: Colors.redAccent),
    _StickerItem(id: 'eyes', label: 'Eyes', icon: Icons.visibility, color: Colors.lightBlueAccent),
    _StickerItem(id: 'love', label: 'Love', icon: Icons.favorite, color: Colors.pinkAccent),
    _StickerItem(id: 'cam', label: 'Cam', icon: Icons.photo_camera, color: Colors.purpleAccent),
    _StickerItem(id: 'time', label: 'Time', icon: Icons.schedule, color: Colors.cyanAccent),
    _StickerItem(id: 'star', label: 'Star', icon: Icons.star, color: Colors.yellowAccent),
    _StickerItem(id: 'bolt', label: 'Bolt', icon: Icons.bolt, color: Colors.orangeAccent),
    _StickerItem(id: 'mic', label: 'Mic', icon: Icons.mic, color: Colors.tealAccent),
    _StickerItem(id: 'zap', label: 'ZapCut', icon: Icons.verified, color: Colors.greenAccent),
  ];

  static const List<_ToolButtonSpec> _bottomTools = [
    _ToolButtonSpec(id: 'Precut', label: 'Precut', icon: Icons.cut),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Effect', label: 'Effect', icon: Icons.auto_awesome),
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note),
    _ToolButtonSpec(id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.text_fields),
  ];

  _RatioOption _selectedRatio = _allRatios.first;
  bool _fitMode = true;
  bool _showSafeZone = false;
  bool _isMuted = false;
  bool _isSaving = false;
  bool _recordMarked = false;

  bool _showOverlayText = false;
  Color _selectedTextColor = Colors.white;
  bool _textHasBackground = true;
  double _textFontSize = 18.0;
  Offset _textOffset = Offset.zero;

  int _selectedFilterIndex = 0;
  double _brightnessOffset = 0.0;
  bool _pulseEffectEnabled = false;

  String? _selectedAudioLabel;
  bool _isAudioPlaying = false;
  final Set<String> _addedStickers = {};

  String _activeTool = 'Precut';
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

  Future<void> _pickVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;

    await _controller?.dispose();
    final controller = VideoPlayerController.file(File(picked.path));
    await controller.initialize();

    final durationMs = controller.value.duration.inMilliseconds
        .clamp(1000, 600000)
        .toDouble();

    controller.setLooping(false);
    await controller.setVolume(_isMuted ? 0.0 : 1.0);
    await controller.play();

    controller.addListener(() {
      if (!mounted || _controller == null || !_controller!.value.isInitialized) {
        return;
      }
      final pos = _controller!.value.position.inMilliseconds.toDouble();
      final effectiveEnd = (_splitPointMs != null && _activeSegment == 1)
          ? _splitPointMs!.clamp(_trimStartMs + 200, _trimEndMs).toDouble()
          : _trimEndMs;
      final effectiveStart = (_splitPointMs != null && _activeSegment == 2)
          ? _splitPointMs!.clamp(_trimStartMs, _trimEndMs - 200).toDouble()
          : _trimStartMs;

      if (_controller!.value.isPlaying && pos >= effectiveEnd) {
        _controller!.seekTo(Duration(milliseconds: effectiveStart.round()));
      }
      setState(() {});
    });

    if (!mounted) return;
    setState(() {
      _selectedVideo = File(picked.path);
      _controller = controller;
      _isVideoSelectedOnCanvas = true;
      _totalDurationMs = durationMs;
      _trimStartMs = 0;
      _trimEndMs = durationMs;
      _splitPointMs = null;
      _activeSegment = 1;
      _showToolDrawer = false;
    });
  }

  void _deleteSelectedVideo() async {
    await _controller?.pause();
    await _controller?.dispose();
    if (!mounted) return;
    setState(() {
      _controller = null;
      _selectedVideo = null;
      _isVideoSelectedOnCanvas = false;
      _splitPointMs = null;
      _activeSegment = 1;
      _trimStartMs = 0;
      _trimEndMs = 15000;
      _showToolDrawer = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Clip delete ho gayi.')),
    );
  }

  Future<void> _setTrimStartToCurrent() async {
    if (_controller == null) return;
    final current = _controller!.value.position.inMilliseconds.toDouble();
    final nextStart = current
        .clamp(0.0, (_trimEndMs - 300).clamp(0.0, _totalDurationMs))
        .toDouble();
    setState(() => _trimStartMs = nextStart);
    await _controller!.seekTo(Duration(milliseconds: nextStart.round()));
  }

  Future<void> _setTrimEndToCurrent() async {
    if (_controller == null) return;
    final current = _controller!.value.position.inMilliseconds.toDouble();
    final nextEnd = current
        .clamp((_trimStartMs + 300).clamp(0.0, _totalDurationMs), _totalDurationMs)
        .toDouble();
    setState(() => _trimEndMs = nextEnd);
  }

  Future<void> _splitAtCurrentPosition() async {
    if (_controller == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle video clip chunein.')),
      );
      return;
    }
    final current = _controller!.value.position.inMilliseconds.toDouble();
    final minSplit = _trimStartMs + 250;
    final maxSplit = _trimEndMs - 250;
    if (maxSplit <= minSplit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Split ke liye clip thodi badi honi chahiye.')),
      );
      return;
    }
    final cutMs = current.clamp(minSplit, maxSplit).toDouble();
    setState(() {
      _splitPointMs = cutMs;
      _activeSegment = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Split ho gaya at ${_formatSec(cutMs)}!')),
    );
  }

  void _selectPresetTrack(String trackName) {
    setState(() {
      _selectedAudioLabel = trackName;
      _isAudioPlaying = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Track "$trackName" selected.')),
    );
  }

  Future<void> _toggleAudioPlayPause() async {
    if (_selectedAudioLabel == null) return;
    if (_isAudioPlaying) {
      await _audioPlayer.pause();
      setState(() => _isAudioPlaying = false);
    } else {
      setState(() => _isAudioPlaying = true);
    }
  }

  Future<void> _removeAudio() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _selectedAudioLabel = null;
      _isAudioPlaying = false;
    });
  }

  Future<void> _saveToGallery() async {
    if (_selectedVideo == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await Gal.putVideo(_selectedVideo!.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video gallery mein save ho gayi (No Watermark)!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save nahi ho paya: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _toggleMuteClip() async {
    final nextMute = !_isMuted;
    setState(() => _isMuted = nextMute);
    await _controller?.setVolume(nextMute ? 0.0 : 1.0);
    await _audioPlayer.setVolume(nextMute ? 0.0 : 1.0);
  }

  void _onBottomToolTap(String toolId) {
    if (toolId == 'Split') {
      _splitAtCurrentPosition();
      setState(() {
        _activeTool = toolId;
        _showToolDrawer = false;
      });
      return;
    }

    if (toolId == 'Delete') {
      if (_selectedVideo != null) {
        _deleteSelectedVideo();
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
      } else {
        _addedStickers.add(id);
      }
    });
  }

  Widget _applyColorAndAdjust(Widget child) {
    final base = _filters[_selectedFilterIndex].matrix ??
        const [
          1, 0, 0, 0, 0,
          0, 1, 0, 0, 0,
          0, 0, 1, 0, 0,
          0, 0, 0, 1, 0,
        ];

    final adjusted = List<double>.from(base);
    adjusted[4] = adjusted[4] + _brightnessOffset;
    adjusted[9] = adjusted[9] + _brightnessOffset;
    adjusted[14] = adjusted[14] + _brightnessOffset;

    Widget filtered = ColorFiltered(
      colorFilter: ColorFilter.matrix(adjusted),
      child: child,
    );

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

  Widget _buildActiveToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();

    Widget content;
    if (_activeTool == 'Precut') {
      final startVal = _trimStartMs
          .clamp(0.0, (_trimEndMs - 200).clamp(0.0, _totalDurationMs))
          .toDouble();
      final startMax =
          (_trimEndMs - 200).clamp(200.0, _totalDurationMs).toDouble();
      final endVal = _trimEndMs
          .clamp((_trimStartMs + 200).clamp(0.0, _totalDurationMs), _totalDurationMs)
          .toDouble();
      final endMin = (_trimStartMs + 200)
          .clamp(0.0, (_totalDurationMs - 200).clamp(200.0, _totalDurationMs))
          .toDouble();

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Precut: ${_formatSec(_trimStartMs)} → ${_formatSec(_trimEndMs)}',
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 22)),
                onPressed: _setTrimStartToCurrent,
                child: const Text('Set In', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 22)),
                onPressed: _setTrimEndToCurrent,
                child: const Text('Set Out', style: TextStyle(color: Colors.greenAccent, fontSize: 11)),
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
              const Text('In', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: startVal,
                  min: 0.0,
                  max: startMax,
                  activeColor: Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) async {
                    setState(() => _trimStartMs = v);
                    await _controller?.seekTo(Duration(milliseconds: v.round()));
                  },
                ),
              ),
              const Text('Out', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: endVal,
                  min: endMin,
                  max: _totalDurationMs,
                  activeColor: Colors.greenAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _trimEndMs = v),
                ),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Effect') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ...List.generate(_filters.length, (i) {
                        final f = _filters[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(f.name, style: const TextStyle(fontSize: 11)),
                            selected: _selectedFilterIndex == i,
                            onSelected: (_) => setState(() => _selectedFilterIndex = i),
                          ),
                        );
                      }),
                      FilterChip(
                        label: const Text('Glow', style: TextStyle(fontSize: 11)),
                        selected: _pulseEffectEnabled,
                        onSelected: (v) => setState(() => _pulseEffectEnabled = v),
                      ),
                    ],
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
              const Text('Light', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _brightnessOffset,
                  min: -35,
                  max: 35,
                  activeColor: Colors.amber,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _brightnessOffset = v),
                ),
              ),
              Text(_brightnessOffset.round().toString(), style: const TextStyle(color: Colors.amber, fontSize: 11)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Canvas') {
      content = Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _allRatios.map((r) {
                  final sel = _selectedRatio.label == r.label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(r.label, style: const TextStyle(fontSize: 11)),
                      selected: sel,
                      onSelected: (_) => setState(() {
                        _selectedRatio = r;
                        _fitMode = true;
                      }),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Safe Zone',
            onPressed: () => setState(() => _showSafeZone = !_showSafeZone),
            icon: Icon(
              Icons.grid_on,
              color: _showSafeZone ? Colors.amber : Colors.white38,
              size: 18,
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      );
    } else if (_activeTool == 'Audio') {
      const tracks = [
        'Lo-Fi Reel Beat',
        'Desi Energetic',
        'Emotional Kahani',
        'Upbeat Vlog Vibe',
      ];
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _selectedAudioLabel == null
                      ? 'Music track chunein:'
                      : '♪ $_selectedAudioLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.amber, fontSize: 12),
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
                const SizedBox(width: 8),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _removeAudio,
                  icon: const Icon(Icons.close, color: Colors.white70, size: 16),
                ),
                const SizedBox(width: 8),
              ],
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
              children: tracks.map((tr) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(tr, style: const TextStyle(fontSize: 11)),
                    selected: _selectedAudioLabel == tr,
                    onSelected: (_) => _selectPresetTrack(tr),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _recordMarked ? 'Voiceover marker ON' : 'Voiceover marker',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
              InkWell(
                onTap: () => setState(() => _recordMarked = !_recordMarked),
                child: Text(
                  _recordMarked ? 'Unmark VO' : 'Mark VO',
                  style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Sticker') {
      content = Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _stickersList.length,
                itemBuilder: (ctx, idx) {
                  final st = _stickersList[idx];
                  final active = _addedStickers.contains(st.id);
                  return GestureDetector(
                    onTap: () => _toggleSticker(st.id),
                    child: Container(
                      width: 56,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: active ? Colors.amber.withValues(alpha: 0.2) : const Color(0xFF0E1015),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: active ? Colors.amber : Colors.white12),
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
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF171A22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: content,
    );
  }

  Widget _buildInShotTimelineRow() {
    final hasVideo = _controller != null && _controller!.value.isInitialized;
    final currentMs = hasVideo
        ? _controller!.value.position.inMilliseconds
            .toDouble()
            .clamp(0.0, _totalDurationMs)
            .toDouble()
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF11141B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Red '+' button
              GestureDetector(
                onTap: _pickVideo,
                child: Container(
                  width: 38,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 6),
              // Mute Clip button (InShot style)
              GestureDetector(
                onTap: hasVideo ? _toggleMuteClip : null,
                child: Container(
                  width: 48,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _isMuted
                        ? Colors.amber.withValues(alpha: 0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isMuted ? Icons.volume_off : Icons.volume_up,
                        color: _isMuted ? Colors.amber : Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isMuted ? 'Muted' : 'Mute Clip',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _isMuted ? Colors.amber : Colors.white70,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Clip Track Strip
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (hasVideo) setState(() => _isVideoSelectedOnCanvas = true);
                  },
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: hasVideo ? const Color(0xFF1E2330) : const Color(0xFF181B24),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (hasVideo && _isVideoSelectedOnCanvas)
                            ? Colors.white
                            : Colors.white12,
                        width: 1.5,
                      ),
                    ),
                    child: hasVideo
                        ? Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _splitPointMs == null
                                      ? 'Clip ${_formatSec(_trimStartMs)} - ${_formatSec(_trimEndMs)}'
                                      : 'P1 (${_formatSec(_splitPointMs!)}) | P2 (${_formatSec(_trimEndMs)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ),
                              if (_splitPointMs != null) ...[
                                InkWell(
                                  onTap: () async {
                                    setState(() => _activeSegment = 1);
                                    await _controller?.seekTo(Duration(milliseconds: _trimStartMs.round()));
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    margin: const EdgeInsets.only(right: 4),
                                    decoration: BoxDecoration(
                                      color: _activeSegment == 1 ? Colors.amber : Colors.white12,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '1',
                                      style: TextStyle(
                                        color: _activeSegment == 1 ? Colors.black : Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {
                                    setState(() => _activeSegment = 2);
                                    await _controller?.seekTo(Duration(milliseconds: _splitPointMs!.round()));
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _activeSegment == 2 ? Colors.amber : Colors.white12,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '2',
                                      style: TextStyle(
                                        color: _activeSegment == 2 ? Colors.black : Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          )
                        : const Center(
                            child: Text(
                              'Shorts / Video lagane ke liye + dabayein',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.white54, fontSize: 11),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            ),
            child: Slider(
              value: currentMs,
              min: 0.0,
              max: _totalDurationMs,
              activeColor: Colors.white,
              inactiveColor: Colors.white24,
              onChanged: hasVideo
                  ? (val) async {
                      await _controller?.seekTo(Duration(milliseconds: val.round()));
                    }
                  : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('00:00', style: TextStyle(color: Colors.white54, fontSize: 10)),
              Text(
                _formatClock(currentMs),
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatClock(hasVideo ? _totalDurationMs : 0),
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textInputController.dispose();
    _audioPlayer.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = _controller != null && _controller!.value.isInitialized;
    final activeAspect = _fitMode
        ? _selectedRatio.ratio
        : (hasVideo ? _controller!.value.aspectRatio : _selectedRatio.ratio);

    final activeStickerItems =
        _stickersList.where((s) => _addedStickers.contains(s.id)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0E1015),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1015),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text('ZapCut', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.greenAccent),
              ),
              child: const Text(
                'No Watermark',
                style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: (_selectedVideo != null && !_isSaving)
                    ? Colors.amber
                    : Colors.white12,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: (_selectedVideo != null && !_isSaving) ? _saveToGallery : null,
              icon: _isSaving
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_alt, size: 16),
              label: Text(
                _isSaving ? 'Saving' : 'Export',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
        child: Column(
          children: [
            // Upar Bada & Clean Video Preview
            Expanded(
              flex: _expandPreview ? 8 : 6,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: activeAspect.clamp(0.45, 2.2).toDouble(),
                    child: GestureDetector(
                      onTap: () {
                        if (hasVideo) setState(() => _isVideoSelectedOnCanvas = true);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: hasVideo
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _applyColorAndAdjust(
                                      FittedBox(
                                        fit: _fitMode ? BoxFit.contain : BoxFit.cover,
                                        child: SizedBox(
                                          width: _controller!.value.size.width,
                                          height: _controller!.value.size.height,
                                          child: VideoPlayer(_controller!),
                                        ),
                                      ),
                                    ),
                                    if (_showSafeZone && _selectedRatio.shortTag == '9:16')
                                      IgnorePointer(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 34),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    if (activeStickerItems.isNotEmpty)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: activeStickerItems.map((st) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.72),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: st.color),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(st.icon, color: st.color, size: 13),
                                                  const SizedBox(width: 2),
                                                  Text(st.label, style: const TextStyle(color: Colors.white, fontSize: 10)),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    if (_showOverlayText && _textInputController.text.trim().isNotEmpty)
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Transform.translate(
                                          offset: _textOffset,
                                          child: GestureDetector(
                                            onPanUpdate: (d) => setState(() => _textOffset += d.delta),
                                            child: Container(
                                              margin: const EdgeInsets.only(bottom: 36),
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _textHasBackground
                                                    ? (_selectedTextColor == Colors.black
                                                        ? Colors.white.withValues(alpha: 0.85)
                                                        : Colors.black.withValues(alpha: 0.65))
                                                    : Colors.transparent,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                _textInputController.text.trim(),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: _selectedTextColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: _textFontSize,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.video_library_outlined, color: Colors.amber, size: 42),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Shorts / Video chunein',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber,
                                      foregroundColor: Colors.black,
                                    ),
                                    onPressed: _pickVideo,
                                    icon: const Icon(Icons.add_circle_outline, size: 18),
                                    label: const Text('Pick Video', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Video ke neeche Play / Undo / Expand row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Reset Trim / Split',
                  onPressed: hasVideo
                      ? () => setState(() {
                            _trimStartMs = 0;
                            _trimEndMs = _totalDurationMs;
                            _splitPointMs = null;
                            _activeSegment = 1;
                          })
                      : null,
                  icon: const Icon(Icons.undo, color: Colors.white70, size: 20),
                ),
                IconButton(
                  iconSize: 32,
                  color: Colors.white,
                  onPressed: hasVideo
                      ? () {
                          setState(() {
                            _controller!.value.isPlaying
                                ? _controller!.pause()
                                : _controller!.play();
                          });
                        }
                      : _pickVideo,
                  icon: Icon(
                    (hasVideo && _controller!.value.isPlaying)
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                ),
                IconButton(
                  tooltip: 'Bigger Preview',
                  onPressed: () => setState(() => _expandPreview = !_expandPreview),
                  icon: Icon(
                    _expandPreview ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white70,
                    size: 22,
                  ),
                ),
              ],
            ),

            // Jab koi tool khula ho tabhi uska drawer dikhega
            _buildActiveToolDrawer(),

            // Neeche Clean Tools Bar
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _bottomTools.map((tool) {
                    final selected = _activeTool == tool.id && _showToolDrawer;
                    final color = tool.accentColor ??
                        (selected ? Colors.amber : Colors.white70);
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _onBottomToolTap(tool.id),
                      child: Container(
                        width: 62,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(tool.icon, size: 20, color: color),
                            const SizedBox(height: 3),
                            Text(
                              tool.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Sabse neeche '+' | 'Mute Clip' | Clip Strip + Time Scale
            _buildInShotTimelineRow(),
          ],
        ),
      ),
    );
  }
}
