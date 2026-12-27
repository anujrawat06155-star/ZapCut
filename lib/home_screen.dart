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
              colors: [c1, c2, const Color(0xFF090B14)],
              stops: const [0.0, 0.56, 1.0],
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
        Positioned(
          top: 16,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              item.category.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.38),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white60, width: 1.5),
                ),
                child: Icon(
                  item.mediaType == 'photo'
                      ? Icons.auto_awesome_mosaic_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.subTag.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFC700),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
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
  final VoidCallback onBackToExplore;

  const _ClipPreviewModal({
    required this.item,
    required this.initialFile,
    required this.ensureFile,
    required this.onAddToTimeline,
    required this.onBackToExplore,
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
      final file = widget.initialFile ??
          await widget.ensureFile(widget.item).timeout(
                const Duration(seconds: 6),
              );
      if (!mounted) return;
      _mediaFile = file;

      if (widget.item.mediaType == 'video' &&
          file.path.toLowerCase().endsWith('.mp4')) {
        final ctrl = (widget.item.remoteUrl != null &&
                widget.item.remoteUrl!.isNotEmpty)
            ? VideoPlayerController.networkUrl(Uri.parse(widget.item.remoteUrl!))
            : VideoPlayerController.file(file);
        await ctrl.initialize().timeout(const Duration(seconds: 5));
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(item.title, style: const TextStyle(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onBackToExplore();
            },
            child: const Text(
              'Explore',
              style: TextStyle(
                color: Color(0xFFFFC700),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _loading
                  ? _ExplorePosterArtwork(item: item)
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
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white30),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onBackToExplore();
                      },
                      icon: const Icon(Icons.explore_outlined, size: 18),
                      label: const Text(
                        'Explore',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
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
                ],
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
                              widget.isSelected ? Icons.check : Icons.add,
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
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
  ];

  static const List<String> _englishTitles = [
    'New Horizons',
    'Toy Story',
    'Magical Fairy Tale',
    'Believe',
    'Midnight Lights',
    'City Walk',
    'Golden Hour',
    'Neon Dreams',
    'Ocean Breeze',
    'Afterglow',
    'Street Rhythm',
    'Starlight Echo',
  ];

  static const List<String> _englishGenres = [
    'Hot • English Pop',
    'Chill • English Lo-Fi',
    'Happy • English Dance',
    'Dreamy • English Acoustic',
  ];

  static const List<String> _hindiTitles = [
    'Dil Ki Dhadkan',
    'Chandni Raatein',
    'Safar Pyar Ka',
    'Sawan Ki Baarish',
    'Mehfil-e-Yaad',
    'Desi Beats',
    'Teri Muskaan',
    'Raat Ka Sama',
    'Dhol Nagada',
    'Pyaar Bhara Geet',
    'Aasmaan Se Pare',
    'Mann Ki Baat',
  ];

  static const List<String> _hindiGenres = [
    'Hot • Hindi Song',
    'Romantic • Hindi Melody',
    'Happy • Hindi Beats',
    'Chill • Hindi Acoustic',
  ];

  static const List<String> _sfxPrefixes = [
    'Countdown',
    'Zipper',
    'Firework1',
    'Spooky Heart Beats',
    'Whoosh Cut',
    'Pop Ding',
  ];

  static List<_ZapCutAudioTrack> buildEnglishSongs() {
    return List.generate(24, (i) {
      final base = _englishTitles[i % _englishTitles.length];
      final genre = _englishGenres[i % _englishGenres.length];
      final sec = 135 + ((i * 11) % 90);
      final title = i < _englishTitles.length ? base : '$base Vol ${i + 1}';
      return _ZapCutAudioTrack(
        id: 'eng_$i',
        title: title,
        artist: '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
        category: 'Featured',
        streamUrl: _sampleUrls[i % _sampleUrls.length],
        duration: Duration(seconds: sec),
      );
    });
  }

  static List<_ZapCutAudioTrack> buildHindiSongs() {
    return List.generate(24, (i) {
      final base = _hindiTitles[i % _hindiTitles.length];
      final genre = _hindiGenres[i % _hindiGenres.length];
      final sec = 150 + ((i * 13) % 85);
      final title = i < _hindiTitles.length ? base : '$base Part ${i + 1}';
      return _ZapCutAudioTrack(
        id: 'hin_$i',
        title: title,
        artist: '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
        category: 'Hindi Song',
        streamUrl: _sampleUrls[(i + 2) % _sampleUrls.length],
        duration: Duration(seconds: sec),
      );
    });
  }

  static List<_ZapCutAudioTrack> buildEffectsList() {
    return List.generate(18, (i) {
      final base = _sfxPrefixes[i % _sfxPrefixes.length];
      final sec = 1 + (i % 4);
      return _ZapCutAudioTrack(
        id: 'sfx_$i',
        title: i < _sfxPrefixes.length ? base : '$base ${i + 1}',
        artist: '0:0$sec • Effect',
        category: 'Effects',
        streamUrl: _sampleUrls[(i + 3) % _sampleUrls.length],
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
    '.3gp',
    '.amr',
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
      '/storage/emulated/0/Podcasts',
      '/storage/emulated/0/DCIM',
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
        int dirCount = 0;
        await for (final entity
            in dir.list(recursive: true, followLinks: false)) {
          if (dirCount > 250) break;
          if (entity is! File) continue;
          if (seenPaths.contains(entity.path)) continue;

          final lower = entity.path.toLowerCase();
          if (!_extensions.any(lower.endsWith)) continue;

          seenPaths.add(entity.path);
          dirCount++;
          final fileName = entity.path.split(Platform.pathSeparator).last;
          final title = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');

          String label = 'Device Audio';
          if (lower.contains('record') || lower.contains('voice')) {
            label = 'Recording';
          } else if (lower.contains('ringtone') || lower.contains('notif')) {
            label = 'Ringtone';
          }

          counter++;
          found.add(
            _ZapCutAudioTrack(
              id: 'local_${counter}_${entity.path.hashCode.abs()}',
              title: title,
              artist: label,
              category: 'My Music',
              filePath: entity.path,
              duration: const Duration(minutes: 2, seconds: 30),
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

  bool _reopenExploreOnReturn = false;
  String _lastExploreCategory = 'Clips';
  String _lastExploreSubFilter = 'All';

  VideoPlayerController? _controller;
  String? _loadedFilePath;

  VideoPlayerController? _nextController;
  String? _nextLoadedPath;
  int? _nextPreparedIndex;

  bool _isAdvancingSegment = false;
  bool _isDraggingTimeline = false;
  bool _isPlayingUi = false;
  bool _hideMuteAfterNaturalEnd = false;
  bool _isSeekingNow = false;
  double? _pendingSeekMs;
  bool _isPickingVideo = false;
  bool _showCenterPlayIndicator = false;
  String _lastActionBanner = '';

  Timer? _bannerTimer;
  Timer? _centerPlayTimer;
  Timer? _scrubSeekDebounce;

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
  String _audioTab = 'Featured';
  String? _playingTrackId;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 100.0;
  int _extractCounter = 0;
  String? _fallbackTonePath;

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
    _ToolButtonSpec(id: 'Voice Enhance', label: 'Enhance', icon: Icons.tune),
    _ToolButtonSpec(id: 'EQ', label: 'EQ', icon: Icons.equalizer),
    _ToolButtonSpec(id: 'Beat', label: 'Beat', icon: Icons.album),
    _ToolButtonSpec(
      id: 'Voice Effect',
      label: 'Voice FX',
      icon: Icons.record_voice_over,
    ),
    _ToolButtonSpec(id: 'Denoise', label: 'Denoise', icon: Icons.noise_control_off),
    _ToolButtonSpec(id: 'Loop', label: 'Loop', icon: Icons.repeat),
    _ToolButtonSpec(id: 'Move Here', label: 'Move Here', icon: Icons.open_with),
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

  Widget _buildZapCutLogo({double size = 24}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Image.asset(
        'ic_launcher.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.flash_on,
          color: Colors.amber,
          size: size,
        ),
      ),
    );
  }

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
    _bannerTimer?.cancel();
    setState(() => _lastActionBanner = msg);
    _bannerTimer = Timer(const Duration(seconds: 2), () {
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
      _isPlayingUi = false;
      if (_selectedAudioTrackId == null && _addedAudioTracks.isNotEmpty) {
        _selectedAudioTrackId = _addedAudioTracks.last.id;
      }
    });
  }

  Future<void> _confirmAndExitAudioSubMode() async {
    await _audioPlayer.pause();
    if (!mounted) return;
    setState(() {
      _isInAudioMode = false;
      _activeAudioSubTool = '';
      _showToolDrawer = false;
      _isAudioPlaying = false;
      _playingTrackId = null;
    });
    if (_segments.isNotEmpty) {
      await _startPlaybackFromCurrentState();
    }
  }

  Future<void> _startPlaybackFromCurrentState() async {
    if (_segments.isEmpty) return;
    _hideMuteAfterNaturalEnd = false;
    final loc = _locateAtTimeline(_cursorMs);
    final seg = _segments[loc.index];

    if (seg.isBlank || seg.file == null) {
      if (mounted) setState(() => _isPlayingUi = true);
      await _syncAudioWithTimeline(shouldPlay: true);
      return;
    }

    await _ensureControllerForSegment(
      loc.index,
      seekLocalMs: loc.localMs,
      shouldSeek: true,
    );
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    await ctrl.setVolume(_effectivePlayerGain());
    await ctrl.setPlaybackSpeed(_effectiveSpeed());
    await ctrl.play();
    unawaited(_preloadNextSegmentController(loc.index));
    await _syncAudioWithTimeline(shouldPlay: true);
    if (mounted) setState(() => _isPlayingUi = true);
  }

  Future<void> _preloadNextSegmentController(int currentIdx) async {
    final nextIdx = currentIdx + 1;
    if (nextIdx >= _segments.length) return;
    final nextSeg = _segments[nextIdx];
    if (nextSeg.isBlank || nextSeg.file == null) return;
    if (_nextLoadedPath == nextSeg.file!.path &&
        _nextPreparedIndex == nextIdx &&
        _nextController != null &&
        _nextController!.value.isInitialized) {
      return;
    }

    final oldNext = _nextController;
    _nextController = null;
    _nextLoadedPath = null;
    _nextPreparedIndex = null;
    unawaited(oldNext?.dispose());

    try {
      final ctrl = VideoPlayerController.file(nextSeg.file!);
      await ctrl.initialize();
      ctrl.setLooping(false);
      await ctrl.setVolume(0.0);
      await ctrl.setPlaybackSpeed(_effectiveSpeed());
      await ctrl.seekTo(Duration(milliseconds: nextSeg.startMs.round()));
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      _nextController = ctrl;
      _nextLoadedPath = nextSeg.file!.path;
      _nextPreparedIndex = nextIdx;
    } catch (_) {}
  }

  Future<String?> _getOrCreateFallbackTonePath() async {
    if (_fallbackTonePath != null && File(_fallbackTonePath!).existsSync()) {
      return _fallbackTonePath;
    }
    try {
      final tempDir = await getTemporaryDirectory();
      final outPath = '${tempDir.path}/zapcut_sample_beat.m4a';
      final cmd =
          '-y -f lavfi -i "sine=frequency=440:duration=4" -c:a aac ${_escapeFfArg(outPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc) && File(outPath).existsSync()) {
        _fallbackTonePath = outPath;
        return outPath;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> _playTrackSource(_ZapCutAudioTrack track,
      {Duration? position}) async {
    await _audioPlayer.stop();
    final vol = (track.volumePercent / 100.0).clamp(0.0, 1.0);
    await _audioPlayer.setVolume(vol > 0 ? vol : 0.9);
    await _audioPlayer.setPlaybackRate(track.speed.clamp(0.5, 2.0));
    await _audioPlayer.setReleaseMode(
      track.loop ? ReleaseMode.loop : ReleaseMode.stop,
    );

    if (track.filePath != null && track.filePath!.trim().isNotEmpty) {
      try {
        final f = File(track.filePath!);
        if (await f.exists() && await f.length() > 0) {
          await _audioPlayer.play(
            DeviceFileSource(f.path),
            position: position ?? Duration.zero,
          );
          return true;
        }
      } catch (_) {}
    }

    if (track.assetPath != null && track.assetPath!.trim().isNotEmpty) {
      try {
        await _audioPlayer.play(
          AssetSource(track.assetPath!),
          position: position ?? Duration.zero,
        );
        return true;
      } catch (_) {}
    }

    if (track.streamUrl != null && track.streamUrl!.trim().isNotEmpty) {
      try {
        await _audioPlayer
            .play(
              UrlSource(track.streamUrl!),
              position: position ?? Duration.zero,
            )
            .timeout(const Duration(seconds: 4));
        return true;
      } catch (_) {}
    }

    final fallback = await _getOrCreateFallbackTonePath();
    if (fallback != null) {
      try {
        await _audioPlayer.play(DeviceFileSource(fallback));
        return true;
      } catch (_) {}
    }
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
      final started = await _playTrackSource(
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

  Future<bool> _toggleTrackPreview(_ZapCutAudioTrack track) async {
    if (_playingTrackId == track.id && _isAudioPlaying) {
      await _audioPlayer.pause();
      if (mounted) {
        setState(() {
          _playingTrackId = null;
          _isAudioPlaying = false;
        });
      }
      return false;
    }

    final started = await _playTrackSource(track, position: Duration.zero);
    if (!mounted) {
      if (started) unawaited(_audioPlayer.stop());
      return false;
    }
    setState(() {
      _playingTrackId = started ? track.id : null;
      _isAudioPlaying = started;
    });
    return started;
  }

  Future<void> _addTrackToTimeline(_ZapCutAudioTrack chosen,
      {bool isExtracted = false}) async {
    if (!mounted) return;
    _pushUndoSnapshot();

    final track = chosen.copyWith(
      id: 'track_${DateTime.now().microsecondsSinceEpoch}',
      category: isExtracted ? 'Extracted' : chosen.category,
      startOffset: Duration.zero,
      volumePercent: _bgMusicVolumePercent,
    );

    setState(() {
      _isInAudioMode = true;
      _activeAudioSubTool = '';
      _addedAudioTracks
        ..clear()
        ..add(track);
      _selectedAudioTrackId = track.id;
      _showToolDrawer = false;
    });

    _showStatusBanner('Audio added: ${track.title}');
    await _playTrackSource(track, position: Duration.zero);
    if (mounted) {
      setState(() {
        _playingTrackId = track.id;
        _isAudioPlaying = true;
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
        duration: const Duration(minutes: 2, seconds: 0),
        startOffset: Duration.zero,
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
          startOffset: Duration.zero,
        );
      }
    } catch (_) {}
    return null;
  }

  Future<void> _extractAudioFromCurrentVideoClip() async {
    final seg = _currentSegment;
    if (seg == null || seg.file == null) return;
    try {
      final tempDir = await getTemporaryDirectory();
      _extractCounter++;
      final label = 'Extract ${_extractCounter.toString().padLeft(2, '0')}';
      final outPath =
          '${tempDir.path}/ZapCut_ClipExtract_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final cmd =
          '-y -i ${_escapeFfArg(seg.file!.path)} -vn -c:a aac ${_escapeFfArg(outPath)}';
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
            startOffset: Duration.zero,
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
          '-y -noaccurate_seek -ss 0 -i ${_escapeFfArg(key)} -frames:v 1 -vf "scale=96:112:force_original_aspect_ratio=increase,crop=96:112" -q:v 8 ${_escapeFfArg(outPath)}';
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
          setState(() {
            _clipThumbnailsCache[key] = found.take(28).toList();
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
    _showStatusBanner(seg.isMuted ? 'Clip Muted' : 'Clip Unmuted');
  }

  void _flashPlayIndicator() {
    _centerPlayTimer?.cancel();
    setState(() => _showCenterPlayIndicator = true);
    _centerPlayTimer = Timer(const Duration(milliseconds: 450), () {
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

    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying) {
      await ctrl.pause();
      await _syncAudioWithTimeline(shouldPlay: false);
      if (mounted) setState(() => _isPlayingUi = false);
      return;
    }

    if (_totalTimelineMs > 0 && _cursorMs >= _totalTimelineMs - 40.0) {
      _cursorMs = 0.0;
      _selectedSegmentIndex = 0;
    }

    await _startPlaybackFromCurrentState();
  }

  String _formatClock(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999);
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$mins:$secs';
  }

  String _formatRulerSec(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999).floor();
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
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
      if (_isPlayingUi) {
        setState(() => _isPlayingUi = false);
      }
      return;
    }
    if (_segments.isEmpty) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (posMs >= seg.endMs - 220.0 && idx + 1 < _segments.length) {
      unawaited(_preloadNextSegmentController(idx));
    }

    if (posMs >= seg.endMs - 25.0) {
      _advanceToNextSegmentOrStop(idx);
      return;
    }

    final currentGlobal =
        (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
            .clamp(0.0, _totalTimelineMs)
            .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 16.0) {
      setState(() => _cursorMs = currentGlobal);
    }
  }

  Future<void> _switchToSegmentSeamless(int nextIdx,
      {required bool wasPlaying}) async {
    final nextSeg = _segments[nextIdx];
    final gain = (nextSeg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);

    if (nextSeg.isBlank || nextSeg.file == null) {
      if (wasPlaying) unawaited(_syncAudioWithTimeline(shouldPlay: true));
      return;
    }

    if (_loadedFilePath == nextSeg.file!.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      await _controller!.setVolume(gain);
      await _controller!.setPlaybackSpeed(_effectiveSpeed());
      if (wasPlaying && mounted) {
        if (!_controller!.value.isPlaying) await _controller!.play();
      }
      unawaited(_preloadNextSegmentController(nextIdx));
      return;
    }

    VideoPlayerController? candidate;
    if (_nextController != null &&
        _nextController!.value.isInitialized &&
        _nextLoadedPath == nextSeg.file!.path &&
        _nextPreparedIndex == nextIdx) {
      candidate = _nextController;
      _nextController = null;
      _nextLoadedPath = null;
      _nextPreparedIndex = null;
    } else {
      final temp = VideoPlayerController.file(nextSeg.file!);
      await temp.initialize();
      temp.setLooping(false);
      await temp.seekTo(Duration(milliseconds: nextSeg.startMs.round()));
      candidate = temp;
    }

    if (candidate == null) return;
    final VideoPlayerController readyCtrl = candidate;

    if (!mounted) {
      await readyCtrl.dispose();
      return;
    }

    final oldCtrl = _controller;
    oldCtrl?.removeListener(_onPlayerTick);

    await readyCtrl.setVolume(gain);
    await readyCtrl.setPlaybackSpeed(_effectiveSpeed());
    if (wasPlaying) {
      await readyCtrl.play();
    }

    _controller = readyCtrl;
    _loadedFilePath = nextSeg.file!.path;
    _controller!.addListener(_onPlayerTick);
    if (mounted) setState(() {});

    if (oldCtrl != null) {
      unawaited(() async {
        await oldCtrl.pause();
        await oldCtrl.dispose();
      }());
    }

    unawaited(_preloadNextSegmentController(nextIdx));
  }

  void _advanceToNextSegmentOrStop(int currentIdx) {
    if (_isAdvancingSegment) return;
    _isAdvancingSegment = true;

    final bool wasPlaying =
        _isPlayingUi || (_controller?.value.isPlaying ?? false);

    if (currentIdx + 1 < _segments.length) {
      final nextIdx = currentIdx + 1;
      final nextStartGlobal = _timelineOffsetOfSegmentStart(nextIdx);

      setState(() {
        _selectedSegmentIndex = nextIdx;
        _cursorMs = nextStartGlobal;
        _hideMuteAfterNaturalEnd = false;
        _isPlayingUi = wasPlaying;
      });

      unawaited(() async {
        try {
          await _switchToSegmentSeamless(nextIdx, wasPlaying: wasPlaying);
        } finally {
          _isAdvancingSegment = false;
        }
      }());
    } else {
      unawaited(_controller?.pause());
      unawaited(_audioPlayer.pause());
      setState(() {
        _cursorMs = _totalTimelineMs;
        _isDraggingTimeline = false;
        _isPlayingUi = false;
        _hideMuteAfterNaturalEnd = true;
        _isAudioPlaying = false;
        _playingTrackId = null;
      });
      _isAdvancingSegment = false;
    }
  }

  Future<void> _addVideoFileToTimeline(File file) async {
    if (!mounted || !await file.exists()) return;

    final newSeg = _ClipSegment(
      id: 'seg_${DateTime.now().microsecondsSinceEpoch}',
      file: file,
      sourceDurationMs: 15000.0,
      startMs: 0.0,
      endMs: 15000.0,
    );

    unawaited(_extractFirstFrameInstant(file));
    unawaited(_extractClipThumbnailsIfNeeded(file));

    _pushUndoSnapshot();
    await _controller?.pause();
    await _audioPlayer.pause();

    final insertIndex = _segments.isEmpty
        ? 0
        : (_selectedSegmentIndex.clamp(0, _segments.length - 1) + 1);

    setState(() {
      _mode = _StudioMode.video;
      _isInAudioMode = false;
      _hideMuteAfterNaturalEnd = false;
      _segments.insert(insertIndex, newSeg);
      _selectedSegmentIndex = insertIndex;
      _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
      _showToolDrawer = false;
      _isPlayingUi = false;
      _isAudioPlaying = false;
      _playingTrackId = null;
    });

    _showStatusBanner('Video added');

    try {
      final tempCtrl = VideoPlayerController.file(file);
      await tempCtrl.initialize();
      final realDurMs = tempCtrl.value.duration.inMilliseconds
          .clamp(1000, 3600000)
          .toDouble();
      await tempCtrl.dispose();
      if (!mounted) return;

      final segIndex = _segments.indexWhere((s) => s.id == newSeg.id);
      if (segIndex != -1) {
        setState(() {
          _segments[segIndex].sourceDurationMs = realDurMs;
          _segments[segIndex].startMs = 0.0;
          _segments[segIndex].endMs = realDurMs;
        });
      }
    } catch (_) {}

    if (!mounted) return;
    try {
      await _ensureControllerForSegment(insertIndex, seekLocalMs: 0.0);
      await _controller?.pause();
      await _audioPlayer.pause();
    } catch (_) {}
    if (mounted) {
      await _extractFirstFrameInstant(file);
      if (!mounted) return;
      setState(() {
        _isPlayingUi = false;
        _isAudioPlaying = false;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
      });
    }
    if (insertIndex > 0) {
      unawaited(_preloadNextSegmentController(insertIndex - 1));
    }
  }

  Future<void> _openZapCutGalleryPicker({
    String initialTab = 'VIDEO',
    bool autoOpenGallery = false,
    bool startInExplore = false,
  }) async {
    if (_isPickingVideo) return;
    _isPickingVideo = true;
    final shouldStartExplore = startInExplore || _reopenExploreOnReturn;
    _reopenExploreOnReturn = false;

    try {
      if (autoOpenGallery && initialTab == 'PHOTO') {
        final f = await _picker.pickImage(source: ImageSource.gallery);
        if (f != null && mounted) {
          setState(() {
            _mode = _StudioMode.photo;
            _photoFile = File(f.path);
            _photoBrightness = 0.0;
            _photoQuarterTurns = 0;
            _photoFlipH = false;
          });
        }
        return;
      }

      if (autoOpenGallery && initialTab == 'VIDEO') {
        final f = await _picker.pickVideo(source: ImageSource.gallery);
        if (f != null && mounted) {
          await _addVideoFileToTimeline(File(f.path));
        }
        return;
      }

      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'ZapCutMedia',
        barrierColor: const Color(0xFF0B0D18),
        pageBuilder: (ctx, _, __) => _ZapCutMediaTabsSheet(
          initialTab: initialTab,
          startInExplore: shouldStartExplore,
          initialCategory: _lastExploreCategory,
          initialSubFilter: _lastExploreSubFilter,
          logoWidget: _buildZapCutLogo(size: 18),
          onExploreStateChanged: (cat, sub) {
            _lastExploreCategory = cat;
            _lastExploreSubFilter = sub;
          },
          onPickVideoFallback: () async {
            final x = await _picker.pickVideo(source: ImageSource.gallery);
            return x == null ? null : File(x.path);
          },
          onPickPhotoFallback: () async {
            final x = await _picker.pickImage(source: ImageSource.gallery);
            return x == null ? null : File(x.path);
          },
          onAddVideoToTimeline: _addVideoFileToTimeline,
          onOpenPhotoEditor: (file) async {
            if (!mounted) return;
            setState(() {
              _mode = _StudioMode.photo;
              _photoFile = file;
              _photoBrightness = 0.0;
              _photoQuarterTurns = 0;
              _photoFlipH = false;
            });
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gallery open nahi ho paayi: $e')),
      );
    } finally {
      _isPickingVideo = false;
    }
  }

  void _returnToExploreDirectly() {
    _reopenExploreOnReturn = true;
    setState(() => _mode = _StudioMode.hub);
    unawaited(_openZapCutGalleryPicker(
      initialTab: 'VIDEO',
      autoOpenGallery: false,
      startInExplore: true,
    ));
  }

  Future<void> _addVideoClip() async {
    await _openZapCutGalleryPicker(initialTab: 'VIDEO', autoOpenGallery: false);
  }

  Future<void> _replaceCurrentSegment() async {
    if (_segments.isEmpty) return;
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      _pushUndoSnapshot();
      final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
      final f = File(picked.path);
      final ctrl = VideoPlayerController.file(f);
      await ctrl.initialize();
      final durMs =
          ctrl.value.duration.inMilliseconds.clamp(1000, 3600000).toDouble();
      await ctrl.dispose();
      if (!mounted) return;

      setState(() {
        _segments[idx] = _ClipSegment(
          id: 'rep_${DateTime.now().microsecondsSinceEpoch}',
          file: f,
          sourceDurationMs: durMs,
          startMs: 0.0,
          endMs: durMs,
        );
      });
      unawaited(_extractFirstFrameInstant(f));
      unawaited(_extractClipThumbnailsIfNeeded(f));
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
    _showStatusBanner('Clip Duplicated');
  }

  void _freezeAtCursor() {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final seg = _segments[loc.index];
    final freezeSlice = _ClipSegment(
      id: '${seg.id}_frz_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      isBlank: seg.isBlank,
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
    _showStatusBanner('Freeze Frame Added');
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
    _showStatusBanner(seg.isReversed ? 'Reverse ON' : 'Reverse OFF');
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

  void _previewCursorDuringDragFast(double globalMs) {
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
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
      _isAudioPlaying = false;
    });

    _scrubSeekDebounce?.cancel();
    if (!seg.isBlank && seg.file != null) {
      _scrubSeekDebounce = Timer(const Duration(milliseconds: 90), () {
        if (!mounted || !_isDraggingTimeline) return;
        if (_loadedFilePath == seg.file!.path &&
            _controller != null &&
            _controller!.value.isInitialized) {
          _pumpSeekQueue(loc.localMs);
        } else {
          unawaited(
              _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs));
        }
      });
    }
  }

  Future<void> _commitSeekToCursor(double globalMs,
      {bool selectSegment = false}) async {
    _scrubSeekDebounce?.cancel();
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
    await _syncAudioWithTimeline(shouldPlay: false);
    if (mounted) setState(() => _isPlayingUi = false);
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
      _hideMuteAfterNaturalEnd = false;
      _isInAudioMode = false;
      _activeAudioSubTool = '';
      _isPlayingUi = false;
      _isAudioPlaying = false;
    });
    await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
    final bool wasPlaying =
        _isPlayingUi || (_controller?.value.isPlaying ?? false);

    _pushUndoSnapshot();
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    double cutLocalMs = loc.localMs;

    if ((cutLocalMs - seg.startMs) < 120 || (seg.endMs - cutLocalMs) < 120) {
      cutLocalMs = (seg.startMs + (seg.durationMs * 0.5))
          .clamp(seg.startMs + 150.0, seg.endMs - 150.0);
    }

    final firstPart = _ClipSegment(
      id: '${seg.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      isBlank: seg.isBlank,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutLocalMs,
      isMuted: seg.isMuted,
      isReversed: seg.isReversed,
    );
    final secondPart = _ClipSegment(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      isBlank: seg.isBlank,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutLocalMs,
      endMs: seg.endMs,
      isMuted: seg.isMuted,
      isReversed: seg.isReversed,
    );

    final cutGlobalMs = _timelineOffsetOfSegmentStart(idx) + firstPart.durationMs;

    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = cutGlobalMs;
      _isPlayingUi = wasPlaying;
    });

    if (!wasPlaying) {
      await _controller?.pause();
      await _audioPlayer.pause();
      await _ensureControllerForSegment(idx + 1,
          seekLocalMs: secondPart.startMs);
    } else {
      unawaited(_preloadNextSegmentController(idx + 1));
    }
    _showStatusBanner('Split Done (${_segments.length} clips)');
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
      if (mounted) setState(() => _isPlayingUi = false);
    }
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

  String _escapeFfDrawText(String input) {
    return input
        .replaceAll('\\', '\\\\')
        .replaceAll(':', '\\:')
        .replaceAll("'", "\\'")
        .replaceAll('[', '\\[')
        .replaceAll(']', '\\]');
  }

  String _buildFfFilterChain({bool isReversed = false}) {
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

    if (isReversed) {
      parts.add('reverse');
    }

    for (final ov in _overlays) {
      if (ov.isSticker) continue;
      final xExpr =
          '(w*${ov.normalizedPos.dx.clamp(0.05, 0.85).toStringAsFixed(2)})';
      final yExpr =
          '(h*${ov.normalizedPos.dy.clamp(0.08, 0.88).toStringAsFixed(2)})';
      final safeText = _escapeFfDrawText(ov.content);
      parts.add(
        "drawtext=text='$safeText':x=$xExpr:y=$yExpr:fontsize=${(ov.fontSize * 1.4).round()}:fontcolor=yellow:box=1:boxcolor=black@0.5",
      );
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

        String cmd;
        if (seg.isBlank || seg.file == null) {
          cmd =
              '-y -f lavfi -i color=c=black:s=${w}x${h}:r=$_selectedExportFps:d=$durSec -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        } else {
          final ssSec = (seg.startMs / 1000.0).toStringAsFixed(2);
          final segMuted = seg.isMuted || _volumePercent <= 0.0;
          final gain = (_volumePercent / 100.0).clamp(0.0, 2.0);
          final vf = _buildFfFilterChain(isReversed: seg.isReversed);
          final audioArg = segMuted
              ? ' -an'
              : (seg.isReversed
                  ? ' -af areverse,volume=${gain.toStringAsFixed(2)}'
                  : ' -af volume=${gain.toStringAsFixed(2)}');
          cmd =
              '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(seg.file!.path)} -vf ${_escapeFfArg(vf)} -r $_selectedExportFps$audioArg -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        }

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
      final audioPath = activeAudio?.filePath;

      if (videoOnlyPath != null &&
          audioPath != null &&
          audioPath.isNotEmpty &&
          File(audioPath).existsSync()) {
        final outWithAudio =
            '${tempDir.path}/ZapCut_Final_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final totalDurSec = (_totalTimelineMs / 1000.0).toStringAsFixed(2);
        final audioGain =
            ((activeAudio?.volumePercent ?? 100.0) / 100.0).clamp(0.0, 2.0);
        final muxCmd =
            '-y -i ${_escapeFfArg(videoOnlyPath)} -i ${_escapeFfArg(audioPath)} -t $totalDurSec -map 0:v:0 -map 1:a:0 -filter:a volume=${audioGain.toStringAsFixed(2)} -c:v copy -c:a aac -shortest ${_escapeFfArg(outWithAudio)}';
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
    _bannerTimer?.cancel();
    _centerPlayTimer?.cancel();
    _scrubSeekDebounce?.cancel();
    _textOverlayController.dispose();
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _nextController?.dispose();
    _audioPlayer.dispose();
    super.dispose();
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

      Widget vp = KeyedSubtree(
        key: ValueKey<String>(_loadedFilePath ?? 'vp'),
        child: SizedBox(width: w, height: h, child: VideoPlayer(_controller!)),
      );
      vp = _fitMode
          ? FittedBox(fit: BoxFit.contain, child: vp)
          : SizedBox.expand(child: FittedBox(fit: BoxFit.cover, child: vp));

      final flipMatrix = Matrix4.diagonal3Values(
        _flipHorizontal ? -1.0 : 1.0,
        _flipVertical ? -1.0 : 1.0,
        1.0,
      );
      vp = Transform(
        alignment: Alignment.center,
        transform: flipMatrix,
        child: vp,
      );
      mediaWidget = RotatedBox(quarterTurns: _quarterTurns, child: vp);
    } else {
      final firstFrame = (seg != null && seg.file != null)
          ? (_instantFirstFrameCache[seg.file!.path] ??
              (seg.file!.path.toLowerCase().endsWith('.jpg') ||
                      seg.file!.path.toLowerCase().endsWith('.jpeg') ||
                      seg.file!.path.toLowerCase().endsWith('.png')
                  ? seg.file
                  : null))
          : null;
      mediaWidget = (firstFrame != null && firstFrame.existsSync())
          ? Image.file(firstFrame, fit: BoxFit.contain, gaplessPlayback: true)
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: bg.colors),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.movie_filter_rounded,
                        color: Colors.amber, size: 38),
                    SizedBox(height: 8),
                    Text(
                      'Clip ready • Tap Explore or Play',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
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
                                  border: Border.all(
                                      color:
                                          Colors.amber.withValues(alpha: 0.6)),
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
    final isPlaying = _isPlayingUi || _isAudioPlaying;

    if (_isInAudioMode) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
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
              onPressed: () => unawaited(_confirmAndExitAudioSubMode()),
              icon: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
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
          height: 58,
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
                      const SizedBox(height: 3),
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
        height: 52,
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
                margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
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
          final active = (_showToolDrawer && _activeTool == tool.id) ||
              (tool.id == 'AI Cut' && _aiCutActive) ||
              (tool.id == 'Enhance' && _enhanceActive) ||
              (tool.id == 'Stabilizer' && _stabilizerActive);
          return GestureDetector(
            onTap: () => _handleMainVideoToolTap(tool.id),
            child: Container(
              width: 58,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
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
    if (seg.isBlank || seg.file == null) {
      return Container(
        color: const Color(0xFF141720),
        alignment: Alignment.center,
        child: const Text(
          'BLANK',
          style: TextStyle(
              color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold),
        ),
      );
    }

    final List<File>? thumbs = _clipThumbnailsCache[seg.file!.path];
    final firstFrame = _instantFirstFrameCache[seg.file!.path];
    if ((thumbs == null || thumbs.isEmpty) && firstFrame == null) {
      unawaited(_extractFirstFrameInstant(seg.file!));
      unawaited(_extractClipThumbnailsIfNeeded(seg.file!));
    }

    final int tileCount = math.max(1, math.min(18, (width / 56.0).ceil()));
    final bool hasActivePlayer = _loadedFilePath == seg.file!.path &&
        _controller != null &&
        _controller!.value.isInitialized;

    final strip = Row(
      children: List.generate(tileCount, (tIdx) {
        final hasFullThumbs = thumbs != null && thumbs.isNotEmpty;
        final File? tileFile = hasFullThumbs
            ? thumbs[tIdx % thumbs.length]
            : (firstFrame != null && firstFrame.existsSync()
                ? firstFrame
                : null);

        Widget tile;
        if (tileFile != null) {
          tile = Image.file(tileFile, fit: BoxFit.cover, gaplessPlayback: true);
        } else if (hasActivePlayer && tIdx == 0) {
          tile = FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width > 0
                  ? _controller!.value.size.width
                  : 160,
              height: _controller!.value.size.height > 0
                  ? _controller!.value.size.height
                  : 90,
              child: VideoPlayer(_controller!),
            ),
          );
        } else {
          tile = Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2A2F3D), Color(0xFF191D26)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.movie, color: Colors.white54, size: 15),
          );
        }
        return Expanded(child: tile);
      }),
    );

    if (!blurred) return strip;
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
      child: Opacity(opacity: 0.85, child: strip),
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
                final x = (sec * pxPerSec).toDouble();
                return Positioned(
                  left: x,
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
    return SizedBox(
      width: 52,
      height: 56,
      child: GestureDetector(
        onTap: _toggleMuteCurrentClip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: _isCurrentClipMuted
                ? Colors.amber.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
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
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  color: _isCurrentClipMuted ? Colors.amber : Colors.white70,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRedPlusButton() {
    return SizedBox(
      width: 42,
      height: 56,
      child: Center(
        child: InkWell(
          onTap: () => unawaited(_openZapCutGalleryPicker(
            initialTab: 'VIDEO',
            autoOpenGallery: false,
            startInExplore: true,
          )),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineAudioStrip(double pxPerSec) {
    if (_addedAudioTracks.isEmpty) {
      return const SizedBox.shrink();
    }
    final cursorSec = _cursorMs / 1000.0;

    return Container(
      height: 28,
      margin: const EdgeInsets.only(bottom: 2),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: const Color(0xFF12141C),
        borderRadius: BorderRadius.circular(6),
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
                final w = math.max(120.0, durSec * pxPerSec);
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
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF8B5CF6)
                            : const Color(0xFF6D28D9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: sel ? Colors.white : Colors.white30,
                          width: sel ? 1.3 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.music_note,
                              color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${tr.title} (${tr.volumePercent.round()})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Row(
                                  children: List.generate(
                                    16,
                                    (b) => Expanded(
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(right: 1.5),
                                        height: (3 + ((b * 5) % 6)).toDouble(),
                                        color: Colors.white
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
    final bool isPlaying = _isPlayingUi || _isAudioPlaying;
    final bool showMuteClip =
        !isPlaying && !_isDraggingTimeline && !_hideMuteAfterNaturalEnd;

    const double pxPerSec = 30.0;
    final double clipsWidth = math.max(48.0, (totalMs / 1000.0) * pxPerSec);
    final bool showAudioStrip = _addedAudioTracks.isNotEmpty;
    final double stripHeight = showAudioStrip ? 92.0 : 64.0;

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildRedPlusButton(),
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
                            const double muteWidth = 52.0;
                            final double muteLeft =
                                (clipLeft - muteWidth - 4.0).toDouble();

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragStart: (_) {
                                setState(() {
                                  _isDraggingTimeline = true;
                                  _isPlayingUi = false;
                                });
                                if ((_controller?.value.isPlaying ?? false) ||
                                    _isAudioPlaying) {
                                  unawaited(_controller?.pause());
                                  unawaited(_audioPlayer.pause());
                                }
                              },
                              onHorizontalDragUpdate: (details) {
                                if (totalMs <= 0) return;
                                if (details.delta.dx > 1.5) {
                                  _hideMuteAfterNaturalEnd = false;
                                }
                                final speedBoost =
                                    details.delta.dx.abs() > 12 ? 4.2 : 2.6;
                                final deltaMs = (-details.delta.dx / pxPerSec) *
                                    1000.0 *
                                    speedBoost;
                                _previewCursorDuringDragFast(_cursorMs + deltaMs);
                              },
                              onHorizontalDragEnd: (_) async {
                                await _commitSeekToCursor(
                                  _cursorMs,
                                  selectSegment: true,
                                );
                              },
                              onHorizontalDragCancel: () {
                                _scrubSeekDebounce?.cancel();
                                setState(() {
                                  _isDraggingTimeline = false;
                                  _isPlayingUi = false;
                                });
                                unawaited(_controller?.pause());
                              },
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildTimelineAudioStrip(pxPerSec),
                                        Container(
                                          height: 64,
                                          clipBehavior: Clip.hardEdge,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF141720),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Stack(
                                            children: [
                                              Positioned(
                                                left: clipLeft,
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
                                                              20.0,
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
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color:
                                                                      const Color(
                                                                          0xFF1E222D),
                                                                  border: Border
                                                                      .all(
                                                                    color: isSelected
                                                                        ? Colors
                                                                            .white
                                                                        : Colors
                                                                            .white24,
                                                                    width:
                                                                        isSelected
                                                                            ? 1.5
                                                                            : 0.8,
                                                                  ),
                                                                ),
                                                                child:
                                                                    _buildSegmentFrameStrip(
                                                                        seg,
                                                                        w),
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
                                      ],
                                    ),
                                    Positioned(
                                      left: muteLeft,
                                      top: showAudioStrip ? 31 : 5,
                                      child: IgnorePointer(
                                        ignoring: !showMuteClip,
                                        child: Opacity(
                                          opacity: showMuteClip ? 1.0 : 0.0,
                                          child: _buildMuteClipTile(),
                                        ),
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
        title: Row(
          children: [
            _buildZapCutLogo(size: 22),
            const SizedBox(width: 6),
            const Text(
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
          TextButton.icon(
            onPressed: _returnToExploreDirectly,
            icon: const Icon(Icons.explore_outlined,
                color: Color(0xFFFFC700), size: 17),
            label: const Text(
              'Explore',
              style: TextStyle(
                color: Color(0xFFFFC700),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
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
            onPressed: _returnToExploreDirectly,
            child: const Text(
              'Explore',
              style: TextStyle(
                color: Color(0xFFFFC700),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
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
    const zapYellow = Color(0xFFFFC700);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D18),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0D18).withValues(alpha: 0.55),
        elevation: 0,
        title: Row(
          children: [
            _buildZapCutLogo(size: 28),
            const SizedBox(width: 8),
            const Text(
              'ZapCut',
              style: TextStyle(
                color: zapYellow,
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => unawaited(_openZapCutGalleryPicker(
              initialTab: 'VIDEO',
              autoOpenGallery: false,
              startInExplore: true,
            )),
            icon: const Icon(Icons.explore, color: zapYellow, size: 18),
            label: const Text(
              'Explore',
              style: TextStyle(color: zapYellow, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.45, 0.82, 1.0],
                colors: [
                  Color(0xFF2B1B4E),
                  Color(0xFF101935),
                  Color(0xFF0B2A38),
                  Color(0xFF2E1D07),
                ],
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFC700).withValues(alpha: 0.34),
                      const Color(0xFFFF5E00).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF2E7E).withValues(alpha: 0.24),
                      const Color(0xFF00E5FF).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          zapYellow.withValues(alpha: 0.22),
                          const Color(0xFFFF2E7E).withValues(alpha: 0.14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: zapYellow.withValues(alpha: 0.65),
                      ),
                    ),
                    child: const Text(
                      'ZapCut Studio • MY VAULT & EXPLORE • No Watermark',
                      style: TextStyle(
                        color: zapYellow,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _HubCard(
                    title: 'Video',
                    subtitle: 'MY VAULT & EXPLORE • Video, Photo, All',
                    icon: Icons.videocam_rounded,
                    color: zapYellow,
                    onTap: () => unawaited(_openZapCutGalleryPicker(
                        initialTab: 'VIDEO', autoOpenGallery: false)),
                  ),
                  const SizedBox(height: 12),
                  _HubCard(
                    title: 'Photo',
                    subtitle: 'MY VAULT & EXPLORE • Photo Editor',
                    icon: Icons.photo_library_rounded,
                    color: const Color(0xFF38BDF8),
                    onTap: () => unawaited(_openZapCutGalleryPicker(
                        initialTab: 'PHOTO', autoOpenGallery: false)),
                  ),
                  const SizedBox(height: 12),
                  _HubCard(
                    title: 'Collage',
                    subtitle: 'Multi-photo Grid & Spacing',
                    icon: Icons.grid_view_rounded,
                    color: const Color(0xFFFB7185),
                    onTap: _pickPhotosForCollage,
                  ),
                ],
              ),
            ),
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

class _ZapCutMediaTabsSheet extends StatefulWidget {
  final String initialTab;
  final bool startInExplore;
  final String initialCategory;
  final String initialSubFilter;
  final Widget logoWidget;
  final void Function(String category, String subFilter)? onExploreStateChanged;
  final Future<File?> Function() onPickVideoFallback;
  final Future<File?> Function() onPickPhotoFallback;
  final Future<void> Function(File file) onAddVideoToTimeline;
  final Future<void> Function(File file) onOpenPhotoEditor;

  const _ZapCutMediaTabsSheet({
    required this.initialTab,
    this.startInExplore = false,
    this.initialCategory = 'Clips',
    this.initialSubFilter = 'All',
    required this.logoWidget,
    this.onExploreStateChanged,
    required this.onPickVideoFallback,
    required this.onPickPhotoFallback,
    required this.onAddVideoToTimeline,
    required this.onOpenPhotoEditor,
  });

  @override
  State<_ZapCutMediaTabsSheet> createState() => _ZapCutMediaTabsSheetState();
}

class _ZapCutMediaTabsSheetState extends State<_ZapCutMediaTabsSheet> {
  late String _section;
  late String _mediaFilter;
  late String _selectedCategory;
  late String _selectedSubFilter;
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
    _section = widget.startInExplore ? 'EXPLORE' : 'MY_VAULT';
    _mediaFilter = widget.initialTab;
    _selectedCategory = widget.initialCategory;
    _selectedSubFilter = widget.initialSubFilter;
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
                            widget.onExploreStateChanged?.call(
                                _selectedCategory, _selectedSubFilter);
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
                              widget.onExploreStateChanged?.call(
                                  _selectedCategory, _selectedSubFilter);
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
                                  onBackToExplore: () {
                                    widget.onExploreStateChanged?.call(
                                        item.category, item.subTag);
                                    setState(() {
                                      _section = 'EXPLORE';
                                      _selectedCategory = item.category;
                                      _selectedSubFilter = 'All';
                                    });
                                  },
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

class _SectionPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SectionPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFFC700) : const Color(0xFF24232C),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _ZapCutAudioPickerSheet extends StatefulWidget {
  final String initialTab;
  final List<_ZapCutAudioTrack> featuredSongs;
  final List<_ZapCutAudioTrack> hindiSongs;
  final List<_ZapCutAudioTrack> effectsSongs;
  final Future<bool> Function(_ZapCutAudioTrack track) onPreviewTrack;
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
      sourceList = widget.hindiSongs
          .where((t) =>
              _moodFilter == 'Hot' ||
              t.artist.toLowerCase().contains(_moodFilter.toLowerCase()))
          .toList();
      if (sourceList.isEmpty) sourceList = widget.hindiSongs;
    } else if (_activeTab == 'Effects') {
      sourceList = widget.effectsSongs;
    } else {
      sourceList = widget.featuredSongs
          .where((t) =>
              _moodFilter == 'Hot' ||
              t.artist.toLowerCase().contains(_moodFilter.toLowerCase()))
          .toList();
      if (sourceList.isEmpty) sourceList = widget.featuredSongs;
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
                                  if (isPlaying) {
                                    await widget.onPreviewTrack(song);
                                    if (mounted) {
                                      setState(() => _previewingId = null);
                                    }
                                    return;
                                  }
                                  final started =
                                      await widget.onPreviewTrack(song);
                                  if (mounted) {
                                    setState(() =>
                                        _previewingId = started ? song.id : null);
                                  }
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.16),
              const Color(0xFF121522).withValues(alpha: 0.92),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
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
