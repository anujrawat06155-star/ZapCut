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

class _ExploreClipItem {
  final String id;
  final String title;
  final String category; // Clips, Festival, Background, Social, ZapCut, Picture
  final String subTag;
  final String mediaType; // 'video' | 'photo'
  final String durationLabel;
  final String? previewUrl;
  final String? remoteUrl;
  final List<Color> gradientColors;

  const _ExploreClipItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subTag,
    required this.mediaType,
    required this.durationLabel,
    this.previewUrl,
    this.remoteUrl,
    required this.gradientColors,
  });
}

class _ZapCutExploreCatalog {
  static const List<String> categories = [
    'Clips',
    'Festival',
    'Background',
    'Social',
    'ZapCut',
    'Picture',
  ];

  static const List<String> clipLanguages = [
    'All',
    'Hindi',
    'Bhojpuri',
    'Punjabi',
    'English',
    'Bengali',
  ];

  static const List<String> festivalNames = [
    'All',
    'Diwali',
    'Holi',
    'Raksha Bandhan',
    'Janmashtami',
    'Ram Navami',
    'Mahashivratri',
    'Garba',
    'Durga Puja',
    'Dussehra',
    'Ganesh Chaturthi',
    'Hanuman Jayanti',
    'Makar Sankranti',
    'Karwa Chauth',
    'Nag Panchami',
    'Chhath Puja',
    'Bhai Dooj',
    'Eid',
    'Ramzan',
    'Guru Nanak Jayanti',
    'Guru Gobind Singh Jayanti',
    'Christmas',
    'Good Friday',
    'Mahavir Jayanti',
    'Buddh Purnima',
    'Parsi Navroz',
  ];

  static const List<String> animalTypes = [
    'All',
    'Lion',
    'Elephant',
    'Tiger',
    'Dog',
    'Cat',
    'Horse',
    'Peacock',
    'Dolphin',
    'Owl',
    'Deer',
  ];

  static const List<List<Color>> _palettes = [
    [Color(0xFFFFC700), Color(0xFFFF5E00)],
    [Color(0xFFFF2E7E), Color(0xFFFF9E00)],
    [Color(0xFF00E5FF), Color(0xFF7B2CBF)],
    [Color(0xFF00FF87), Color(0xFF60EFFF)],
    [Color(0xFFFF007F), Color(0xFFFFD600)],
    [Color(0xFF38BDF8), Color(0xFF818CF8)],
    [Color(0xFF22C55E), Color(0xFF0F172A)],
    [Color(0xFFF43F5E), Color(0xFFFBBF24)],
  ];

  static final List<_ExploreClipItem> items = _buildCatalog();

  // Apne CDN/GitHub/Firebase direct poster URLs yahan set kar sakte ho
  static String _buildPreviewUrl(String seed, String mediaType) {
    return '';
  }

  // Apne short MP4 preview clip URLs yahan set kar sakte ho
  static String _buildRemoteUrl(String seed, String mediaType) {
    return '';
  }

  static List<_ExploreClipItem> _buildCatalog() {
    final List<_ExploreClipItem> list = [];

    for (int i = 0; i < 1000; i++) {
      final String lang;
      if (i < 450) {
        lang = 'Hindi';
      } else if (i < 620) {
        lang = 'Bhojpuri';
      } else if (i < 770) {
        lang = 'Punjabi';
      } else if (i < 895) {
        lang = 'English';
      } else {
        lang = 'Bengali';
      }
      final sec = 2 + (i % 7);
      final id = 'clp_$i';
      final seed = 'zc_${lang}_${i % 45}';
      list.add(
        _ExploreClipItem(
          id: id,
          title: '$lang Comedy Cut #${i + 1}',
          category: 'Clips',
          subTag: lang,
          mediaType: 'video',
          durationLabel: '0:0$sec',
          previewUrl: _buildPreviewUrl(seed, 'video'),
          remoteUrl: _buildRemoteUrl(seed, 'video'),
          gradientColors: _palettes[i % _palettes.length],
        ),
      );
    }

    final festList = festivalNames.where((f) => f != 'All').toList();
    for (int i = 0; i < festList.length * 12; i++) {
      final fest = festList[i % festList.length];
      final isPhoto = i % 3 == 0;
      final mediaType = isPhoto ? 'photo' : 'video';
      final seed = 'fst_${fest}_$i';
      list.add(
        _ExploreClipItem(
          id: 'fst_$i',
          title:
              '$fest ${isPhoto ? 'Poster' : 'Reel Clip'} #${(i ~/ festList.length) + 1}',
          category: 'Festival',
          subTag: fest,
          mediaType: mediaType,
          durationLabel: isPhoto ? 'PHOTO' : '0:0${4 + (i % 5)}',
          previewUrl: _buildPreviewUrl(seed, mediaType),
          remoteUrl: isPhoto ? null : _buildRemoteUrl(seed, mediaType),
          gradientColors: _palettes[(i + 2) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 500; i++) {
      final isPhoto = i % 4 == 0;
      final mediaType = isPhoto ? 'photo' : 'video';
      final seed = 'bg_${i % 60}';
      list.add(
        _ExploreClipItem(
          id: 'bg_$i',
          title: 'Design BG #${i + 1}',
          category: 'Background',
          subTag: 'BG ${(i % 25) + 1}',
          mediaType: mediaType,
          durationLabel: isPhoto ? 'PHOTO' : '0:0${5 + (i % 5)}',
          previewUrl: _buildPreviewUrl(seed, mediaType),
          remoteUrl: isPhoto ? null : _buildRemoteUrl(seed, mediaType),
          gradientColors: _palettes[(i + 3) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 500; i++) {
      final seed = 'soc_${i % 50}';
      list.add(
        _ExploreClipItem(
          id: 'soc_$i',
          title: 'Social Hook #${i + 1}',
          category: 'Social',
          subTag: i % 2 == 0 ? 'Reels' : 'Shorts',
          mediaType: 'video',
          durationLabel: '0:0${3 + (i % 5)}',
          previewUrl: _buildPreviewUrl(seed, 'video'),
          remoteUrl: _buildRemoteUrl(seed, 'video'),
          gradientColors: _palettes[(i + 5) % _palettes.length],
        ),
      );
    }

    final animals = animalTypes.where((a) => a != 'All').toList();
    for (int i = 0; i < 500; i++) {
      final animal = animals[i % animals.length];
      final isPhoto = i % 2 == 1;
      final mediaType = isPhoto ? 'photo' : 'video';
      final seed = 'ani_${animal}_${i % 30}';
      list.add(
        _ExploreClipItem(
          id: 'zc_$i',
          title: '$animal ${isPhoto ? 'Image' : 'Clip'} #${i + 1}',
          category: 'ZapCut',
          subTag: animal,
          mediaType: mediaType,
          durationLabel: isPhoto ? 'IMG' : '0:0${4 + (i % 6)}',
          previewUrl: _buildPreviewUrl(seed, mediaType),
          remoteUrl: isPhoto ? null : _buildRemoteUrl(seed, mediaType),
          gradientColors: _palettes[(i + 6) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 120; i++) {
      final seed = 'pic_${i % 40}';
      list.add(
        _ExploreClipItem(
          id: 'pic_$i',
          title: 'Frame Art #${i + 1}',
          category: 'Picture',
          subTag: 'Frame',
          mediaType: 'photo',
          durationLabel: 'PHOTO',
          previewUrl: _buildPreviewUrl(seed, 'photo'),
          gradientColors: _palettes[(i + 1) % _palettes.length],
        ),
      );
    }

    return list;
  }
}

class _ExplorePosterArtwork extends StatelessWidget {
  final _ExploreClipItem item;

  const _ExplorePosterArtwork({required this.item});

  @override
  Widget build(BuildContext context) {
    final c1 = item.gradientColors.first;
    final c2 = item.gradientColors.last;
    final seed = item.id.hashCode.abs();

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c1, c2, const Color(0xFF0B0D18)],
              stops: const [0.0, 0.58, 1.0],
            ),
          ),
        ),
        CustomPaint(
          painter: _PosterPatternPainter(
            seed: seed,
            accent: c1,
            secondary: c2,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.12),
                Colors.black.withValues(alpha: 0.65),
              ],
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white54, width: 1.4),
                ),
                child: Icon(
                  item.mediaType == 'photo'
                      ? Icons.auto_awesome_mosaic_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  item.subTag.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PosterPatternPainter extends CustomPainter {
  final int seed;
  final Color accent;
  final Color secondary;

  const _PosterPatternPainter({
    required this.seed,
    required this.accent,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final p2 = Paint()
      ..color = secondary.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final cx = size.width * (0.25 + ((seed % 50) / 100.0));
    final cy = size.height * (0.25 + (((seed ~/ 7) % 45) / 100.0));

    canvas.drawCircle(Offset(cx, cy), size.shortestSide * 0.42, p2);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.22),
      size.shortestSide * 0.28,
      p1,
    );

    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * (0.45 + ((seed % 20) / 100.0)),
        size.width,
        size.height * 0.82,
      );
    canvas.drawPath(path, p1);
  }

  @override
  bool shouldRepaint(covariant _PosterPatternPainter oldDelegate) {
    return oldDelegate.seed != seed || oldDelegate.accent != accent;
  }
}

class _ClipPreviewModal extends StatefulWidget {
  final _ExploreClipItem item;
  final File? initialFile;
  final Future<File> Function(_ExploreClipItem item) ensureFile;
  final VoidCallback onAddToTimeline;

  const _ClipPreviewModal({
    required this.item,
    required this.initialFile,
    required this.ensureFile,
    required this.onAddToTimeline,
  });

  @override
  State<_ClipPreviewModal> createState() => _ClipPreviewModalState();
}

class _ClipPreviewModalState extends State<_ClipPreviewModal> {
  VideoPlayerController? _ctrl;
  File? _mediaFile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_initMedia());
  }

  Future<void> _initMedia() async {
    try {
      final file = widget.initialFile ?? await widget.ensureFile(widget.item);
      if (!mounted) return;
      _mediaFile = file;

      if (widget.item.mediaType == 'video') {
        final ctrl = (widget.item.remoteUrl != null &&
                widget.item.remoteUrl!.isNotEmpty)
            ? VideoPlayerController.networkUrl(Uri.parse(widget.item.remoteUrl!))
            : VideoPlayerController.file(file);
        await ctrl.initialize();
        await ctrl.setLooping(true);
        await ctrl.setVolume(0);
        await ctrl.play();
        if (!mounted) {
          await ctrl.dispose();
          return;
        }
        _ctrl = ctrl;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    unawaited(_ctrl?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        title: Text(item.title, style: const TextStyle(fontSize: 15)),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _loading
                  ? const CircularProgressIndicator(color: Color(0xFFFFC700))
                  : (_ctrl != null && _ctrl!.value.isInitialized)
                      ? AspectRatio(
                          aspectRatio: _ctrl!.value.aspectRatio > 0
                              ? _ctrl!.value.aspectRatio
                              : 9 / 16,
                          child: VideoPlayer(_ctrl!),
                        )
                      : (_mediaFile != null && _mediaFile!.existsSync())
                          ? Image.file(_mediaFile!, fit: BoxFit.contain)
                          : _ExplorePosterArtwork(item: item),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC700),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onAddToTimeline();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Add to Timeline',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreVideoCard extends StatefulWidget {
  final _ExploreClipItem item;
  final bool isSelected;
  final bool isDownloaded;
  final bool isBusy;
  final bool isPreviewActive;
  final File? cachedFile;
  final VoidCallback onRequestPreview;
  final VoidCallback onOpenPreviewModal;
  final VoidCallback onSelectToggle;
  final VoidCallback onOpenEdit;

  const _ExploreVideoCard({
    required this.item,
    required this.isSelected,
    required this.isDownloaded,
    required this.isBusy,
    required this.isPreviewActive,
    required this.cachedFile,
    required this.onRequestPreview,
    required this.onOpenPreviewModal,
    required this.onSelectToggle,
    required this.onOpenEdit,
  });

  @override
  State<_ExploreVideoCard> createState() => _ExploreVideoCardState();
}

class _ExploreVideoCardState extends State<_ExploreVideoCard> {
  VideoPlayerController? _miniCtrl;
  bool _ready = false;

  @override
  void didUpdateWidget(covariant _ExploreVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPreviewActive && !oldWidget.isPreviewActive) {
      unawaited(_startMiniPreview());
    } else if (!widget.isPreviewActive && oldWidget.isPreviewActive) {
      unawaited(_stopMiniPreview());
    }
  }

  Future<void> _startMiniPreview() async {
    final item = widget.item;
    if (item.mediaType != 'video') return;

    try {
      final ctrl = (item.remoteUrl != null && item.remoteUrl!.isNotEmpty)
          ? VideoPlayerController.networkUrl(Uri.parse(item.remoteUrl!))
          : (widget.cachedFile != null && widget.cachedFile!.existsSync()
              ? VideoPlayerController.file(widget.cachedFile!)
              : null);
      if (ctrl == null) return;

      _miniCtrl = ctrl;
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.setVolume(0);
      await ctrl.play();
      if (mounted && widget.isPreviewActive) {
        setState(() => _ready = true);
      } else {
        await ctrl.dispose();
        _miniCtrl = null;
      }
    } catch (_) {
      _ready = false;
    }
  }

  Future<void> _stopMiniPreview() async {
    final old = _miniCtrl;
    _miniCtrl = null;
    if (mounted) setState(() => _ready = false);
    await old?.pause();
    await old?.dispose();
  }

  @override
  void dispose() {
    final old = _miniCtrl;
    _miniCtrl = null;
    unawaited(old?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const zapYellow = Color(0xFFFFC700);
    final item = widget.item;
    final canPreviewVideo = item.mediaType == 'video' &&
        ((item.remoteUrl != null && item.remoteUrl!.isNotEmpty) ||
            (widget.cachedFile != null && widget.cachedFile!.existsSync()));
    final showLiveVideo = widget.isPreviewActive &&
        _ready &&
        _miniCtrl != null &&
        _miniCtrl!.value.isInitialized;

    return GestureDetector(
      onTap: widget.onOpenPreviewModal,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isSelected
                ? const Color(0xFF22C55E)
                : Colors.white.withValues(alpha: 0.16),
            width: widget.isSelected ? 2.2 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (showLiveVideo)
                    FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _miniCtrl!.value.size.width > 0
                            ? _miniCtrl!.value.size.width
                            : 720,
                        height: _miniCtrl!.value.size.height > 0
                            ? _miniCtrl!.value.size.height
                            : 1280,
                        child: VideoPlayer(_miniCtrl!),
                      ),
                    )
                  else ...[
                    _ExplorePosterArtwork(item: item),
                    if (item.previewUrl != null && item.previewUrl!.isNotEmpty)
                      Image.network(
                        item.previewUrl!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                  ],
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.subTag,
                        style: const TextStyle(
                          color: zapYellow,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.durationLabel,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 9.5),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: widget.onSelectToggle,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: widget.isSelected
                                  ? const Color(0xFF22C55E)
                                  : Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white70, width: 1),
                            ),
                            child: Icon(
                              widget.isSelected
                                  ? Icons.check
                                  : Icons.add,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canPreviewVideo)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: InkWell(
                        onTap: widget.onRequestPreview,
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            widget.isPreviewActive
                                ? Icons.pause
                                : Icons.play_arrow,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            widget.isDownloaded ? Colors.green : zapYellow,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                      ),
                      onPressed: widget.isBusy ? null : widget.onOpenEdit,
                      icon: widget.isBusy
                          ? const SizedBox(
                              width: 13,
                              height: 13,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              item.mediaType == 'photo'
                                  ? Icons.photo
                                  : (widget.isDownloaded
                                      ? Icons.edit
                                      : Icons.download),
                              size: 14,
                            ),
                      label: Text(
                        item.mediaType == 'photo'
                            ? 'Edit Photo'
                            : (widget.isDownloaded ? 'Edit' : 'Download & Edit'),
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w800),
                      ),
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
}

class _ZapCutMediaTabsSheet extends StatefulWidget {
  final String initialTab;
  final Widget logoWidget;
  final Future<File?> Function() onPickVideoFallback;
  final Future<File?> Function() onPickPhotoFallback;
  final Future<void> Function(File file) onAddVideoToTimeline;
  final Future<void> Function(File file) onOpenPhotoEditor;

  const _ZapCutMediaTabsSheet({
    required this.initialTab,
    required this.logoWidget,
    required this.onPickVideoFallback,
    required this.onPickPhotoFallback,
    required this.onAddVideoToTimeline,
    required this.onOpenPhotoEditor,
  });

  @override
  State<_ZapCutMediaTabsSheet> createState() => _ZapCutMediaTabsSheetState();
}

class _ZapCutMediaTabsSheetState extends State<_ZapCutMediaTabsSheet> {
  String _section = 'MY_VAULT';
  late String _mediaFilter;
  String _selectedCategory = 'Clips';
  String _selectedSubFilter = 'All';
  String _searchQuery = '';
  final Set<String> _downloadedIds = {};
  final Map<String, File> _downloadedFiles = {};
  final Set<String> _selectedIds = {};
  String? _downloadingId;
  String? _activePreviewId;
  bool _isApplyingSelection = false;

  @override
  void initState() {
    super.initState();
    _mediaFilter = widget.initialTab;
  }

  List<String> _subFiltersForCategory(String category) {
    if (category == 'Clips') return _ZapCutExploreCatalog.clipLanguages;
    if (category == 'Festival') return _ZapCutExploreCatalog.festivalNames;
    if (category == 'ZapCut') return _ZapCutExploreCatalog.animalTypes;
    return const [];
  }

  Future<void> _openDirectGalleryByFilter(
    BuildContext context,
    String filter,
  ) async {
    if (filter == 'PHOTO') {
      final f = await widget.onPickPhotoFallback();
      if (f != null && context.mounted) {
        Navigator.pop(context);
        await widget.onOpenPhotoEditor(f);
      }
      return;
    }

    final f = await widget.onPickVideoFallback();
    if (f != null && context.mounted) {
      Navigator.pop(context);
      await widget.onAddVideoToTimeline(f);
    }
  }

  Future<File> _renderPosterImageFile(_ExploreClipItem item) async {
    final dir = await getTemporaryDirectory();
    final outFile = File('${dir.path}/zapcut_poster_${item.id}.png');
    if (await outFile.exists() && await outFile.length() > 0) {
      return outFile;
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 720, 900));

    final rect = const Rect.fromLTWH(0, 0, 720, 900);
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(720, 900),
        [
          item.gradientColors.first,
          item.gradientColors.last,
          const Color(0xFF0B0D18),
        ],
        [0.0, 0.55, 1.0],
      );
    canvas.drawRect(rect, bgPaint);

    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(const Offset(360, 420), 170, ringPaint);
    canvas.drawCircle(const Offset(580, 180), 95, ringPaint);

    final tagPainter = TextPainter(
      text: TextSpan(
        text: item.subTag.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 54,
          fontWeight: FontWeight.w900,
          letterSpacing: 3,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 640);
    tagPainter.paint(
      canvas,
      Offset((720 - tagPainter.width) / 2, 390),
    );

    final titlePainter = TextPainter(
      text: TextSpan(
        text: item.title,
        style: const TextStyle(
          color: Color(0xFFFFC700),
          fontSize: 34,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 640);
    titlePainter.paint(
      canvas,
      Offset((720 - titlePainter.width) / 2, 650),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(720, 900);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('Poster bytes generate nahi hue');
    }
    await outFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return outFile;
  }

  Future<File> _downloadOrCreateEditableMedia(_ExploreClipItem item) async {
    final cached = _downloadedFiles[item.id];
    if (cached != null && cached.existsSync() && await cached.length() > 0) {
      return cached;
    }

    setState(() => _downloadingId = item.id);
    try {
      final posterFile = await _renderPosterImageFile(item);
      if (item.mediaType == 'photo') {
        _downloadedFiles[item.id] = posterFile;
        _downloadedIds.add(item.id);
        return posterFile;
      }

      final dir = await getTemporaryDirectory();
      final outFile = File('${dir.path}/zapcut_exp_${item.id}.mp4');
      final cmd =
          '-y -loop 1 -i "${posterFile.path}" -f lavfi -i sine=frequency=520:duration=5 -t 5 -vf "scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p" -c:v libx264 -preset ultrafast -c:a aac -shortest "${outFile.path}"';

      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc) &&
          outFile.existsSync() &&
          await outFile.length() > 0) {
        _downloadedFiles[item.id] = outFile;
        _downloadedIds.add(item.id);
        return outFile;
      }

      _downloadedFiles[item.id] = posterFile;
      _downloadedIds.add(item.id);
      return posterFile;
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _openSingleItem(BuildContext context, _ExploreClipItem item) async {
    if (_downloadingId != null || _isApplyingSelection) return;
    setState(() => _activePreviewId = null);
    try {
      final file = await _downloadOrCreateEditableMedia(item);
      if (!context.mounted) return;
      Navigator.pop(context);
      if (item.mediaType == 'photo') {
        await widget.onOpenPhotoEditor(file);
      } else {
        await widget.onAddVideoToTimeline(file);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Open error: $e')),
      );
    }
  }

  Future<void> _applySelectedTray(
    BuildContext context,
    List<_ExploreClipItem> catalog,
  ) async {
    if (_selectedIds.isEmpty || _isApplyingSelection) return;
    setState(() {
      _isApplyingSelection = true;
      _activePreviewId = null;
    });
    try {
      final chosen = catalog
          .where((item) => _selectedIds.contains(item.id))
          .toList(growable: false);
      if (chosen.isEmpty) return;

      if (chosen.length == 1 && chosen.first.mediaType == 'photo') {
        final file = await _downloadOrCreateEditableMedia(chosen.first);
        if (!context.mounted) return;
        Navigator.pop(context);
        await widget.onOpenPhotoEditor(file);
        return;
      }

      final files = <File>[];
      for (final item in chosen) {
        final f = await _downloadOrCreateEditableMedia(item);
        files.add(f);
      }
      if (!context.mounted) return;
      Navigator.pop(context);
      for (final f in files) {
        await widget.onAddVideoToTimeline(f);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selection error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isApplyingSelection = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const zapYellow = Color(0xFFFFC700);
    final subFilters = _subFiltersForCategory(_selectedCategory);
    final q = _searchQuery.trim().toLowerCase();
    final exploreList = _ZapCutExploreCatalog.items.where((item) {
      if (item.category != _selectedCategory) return false;
      if (subFilters.isNotEmpty &&
          _selectedSubFilter != 'All' &&
          item.subTag != _selectedSubFilter) {
        return false;
      }
      if (q.isNotEmpty &&
          !item.title.toLowerCase().contains(q) &&
          !item.subTag.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D18),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF281A44),
              Color(0xFF11172A),
              Color(0xFF241A0C),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
                child: Row(
                  children: [
                    _SectionPill(
                      label: 'MY VAULT',
                      active: _section == 'MY_VAULT',
                      onTap: () => setState(() {
                        _section = 'MY_VAULT';
                        _activePreviewId = null;
                      }),
                    ),
                    const Spacer(),
                    _SectionPill(
                      label: 'EXPLORE',
                      active: _section == 'EXPLORE',
                      onTap: () => setState(() => _section = 'EXPLORE'),
                    ),
                    const SizedBox(width: 28),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              if (_section == 'MY_VAULT') ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: ['VIDEO', 'PHOTO', 'ALL'].map((tab) {
                      final active = _mediaFilter == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(
                            tab,
                            style: TextStyle(
                              color: active ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          selected: active,
                          selectedColor: zapYellow,
                          backgroundColor: const Color(0xFF24232C),
                          onSelected: (_) async {
                            setState(() => _mediaFilter = tab);
                            if (tab == 'ALL') {
                              final choice = await showModalBottomSheet<String>(
                                context: context,
                                backgroundColor: const Color(0xFF1C1B22),
                                builder: (bCtx) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.videocam,
                                            color: zapYellow),
                                        title: const Text(
                                            'Pick Video (All Media)',
                                            style:
                                                TextStyle(color: Colors.white)),
                                        onTap: () =>
                                            Navigator.pop(bCtx, 'VIDEO'),
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.photo,
                                            color: Color(0xFF38BDF8)),
                                        title: const Text(
                                            'Pick Photo (All Media)',
                                            style:
                                                TextStyle(color: Colors.white)),
                                        onTap: () =>
                                            Navigator.pop(bCtx, 'PHOTO'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              if (choice != null && context.mounted) {
                                await _openDirectGalleryByFilter(
                                    context, choice);
                              }
                            } else {
                              await _openDirectGalleryByFilter(context, tab);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'VIDEO, PHOTO ya ALL tap karke turant gallery kholein',
                      style: TextStyle(color: Colors.white54, fontSize: 12.5),
                    ),
                  ),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: TextField(
                    style: const TextStyle(color: Colors.white, fontSize: 12.5),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search clips, festival, animal...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.white70, size: 18),
                      filled: true,
                      fillColor: const Color(0xFF1A1D26),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: _ZapCutExploreCatalog.categories.map((cat) {
                      final sel = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat, style: const TextStyle(fontSize: 12)),
                          selected: sel,
                          selectedColor: zapYellow,
                          backgroundColor: const Color(0xFF24232C),
                          labelStyle: TextStyle(
                            color: sel ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                          onSelected: (_) => setState(() {
                            _selectedCategory = cat;
                            _selectedSubFilter = 'All';
                            _activePreviewId = null;
                          }),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                if (subFilters.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: subFilters.map((sub) {
                        final sel = _selectedSubFilter == sub;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(sub,
                                style: const TextStyle(fontSize: 11)),
                            selected: sel,
                            selectedColor: const Color(0xFF38BDF8),
                            backgroundColor: const Color(0xFF1A1D26),
                            labelStyle: TextStyle(
                              color: sel ? Colors.black : Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) => setState(() {
                              _selectedSubFilter = sub;
                              _activePreviewId = null;
                            }),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(
                    children: [
                      Text(
                        '${exploreList.length} items available',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 11),
                      ),
                      const Spacer(),
                      if (_selectedIds.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedIds.clear()),
                          child: const Text(
                            'Clear',
                            style: TextStyle(color: Colors.amber, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: exploreList.length,
                    itemBuilder: (ctx, i) {
                      final item = exploreList[i];
                      final isDownloaded = _downloadedIds.contains(item.id);
                      final isSelected = _selectedIds.contains(item.id);
                      final isBusy = _downloadingId == item.id;
                      final isPreviewActive = _activePreviewId == item.id;

                      return _ExploreVideoCard(
                        item: item,
                        isSelected: isSelected,
                        isDownloaded: isDownloaded,
                        isBusy: isBusy,
                        isPreviewActive: isPreviewActive,
                        cachedFile: _downloadedFiles[item.id],
                        onRequestPreview: () {
                          setState(() {
                            _activePreviewId =
                                isPreviewActive ? null : item.id;
                          });
                        },
                        onOpenPreviewModal: () {
                          setState(() => _activePreviewId = null);
                          unawaited(
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => _ClipPreviewModal(
                                  item: item,
                                  initialFile: _downloadedFiles[item.id],
                                  ensureFile: _downloadOrCreateEditableMedia,
                                  onAddToTimeline: () => unawaited(
                                      _openSingleItem(context, item)),
                                ),
                              ),
                            ),
                          );
                        },
                        onSelectToggle: () => _toggleSelection(item.id),
                        onOpenEdit: () =>
                            unawaited(_openSingleItem(context, item)),
                      );
                    },
                  ),
                ),
                if (_selectedIds.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: const BoxDecoration(
                      color: Color(0xFF141722),
                      border: Border(top: BorderSide(color: Colors.white12)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: zapYellow.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_selectedIds.length} selected',
                            style: const TextStyle(
                              color: zapYellow,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        FloatingActionButton.small(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: Colors.white,
                          onPressed: _isApplyingSelection
                              ? null
                              : () => unawaited(
                                    _applySelectedTray(
                                      context,
                                      _ZapCutExploreCatalog.items,
                                    ),
                                  ),
                          child: _isApplyingSelection
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check, size: 22),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
