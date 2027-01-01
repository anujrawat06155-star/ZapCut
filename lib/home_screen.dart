import 'dart:async';
import 'dart:convert';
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
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

enum _StudioMode { hub, video, photo, collage }

class ExploreMediaItem {
  final String id;
  final String title;
  final String category;
  final String subTag;
  final String mediaType;
  final String durationLabel;
  final String previewUrl;
  final String? remoteUrl;

  const ExploreMediaItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subTag,
    required this.mediaType,
    required this.durationLabel,
    required this.previewUrl,
    this.remoteUrl,
  });

  factory ExploreMediaItem.fromJson(Map<String, dynamic> json) {
    return ExploreMediaItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Clips').toString(),
      subTag: (json['subTag'] ?? '').toString(),
      mediaType: (json['mediaType'] ?? 'photo').toString(),
      durationLabel: (json['durationLabel'] ?? '').toString(),
      previewUrl: (json['previewUrl'] ?? '').toString(),
      remoteUrl: json['remoteUrl']?.toString(),
    );
  }
}

class ExploreCatalogService {
  static const String catalogUrl =
      'https://raw.githubusercontent.com/anujrawat06155-star/ZapCut/main/catalog.json';

  static const Map<String, String> _headers = {
    'User-Agent': 'ZapCut-Android/1.0',
  };

  static Future<List<ExploreMediaItem>> fetchRemoteCatalog() async {
    final uri =
        Uri.parse('$catalogUrl?t=${DateTime.now().millisecondsSinceEpoch}');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(uri);
      _headers.forEach(req.headers.set);
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        throw Exception('Catalog HTTP ${res.statusCode}');
      }
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! List) {
        throw Exception('Invalid catalog.json format');
      }
      final List<ExploreMediaItem> parsed = [];
      for (final raw in decoded) {
        if (raw is Map) {
          final map = raw.map((k, v) => MapEntry(k.toString(), v));
          final item = ExploreMediaItem.fromJson(map);
          if (item.id.isNotEmpty) {
            parsed.add(item);
          }
        }
      }
      return parsed;
    } finally {
      client.close(force: true);
    }
  }

  static List<ExploreMediaItem> mergeCatalog({
    required List<ExploreMediaItem> remoteItems,
    required List<ExploreMediaItem> localFallback,
  }) {
    if (remoteItems.isEmpty) return localFallback;

    final seenIds = <String>{};
    final result = <ExploreMediaItem>[];

    for (final item in remoteItems) {
      if (seenIds.add(item.id)) result.add(item);
    }
    for (final item in localFallback) {
      if (seenIds.add(item.id)) result.add(item);
    }
    return result;
  }

  static Future<List<ExploreMediaItem>> loadMergedCatalog({
    required List<ExploreMediaItem> localFallback,
  }) async {
    try {
      final remote = await fetchRemoteCatalog();
      return mergeCatalog(remoteItems: remote, localFallback: localFallback);
    } catch (_) {
      return localFallback;
    }
  }

  static Widget _fallbackPoster(ExploreMediaItem item, VoidCallback onRetry) {
    final seed = item.id.hashCode.abs();
    const palettes = [
      [Color(0xFFFF512F), Color(0xFFDD2476)],
      [Color(0xFF1FA2FF), Color(0xFF12D8FA)],
      [Color(0xFF833AB4), Color(0xFFFD1D1D)],
      [Color(0xFF11998E), Color(0xFF38EF7D)],
      [Color(0xFFF7971E), Color(0xFFFFD200)],
      [Color(0xFF373B44), Color(0xFF4286F4)],
    ];
    final colors = palettes[seed % palettes.length];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.subTag.isNotEmpty ? item.subTag : item.category,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: InkWell(
              onTap: onRetry,
              child: const Icon(Icons.refresh, color: Colors.white70, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  static Widget poster(ExploreMediaItem item, VoidCallback onRetry) {
    final url = item.previewUrl.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url.isNotEmpty)
            Image.network(
              url,
              key: ValueKey('${item.id}_$url'),
              headers: _headers,
              cacheWidth: 540,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: const Color(0xFF1A1D26),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFFFC700),
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => _fallbackPoster(item, onRetry),
            )
          else
            _fallbackPoster(item, onRetry),
          if (item.mediaType == 'video')
            const Positioned(
              right: 8,
              top: 8,
              child: Icon(Icons.play_circle_fill,
                  color: Colors.white, size: 22),
            ),
        ],
      ),
    );
  }
}

Future<File> _materializeAssetToTemp(String assetPath, String fileName) async {
  final dir = await getTemporaryDirectory();
  final outFile = File('${dir.path}/$fileName');
  if (await outFile.exists() && await outFile.length() > 0) return outFile;
  final data = await rootBundle.load(assetPath);
  await outFile.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    flush: true,
  );
  return outFile;
}

class _ExploreClipItem {
  final String id;
  final String title;
  final String category;
  final String subTag;
  final String mediaType;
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

  ExploreMediaItem toMediaItem() => ExploreMediaItem(
        id: id,
        title: title,
        category: category,
        subTag: subTag,
        mediaType: mediaType,
        durationLabel: durationLabel,
        previewUrl: previewUrl ?? '',
        remoteUrl: remoteUrl,
      );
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

  static const List<String> _comedyStyles = [
    'Desi Office Twist',
    'Train Seat Drama',
    'Mummy Ka Reaction',
    'Cricket Gully Fail',
    'Friend Loan Excuse',
    'Shaadi Buffet War',
    'Auto Driver Roast',
    'WiFi Gone Panic',
  ];

  static const List<String> _remoteClipUrls = [
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/WeAreGoingOnBullrun.mp4',
  ];

  static const List<String> _remotePosterUrls = [
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerBlazes.jpg',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerEscapes.jpg',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerFun.jpg',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerJoyrides.jpg',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerMeltdowns.jpg',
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

  static String _buildPreviewUrl(int index,
      {String? category, String? subTag}) {
    final safeCat = (category ?? 'mix').toLowerCase().replaceAll(' ', '_');
    final safeSub = (subTag ?? 'all').toLowerCase().replaceAll(' ', '_');
    final seed = '${safeCat}_${safeSub}_$index'.hashCode.abs() % 100000;
    return 'https://picsum.photos/seed/zc_${safeCat}_$seed/720/1080';
  }

  static String? _buildRemoteUrl(int index, String mediaType,
      {String? category, String? subTag}) {
    if (mediaType != 'video') return null;
    final mix = index +
        (category?.hashCode.abs() ?? 0) +
        (subTag?.hashCode.abs() ?? 0);
    return _remoteClipUrls[mix % _remoteClipUrls.length];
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
      final style = _comedyStyles[i % _comedyStyles.length];
      final sec = 2 + (i % 7);
      list.add(
        _ExploreClipItem(
          id: 'clp_$i',
          title: '$lang • $style #${i + 1}',
          category: 'Clips',
          subTag: lang,
          mediaType: 'video',
          durationLabel: '0:0$sec',
          previewUrl: _buildPreviewUrl(i, category: 'Clips', subTag: lang),
          remoteUrl:
              _buildRemoteUrl(i, 'video', category: 'Clips', subTag: lang),
          gradientColors: _palettes[i % _palettes.length],
        ),
      );
    }

    final festList = festivalNames.where((f) => f != 'All').toList();
    for (int i = 0; i < festList.length * 12; i++) {
      final fest = festList[i % festList.length];
      final isPhoto = i % 3 == 0;
      final mediaType = isPhoto ? 'photo' : 'video';
      list.add(
        _ExploreClipItem(
          id: 'fst_$i',
          title:
              '$fest ${isPhoto ? 'Poster' : 'Reel Clip'} #${(i ~/ festList.length) + 1}',
          category: 'Festival',
          subTag: fest,
          mediaType: mediaType,
          durationLabel: isPhoto ? 'PHOTO' : '0:0${4 + (i % 5)}',
          previewUrl: _buildPreviewUrl(i + 1, category: 'Festival', subTag: fest),
          remoteUrl: _buildRemoteUrl(i + 1, mediaType,
              category: 'Festival', subTag: fest),
          gradientColors: _palettes[(i + 2) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 500; i++) {
      final isPhoto = i % 4 == 0;
      final mediaType = isPhoto ? 'photo' : 'video';
      final bgTag = 'BG ${(i % 25) + 1}';
      list.add(
        _ExploreClipItem(
          id: 'bg_$i',
          title: 'Design BG #${i + 1}',
          category: 'Background',
          subTag: bgTag,
          mediaType: mediaType,
          durationLabel: isPhoto ? 'PHOTO' : '0:0${5 + (i % 5)}',
          previewUrl:
              _buildPreviewUrl(i + 2, category: 'Background', subTag: bgTag),
          remoteUrl: _buildRemoteUrl(i + 2, mediaType,
              category: 'Background', subTag: bgTag),
          gradientColors: _palettes[(i + 3) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 500; i++) {
      final style = _comedyStyles[(i + 3) % _comedyStyles.length];
      final tag = i % 2 == 0 ? 'Reels' : 'Shorts';
      list.add(
        _ExploreClipItem(
          id: 'soc_$i',
          title: '$style Hook #${i + 1}',
          category: 'Social',
          subTag: tag,
          mediaType: 'video',
          durationLabel: '0:0${3 + (i % 5)}',
          previewUrl: _buildPreviewUrl(i + 3, category: 'Social', subTag: tag),
          remoteUrl:
              _buildRemoteUrl(i + 3, 'video', category: 'Social', subTag: tag),
          gradientColors: _palettes[(i + 5) % _palettes.length],
        ),
      );
    }

    final animals = animalTypes.where((a) => a != 'All').toList();
    for (int i = 0; i < 500; i++) {
      final animal = animals[i % animals.length];
      final isPhoto = i % 2 == 1;
      final mediaType = isPhoto ? 'photo' : 'video';
      list.add(
        _ExploreClipItem(
          id: 'zc_$i',
          title: '$animal ${isPhoto ? 'Image' : 'Clip'} #${i + 1}',
          category: 'ZapCut',
          subTag: animal,
          mediaType: mediaType,
          durationLabel: isPhoto ? 'IMG' : '0:0${4 + (i % 6)}',
          previewUrl:
              _buildPreviewUrl(i + 4, category: 'ZapCut', subTag: animal),
          remoteUrl: _buildRemoteUrl(i + 4, mediaType,
              category: 'ZapCut', subTag: animal),
          gradientColors: _palettes[(i + 6) % _palettes.length],
        ),
      );
    }

    for (int i = 0; i < 120; i++) {
      list.add(
        _ExploreClipItem(
          id: 'pic_$i',
          title: 'Frame Art #${i + 1}',
          category: 'Picture',
          subTag: 'Frame',
          mediaType: 'photo',
          durationLabel: 'PHOTO',
          previewUrl: _remotePosterUrls[i % _remotePosterUrls.length],
          gradientColors: _palettes[(i + 1) % _palettes.length],
        ),
      );
    }

    return list;
  }
}

class _ExplorePosterArtwork extends StatelessWidget {
  final _ExploreClipItem item;
  final VoidCallback? onRetry;

  const _ExplorePosterArtwork({required this.item, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final previewUrl = item.previewUrl?.trim() ?? '';
    if (previewUrl.isNotEmpty) {
      return ExploreCatalogService.poster(
        item.toMediaItem(),
        onRetry ?? () {},
      );
    }

    return ExploreCatalogService._fallbackPoster(
      item.toMediaItem(),
      onRetry ?? () {},
    );
  }
}

class _ClipPreviewModal extends StatefulWidget {
  final _ExploreClipItem item;
  final File? initialFile;
  final Future<File> Function(_ExploreClipItem item) ensureFile;
  final VoidCallback onAddToTimeline;
  final VoidCallback? onEditPhotoOnly;
  final VoidCallback onBackToExplore;

  const _ClipPreviewModal({
    required this.item,
    required this.initialFile,
    required this.ensureFile,
    required this.onAddToTimeline,
    this.onEditPhotoOnly,
    required this.onBackToExplore,
  });

  @override
  State<_ClipPreviewModal> createState() => _ClipPreviewModalState();
}

class _ClipPreviewModalState extends State<_ClipPreviewModal> {
  VideoPlayerController? _ctrl;
  File? _mediaFile;
  bool _loading = true;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    unawaited(_initMedia());
  }

  Future<void> _initMedia() async {
    try {
      if (widget.item.mediaType == 'video' &&
          widget.item.remoteUrl != null &&
          widget.item.remoteUrl!.isNotEmpty) {
        final ctrl = VideoPlayerController.networkUrl(
          Uri.parse(widget.item.remoteUrl!),
        );
        await ctrl.initialize().timeout(const Duration(seconds: 6));
        await ctrl.setLooping(true);
        await ctrl.setVolume(0);
        await ctrl.play();
        if (!mounted) {
          await ctrl.dispose();
          return;
        }
        setState(() {
          _ctrl = ctrl;
          _loading = false;
        });
        return;
      }

      final file = widget.initialFile ??
          await widget.ensureFile(widget.item).timeout(
                const Duration(seconds: 6),
              );
      if (!mounted) return;
      _mediaFile = file;

      if (widget.item.mediaType == 'video' &&
          file.path.toLowerCase().endsWith('.mp4')) {
        final ctrl = VideoPlayerController.file(file);
        await ctrl.initialize().timeout(const Duration(seconds: 5));
        await ctrl.setLooping(true);
        await ctrl.setVolume(0);
        await ctrl.play();
        if (!mounted) {
          await ctrl.dispose();
          return;
        }
        _ctrl = ctrl;
        if (mounted) setState(() => _loading = false);
        return;
      }
    } catch (_) {
      _statusNote = 'Local asset preview';
    }

    if (widget.item.mediaType == 'video') {
      try {
        final fallbackClip = await _materializeAssetToTemp(
          'fallback_clip.mp4',
          'zapcut_fallback_clip.mp4',
        );
        final ctrl = VideoPlayerController.file(fallbackClip);
        await ctrl.initialize().timeout(const Duration(seconds: 5));
        await ctrl.setLooping(true);
        await ctrl.setVolume(0);
        await ctrl.play();
        if (!mounted) {
          await ctrl.dispose();
          return;
        }
        _mediaFile = fallbackClip;
        _ctrl = ctrl;
        _statusNote = null;
      } catch (_) {}
    }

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
        title: Text(item.title, style: const TextStyle(fontSize: 14)),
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
          if (_statusNote != null)
            Container(
              width: double.infinity,
              color: Colors.amber.withValues(alpha: 0.14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                _statusNote!,
                style: const TextStyle(color: Colors.amber, fontSize: 11),
              ),
            ),
          Expanded(
            child: Center(
              child: _loading
                  ? _ExplorePosterArtwork(
                      item: item, onRetry: () => setState(() {}))
                  : (_ctrl != null && _ctrl!.value.isInitialized)
                      ? KeyedSubtree(
                          key: ValueKey('${item.id}_${item.remoteUrl}'),
                          child: AspectRatio(
                            aspectRatio: _ctrl!.value.aspectRatio > 0
                                ? _ctrl!.value.aspectRatio
                                : 16 / 9,
                            child: VideoPlayer(_ctrl!),
                          ),
                        )
                      : (_mediaFile != null && _mediaFile!.existsSync())
                          ? Image.file(_mediaFile!, fit: BoxFit.contain)
                          : _ExplorePosterArtwork(
                              item: item, onRetry: () => setState(() {})),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onBackToExplore();
                    },
                    icon: const Icon(Icons.explore_outlined, size: 17),
                    label: const Text('Explore',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  if (item.mediaType == 'photo' &&
                      widget.onEditPhotoOnly != null) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        side: const BorderSide(color: Color(0xFF38BDF8)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onEditPhotoOnly!();
                      },
                      child: const Text('Photo Edit',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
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
    if (widget.item.id != oldWidget.item.id ||
        widget.item.remoteUrl != oldWidget.item.remoteUrl) {
      unawaited(_stopMiniPreview());
      if (widget.isPreviewActive) {
        unawaited(_startMiniPreview());
      }
      return;
    }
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
      await ctrl.initialize().timeout(const Duration(seconds: 5));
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
                    KeyedSubtree(
                      key: ValueKey('${item.id}_${item.remoteUrl}'),
                      child: FittedBox(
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
                      ),
                    )
                  else
                    _ExplorePosterArtwork(
                        item: item, onRetry: () => setState(() {})),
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
                              border:
                                  Border.all(color: Colors.white70, width: 1),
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
                                  ? Icons.add_photo_alternate
                                  : (widget.isDownloaded
                                      ? Icons.edit
                                      : Icons.download),
                              size: 14,
                            ),
                      label: Text(
                        item.mediaType == 'photo'
                            ? 'Add to Timeline'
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

  static List<_ZapCutAudioTrack> buildEnglishSongs() => List.generate(24, (i) {
        final base = _englishTitles[i % _englishTitles.length];
        final genre = _englishGenres[i % _englishGenres.length];
        final sec = 135 + ((i * 11) % 90);
        return _ZapCutAudioTrack(
          id: 'eng_$i',
          title: i < _englishTitles.length ? base : '$base Vol ${i + 1}',
          artist:
              '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
          category: 'Featured',
          streamUrl: _sampleUrls[i % _sampleUrls.length],
          duration: Duration(seconds: sec),
        );
      });

  static List<_ZapCutAudioTrack> buildHindiSongs() => List.generate(24, (i) {
        final base = _hindiTitles[i % _hindiTitles.length];
        final genre = _hindiGenres[i % _hindiGenres.length];
        final sec = 150 + ((i * 13) % 85);
        return _ZapCutAudioTrack(
          id: 'hin_$i',
          title: i < _hindiTitles.length ? base : '$base Part ${i + 1}',
          artist:
              '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')} • $genre',
          category: 'Hindi Song',
          streamUrl: _sampleUrls[(i + 2) % _sampleUrls.length],
          duration: Duration(seconds: sec),
        );
      });

  static List<_ZapCutAudioTrack> buildEffectsList() => List.generate(18, (i) {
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
    final folders = [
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
              title: fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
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
  final bool isImageClip;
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
    this.isImageClip = false,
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
    bool? isImageClip,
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
      isImageClip: isImageClip ?? this.isImageClip,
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
  Timer? _imageClipTimer;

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
    _RatioOption(label: '9:16', shortTag: '9:16', ratio: 9 / 16, exportWidth: 720, exportHeight: 1280),
    _RatioOption(label: '16:9', shortTag: '16:9', ratio: 16 / 9, exportWidth: 1280, exportHeight: 720),
    _RatioOption(label: '1:1', shortTag: '1:1', ratio: 1 / 1, exportWidth: 1080, exportHeight: 1080),
    _RatioOption(label: '4:5', shortTag: '4:5', ratio: 4 / 5, exportWidth: 864, exportHeight: 1080),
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
    _BackgroundPreset(name: 'Dark', colors: [Color(0xFF0A0B0E), Color(0xFF141720)]),
    _BackgroundPreset(name: 'Sunset', colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
    _BackgroundPreset(name: 'Ocean', colors: [Color(0xFF1FA2FF), Color(0xFF12D8FA)]),
    _BackgroundPreset(name: 'Violet', colors: [Color(0xFF833AB4), Color(0xFFFD1D1D)]),
  ];

  static const List<String> _stickerPacks = ['😂', '🔥', '⚡', '👑', '🎯', '❤️', '🚀', '🏏'];

  static const List<_ToolButtonSpec> _mainVideoTools = [
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note),
    _ToolButtonSpec(id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined),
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
    _ToolButtonSpec(id: 'Animation', label: 'Animation', icon: Icons.animation),
    _ToolButtonSpec(id: 'AI Cut', label: 'AI Cut', icon: Icons.auto_fix_high),
    _ToolButtonSpec(id: 'Voice', label: 'Voice', icon: Icons.record_voice_over),
    _ToolButtonSpec(id: 'Replace', label: 'Replace', icon: Icons.swap_horiz),
    _ToolButtonSpec(id: 'Voice Effect', label: 'Voice FX', icon: Icons.graphic_eq),
    _ToolButtonSpec(id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all_outlined),
    _ToolButtonSpec(id: 'Rotate', label: 'Rotate', icon: Icons.rotate_90_degrees_cw),
    _ToolButtonSpec(id: 'Flip', label: 'Flip', icon: Icons.flip),
    _ToolButtonSpec(id: 'Freeze', label: 'Freeze', icon: Icons.ac_unit),
    _ToolButtonSpec(id: 'Capture', label: 'Capture', icon: Icons.camera_alt),
    _ToolButtonSpec(id: 'Reverse', label: 'Reverse', icon: Icons.fast_rewind),
    _ToolButtonSpec(id: 'Crop', label: 'Crop', icon: Icons.crop),
    _ToolButtonSpec(id: 'Switch', label: 'Switch', icon: Icons.sync),
    _ToolButtonSpec(id: 'Enhance', label: 'Enhance', icon: Icons.hd),
    _ToolButtonSpec(id: 'Stabilizer', label: 'Stabilize', icon: Icons.vibration),
    _ToolButtonSpec(id: 'Cutout', label: 'Cutout', icon: Icons.person_remove),
    _ToolButtonSpec(id: 'Mask', label: 'Mask', icon: Icons.gradient),
  ];

  static const List<_ToolButtonSpec> _audioTopFourTools = [
    _ToolButtonSpec(id: 'Music', label: 'Music+', icon: Icons.library_music, accentColor: Color(0xFFB57BFF)),
    _ToolButtonSpec(id: 'Effects', label: 'Effects+', icon: Icons.auto_awesome_motion, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Record', label: 'Record+', icon: Icons.mic, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'AI Speech', label: 'AI Speech', icon: Icons.spatial_audio_off, accentColor: Colors.orangeAccent),
  ];

  static const List<_ToolButtonSpec> _audioModeTools = [
    _ToolButtonSpec(id: 'Music', label: 'Music+', icon: Icons.library_music, accentColor: Color(0xFFB57BFF)),
    _ToolButtonSpec(id: 'Effects', label: 'Effects+', icon: Icons.auto_awesome_motion, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Record', label: 'Record+', icon: Icons.mic, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'AI Speech', label: 'AI Speech', icon: Icons.spatial_audio_off, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Edit', label: 'Edit', icon: Icons.edit),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline),
    _ToolButtonSpec(id: 'Pick', label: 'Pick...', icon: Icons.audiotrack),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(id: 'Voice Enhance', label: 'Enhance', icon: Icons.tune),
    _ToolButtonSpec(id: 'EQ', label: 'EQ', icon: Icons.equalizer),
    _ToolButtonSpec(id: 'Beat', label: 'Beat', icon: Icons.album),
    _ToolButtonSpec(id: 'Voice Effect', label: 'Voice FX', icon: Icons.record_voice_over),
    _ToolButtonSpec(id: 'Denoise', label: 'Denoise', icon: Icons.noise_control_off),
    _ToolButtonSpec(id: 'Loop', label: 'Loop', icon: Icons.repeat),
    _ToolButtonSpec(id: 'Move Here', label: 'Move Here', icon: Icons.open_with),
    _ToolButtonSpec(id: 'Edit Tracks', label: 'Edit Tracks', icon: Icons.checklist),
    _ToolButtonSpec(id: 'Copy', label: 'Copy', icon: Icons.content_copy),
    _ToolButtonSpec(id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all_outlined),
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
        errorBuilder: (_, __, ___) =>
            Icon(Icons.flash_on, color: Colors.amber, size: size),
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

  _EditorSnapshot _captureSnapshot() => _EditorSnapshot(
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
      final i =
          _addedAudioTracks.indexWhere((t) => t.id == _selectedAudioTrackId);
      if (i != -1) return i;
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

  double _effectivePlayerGain() =>
      (_isCurrentClipMuted || _volumePercent <= 0.0)
          ? 0.0
          : (_volumePercent / 100.0).clamp(0.0, 1.0);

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
    if (_segments.isNotEmpty) await _startPlaybackFromCurrentState();
  }

  void _startImageClipTickerIfNeeded(int segIndex) {
    _imageClipTimer?.cancel();
    if (segIndex < 0 || segIndex >= _segments.length) return;
    final seg = _segments[segIndex];
    if (!seg.isImageClip) return;

    _imageClipTimer = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted || !_isPlayingUi || _isDraggingTimeline) {
        t.cancel();
        return;
      }
      final segStart = _timelineOffsetOfSegmentStart(segIndex);
      final nextMs = _cursorMs + (50.0 * _effectiveSpeed());
      if (nextMs >= segStart + seg.durationMs) {
        t.cancel();
        _advanceToNextSegmentOrStop(segIndex);
      } else {
        setState(() => _cursorMs = nextMs);
      }
    });
  }

  Future<void> _startPlaybackFromCurrentState() async {
    if (_segments.isEmpty) return;
    _imageClipTimer?.cancel();
    _hideMuteAfterNaturalEnd = false;
    final loc = _locateAtTimeline(_cursorMs);
    final seg = _segments[loc.index];

    if (seg.isImageClip || seg.isBlank || seg.file == null) {
      await _controller?.pause();
      if (mounted) setState(() => _isPlayingUi = true);
      _startImageClipTickerIfNeeded(loc.index);
      await _syncAudioWithTimeline(shouldPlay: true);
      return;
    }

    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      if (mounted) setState(() => _isPlayingUi = true);
      _startImageClipTickerIfNeeded(loc.index);
      return;
    }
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
    if (nextSeg.isImageClip || nextSeg.isBlank || nextSeg.file == null) return;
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
      final s = await FFmpegKit.execute(
          '-y -f lavfi -i "sine=frequency=440:duration=4" -c:a aac ${_escapeFfArg(outPath)}');
      if (ReturnCode.isSuccess(await s.getReturnCode()) &&
          File(outPath).existsSync()) {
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
    await _audioPlayer
        .setReleaseMode(track.loop ? ReleaseMode.loop : ReleaseMode.stop);

    if (track.filePath != null && File(track.filePath!).existsSync()) {
      try {
        await _audioPlayer.play(DeviceFileSource(track.filePath!),
            position: position ?? Duration.zero);
        return true;
      } catch (_) {}
    }
    if (track.streamUrl != null && track.streamUrl!.isNotEmpty) {
      try {
        await _audioPlayer
            .play(UrlSource(track.streamUrl!),
                position: position ?? Duration.zero)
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
      final started = await _playTrackSource(activeTrack,
          position: Duration(milliseconds: offsetMs));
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
    final started = await _playTrackSource(track);
    if (mounted) {
      setState(() {
        _playingTrackId = started ? track.id : null;
        _isAudioPlaying = started;
      });
    }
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
    await _playTrackSource(track);
  }

  Future<void> _openAudioScreen({String? startTab}) async {
    await _audioPlayer.stop();
    final chosen = await showModalBottomSheet<_ZapCutAudioTrack>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141519),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _ZapCutAudioPickerSheet(
        initialTab: startTab ?? _audioTab,
        featuredSongs: _featuredSongs,
        hindiSongs: _hindiSongs,
        effectsSongs: _soundEffects,
        onPreviewTrack: _toggleTrackPreview,
        onPickFromFiles: () async {
          final res = await FilePicker.platform.pickFiles(type: FileType.audio);
          final p = res?.files.single.path;
          if (p == null) return null;
          return _ZapCutAudioTrack(
            id: 'picked_${DateTime.now().microsecondsSinceEpoch}',
            title: res!.files.single.name.replaceAll(RegExp(r'\.[^.]+$'), ''),
            artist: 'My Music',
            category: 'My Music',
            filePath: p,
          );
        },
        onExtractFromVideo: () async {
          final vid = await _picker.pickVideo(source: ImageSource.gallery);
          if (vid == null) return null;
          final dir = await getTemporaryDirectory();
          _extractCounter++;
          final out =
              '${dir.path}/ZapCut_Extract_${_extractCounter}_${DateTime.now().millisecondsSinceEpoch}.m4a';
          final s = await FFmpegKit.execute(
              '-y -i ${_escapeFfArg(vid.path)} -vn -c:a aac ${_escapeFfArg(out)}');
          if (ReturnCode.isSuccess(await s.getReturnCode()) &&
              File(out).existsSync()) {
            return _ZapCutAudioTrack(
              id: 'ext_${DateTime.now().microsecondsSinceEpoch}',
              title: 'Extract $_extractCounter',
              artist: 'Extracted',
              category: 'Extracted',
              filePath: out,
            );
          }
          return null;
        },
      ),
    );
    if (chosen != null) {
      await _addTrackToTimeline(chosen,
          isExtracted: chosen.category == 'Extracted');
    }
  }

  Future<void> _extractFirstFrameInstant(File videoFile) async {
    final key = videoFile.path;
    if (_instantFirstFrameCache.containsKey(key) ||
        _extractingFirstFramePaths.contains(key)) return;
    _extractingFirstFramePaths.add(key);
    try {
      final tempDir = await getTemporaryDirectory();
      final outPath = '${tempDir.path}/zc_f1_${key.hashCode.abs()}.jpg';
      final s = await FFmpegKit.execute(
          '-y -noaccurate_seek -ss 0 -i ${_escapeFfArg(key)} -frames:v 1 -vf "scale=96:112:force_original_aspect_ratio=increase,crop=96:112" -q:v 8 ${_escapeFfArg(outPath)}');
      if (ReturnCode.isSuccess(await s.getReturnCode()) &&
          File(outPath).existsSync() &&
          mounted) {
        setState(() => _instantFirstFrameCache[key] = File(outPath));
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
        _extractingThumbPaths.contains(key)) return;
    _extractingThumbPaths.add(key);
    try {
      final tempDir = await getTemporaryDirectory();
      final prefix = 'zc_th_${key.hashCode.abs()}';
      final outPattern = '${tempDir.path}/${prefix}_%02d.jpg';
      final s = await FFmpegKit.execute(
          '-y -i ${_escapeFfArg(key)} -vf "fps=2.0,scale=88:104:force_original_aspect_ratio=increase,crop=88:104" -q:v 8 ${_escapeFfArg(outPattern)}');
      if (ReturnCode.isSuccess(await s.getReturnCode())) {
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

  Future<void> _toggleMuteCurrentClip() async {
    if (_segments.isEmpty) return;
    _pushUndoSnapshot();
    final seg = _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
    setState(() => seg.isMuted = !seg.isMuted);
    await _controller?.setVolume(_effectivePlayerGain());
    _showStatusBanner(seg.isMuted ? 'Clip Muted' : 'Clip Unmuted');
  }

  void _flashPlayIndicator() {
    _centerPlayTimer?.cancel();
    setState(() => _showCenterPlayIndicator = true);
    _centerPlayTimer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _showCenterPlayIndicator = false);
    });
  }

  Future<void> _togglePlayPauseVideo({bool showIndicator = false}) async {
    if (_segments.isEmpty) {
      await _addVideoClip();
      return;
    }
    if (showIndicator) _flashPlayIndicator();
    final ctrl = _controller;
    if (_isPlayingUi ||
        (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying)) {
      _imageClipTimer?.cancel();
      await ctrl?.pause();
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
    return '${(totalSec ~/ 60).toString().padLeft(2, '0')}:${(totalSec % 60).toStringAsFixed(1).padLeft(4, '0')}';
  }

  String _formatRulerSec(double ms) {
    final totalSec = (ms / 1000).clamp(0, 359999).floor();
    return '${(totalSec ~/ 60).toString().padLeft(2, '0')}:${(totalSec % 60).toString().padLeft(2, '0')}';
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
        return (
          index: i,
          localMs: (seg.startMs + offsetInSeg)
              .clamp(seg.startMs, seg.endMs)
              .toDouble()
        );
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

  Future<void> _ensureControllerForSegment(int index,
      {double? seekLocalMs}) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];
    if (seg.isImageClip || seg.isBlank || seg.file == null) return;

    final segGain = (seg.isMuted || _volumePercent <= 0.0)
        ? 0.0
        : (_volumePercent / 100.0).clamp(0.0, 1.0);
    if (_loadedFilePath == seg.file!.path &&
        _controller != null &&
        _controller!.value.isInitialized) {
      await _controller!.setVolume(segGain);
      await _controller!.setPlaybackSpeed(_effectiveSpeed());
      if (seekLocalMs != null) {
        final targetMs = seekLocalMs.clamp(seg.startMs, seg.endMs).round();
        if ((_controller!.value.position.inMilliseconds - targetMs).abs() >
            45) {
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

    try {
      final ctrl = VideoPlayerController.file(seg.file!);
      await ctrl.initialize().timeout(const Duration(seconds: 6));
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
      await _controller?.seekTo(Duration(
          milliseconds: (seekLocalMs ?? seg.startMs)
              .clamp(seg.startMs, seg.endMs)
              .round()));
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _onPlayerTick() {
    if (!mounted ||
        _isDraggingTimeline ||
        _isSeekingNow ||
        _pendingSeekMs != null ||
        _isAdvancingSegment ||
        _controller == null ||
        !_controller!.value.isInitialized) return;
    if (!_controller!.value.isPlaying) {
      if (_isPlayingUi) setState(() => _isPlayingUi = false);
      return;
    }
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    if (seg.isImageClip) return;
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

  void _advanceToNextSegmentOrStop(int currentIdx) {
    if (_isAdvancingSegment) return;
    _isAdvancingSegment = true;
    _imageClipTimer?.cancel();
    final wasPlaying = _isPlayingUi || (_controller?.value.isPlaying ?? false);
    if (currentIdx + 1 < _segments.length) {
      final nextIdx = currentIdx + 1;
      setState(() {
        _selectedSegmentIndex = nextIdx;
        _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
        _hideMuteAfterNaturalEnd = false;
        _isPlayingUi = wasPlaying;
      });
      unawaited(() async {
        try {
          final nextSeg = _segments[nextIdx];
          if (nextSeg.isImageClip) {
            await _controller?.pause();
            if (wasPlaying) _startImageClipTickerIfNeeded(nextIdx);
          } else {
            await _ensureControllerForSegment(nextIdx,
                seekLocalMs: nextSeg.startMs);
            if (wasPlaying) await _controller?.play();
          }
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

  Future<void> _addMediaFileToTimeline(File file,
      {bool isImage = false}) async {
    if (!mounted || !await file.exists()) return;
    final defaultDurMs = isImage ? 4000.0 : 5000.0;
    final newSeg = _ClipSegment(
      id: 'seg_${DateTime.now().microsecondsSinceEpoch}',
      file: file,
      isImageClip: isImage,
      sourceDurationMs: defaultDurMs,
      startMs: 0.0,
      endMs: defaultDurMs,
    );
    if (isImage) {
      _instantFirstFrameCache[file.path] = file;
      await _controller?.pause();
      _loadedFilePath = null;
    } else {
      unawaited(_extractFirstFrameInstant(file));
      unawaited(_extractClipThumbnailsIfNeeded(file));
    }
    _pushUndoSnapshot();
    _imageClipTimer?.cancel();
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
    _showStatusBanner(isImage ? 'Photo added to timeline' : 'Video added');
    if (!isImage) {
      try {
        final tempCtrl = VideoPlayerController.file(file);
        await tempCtrl.initialize().timeout(const Duration(seconds: 5));
        final rawMs = tempCtrl.value.duration.inMilliseconds;
        final realDurMs =
            rawMs > 0 ? rawMs.clamp(1000, 3600000).toDouble() : defaultDurMs;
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
      await _ensureControllerForSegment(insertIndex, seekLocalMs: 0.0);
      await _controller?.pause();
    }
  }

  Future<void> _openZapCutGalleryPicker({
    String initialTab = 'VIDEO',
    bool startInExplore = false,
  }) async {
    if (_isPickingVideo) return;
    _isPickingVideo = true;
    final shouldStartExplore = startInExplore || _reopenExploreOnReturn;
    _reopenExploreOnReturn = false;
    try {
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
          onAddVideoToTimeline: (f) => _addMediaFileToTimeline(f, isImage: false),
          onAddPhotoToTimeline: (f) => _addMediaFileToTimeline(f, isImage: true),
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
    } finally {
      _isPickingVideo = false;
    }
  }

  void _returnToExploreDirectly() {
    _reopenExploreOnReturn = true;
    setState(() => _mode = _StudioMode.hub);
    unawaited(_openZapCutGalleryPicker(initialTab: 'VIDEO', startInExplore: true));
  }

  Future<void> _addVideoClip() async =>
      _openZapCutGalleryPicker(initialTab: 'VIDEO');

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
    _imageClipTimer?.cancel();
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
    if (!seg.isImageClip && !seg.isBlank && seg.file != null) {
      _scrubSeekDebounce = Timer(const Duration(milliseconds: 80), () {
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
    _imageClipTimer?.cancel();
    await _controller?.pause();
    await _audioPlayer.pause();
    final seg = _segments[index];
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = _timelineOffsetOfSegmentStart(index);
      _hideMuteAfterNaturalEnd = false;
      _isInAudioMode = false;
      _activeAudioSubTool = '';
      _isPlayingUi = false;
    });
    if (!seg.isImageClip) {
      await _ensureControllerForSegment(index, seekLocalMs: seg.startMs);
    }
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) return;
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
        endMs: cutLocalMs);
    final secondPart = seg.copyWith(
        id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
        startMs: cutLocalMs);
    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx) + firstPart.durationMs;
    });
    _showStatusBanner('Split Done (${_segments.length} clips)');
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
    }
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

  Future<void> _exportVideo() async {
    if (_segments.isEmpty || _isSaving) return;
    _imageClipTimer?.cancel();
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
        if (seg.isImageClip && seg.file != null) {
          cmd =
              '-y -loop 1 -i ${_escapeFfArg(seg.file!.path)} -f lavfi -i anullsrc=r=44100:cl=stereo -t $durSec -vf "scale=$w:$h:force_original_aspect_ratio=decrease,pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p" -r $_selectedExportFps -c:v libx264 -preset ultrafast -crf 24 -c:a aac -shortest ${_escapeFfArg(partPath)}';
        } else if (seg.isBlank || seg.file == null) {
          cmd =
              '-y -f lavfi -i color=c=black:s=${w}x${h}:r=$_selectedExportFps:d=$durSec -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        } else {
          final ssSec = (seg.startMs / 1000.0).toStringAsFixed(2);
          final segMuted = seg.isMuted || _volumePercent <= 0.0;
          final gain = (_volumePercent / 100.0).clamp(0.0, 2.0);
          final audioArg =
              segMuted ? ' -an' : ' -af volume=${gain.toStringAsFixed(2)}';
          cmd =
              '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(seg.file!.path)} -vf "scale=$w:$h:force_original_aspect_ratio=decrease,pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p" -r $_selectedExportFps$audioArg -c:v libx264 -preset ultrafast -crf 24 ${_escapeFfArg(partPath)}';
        }
        final s = await FFmpegKit.execute(cmd);
        if (ReturnCode.isSuccess(await s.getReturnCode()) &&
            File(partPath).existsSync()) {
          renderedParts.add(partPath);
        }
      }
      if (renderedParts.isNotEmpty) {
        final outPath = renderedParts.length == 1
            ? renderedParts.first
            : await _concatParts(tempDir, renderedParts);
        if (outPath != null && File(outPath).existsSync()) {
          await Gal.putVideo(outPath);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Video gallery mein save ho gayi!')));
        }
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

  Future<String?> _concatParts(Directory tempDir, List<String> parts) async {
    final listFile = File(
        '${tempDir.path}/ZapCut_concat_${DateTime.now().millisecondsSinceEpoch}.txt');
    await listFile.writeAsString(
        parts.map((p) => "file '${p.replaceAll("'", "'\\''")}'").join('\n'));
    final merged =
        '${tempDir.path}/ZapCut_merged_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final s = await FFmpegKit.execute(
        '-y -f concat -safe 0 -i ${_escapeFfArg(listFile.path)} -c copy ${_escapeFfArg(merged)}');
    return (ReturnCode.isSuccess(await s.getReturnCode()) &&
            File(merged).existsSync())
        ? merged
        : parts.first;
  }

  Future<Uint8List?> _captureBoundaryPng(GlobalKey key,
      {double pixelRatio = 2.0}) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _saveEditedPhoto() async {
    if (_photoFile == null || _isSavingPhoto) return;
    setState(() => _isSavingPhoto = true);
    try {
      final bytes = await _captureBoundaryPng(_photoBoundaryKey);
      if (bytes != null && mounted) {
        await Gal.putImageBytes(bytes,
            name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}');
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo gallery mein save ho gayi!')));
      }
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
      if (bytes != null && mounted) {
        await Gal.putImageBytes(bytes,
            name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}');
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Collage gallery mein save ho gayi!')));
      }
    } finally {
      if (mounted) setState(() => _isSavingCollage = false);
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _centerPlayTimer?.cancel();
    _scrubSeekDebounce?.cancel();
    _imageClipTimer?.cancel();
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
    final filter =
        _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];
    final seg = _currentSegment;

    Widget mediaWidget;
    if (seg != null &&
        seg.isImageClip &&
        seg.file != null &&
        seg.file!.existsSync()) {
      mediaWidget =
          Image.file(seg.file!, fit: BoxFit.contain, gaplessPlayback: true);
    } else if (seg != null && seg.isBlank) {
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
          child: SizedBox(width: w, height: h, child: VideoPlayer(_controller!)));
      vp = _fitMode
          ? FittedBox(fit: BoxFit.contain, child: vp)
          : SizedBox.expand(child: FittedBox(fit: BoxFit.cover, child: vp));
      vp = Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(
              _flipHorizontal ? -1.0 : 1.0, _flipVertical ? -1.0 : 1.0, 1.0),
          child: vp);
      mediaWidget = RotatedBox(quarterTurns: _quarterTurns, child: vp);
    } else {
      final firstFrame = (seg != null && seg.file != null)
          ? _instantFirstFrameCache[seg.file!.path]
          : null;
      mediaWidget = (firstFrame != null && firstFrame.existsSync())
          ? Image.file(firstFrame, fit: BoxFit.contain, gaplessPlayback: true)
          : Container(
              decoration:
                  BoxDecoration(gradient: LinearGradient(colors: bg.colors)),
              child: const Center(
                  child: Text('Tap Explore or Play',
                      style: TextStyle(color: Colors.white70, fontSize: 12))),
            );
    }
    if (filter.matrix != null) {
      mediaWidget = ColorFiltered(
          colorFilter: ColorFilter.matrix(filter.matrix!), child: mediaWidget);
    }

    return SizedBox.expand(
      child: Center(
        child: AspectRatio(
          aspectRatio: _selectedRatio.ratio,
          child: RepaintBoundary(
            key: _canvasBoundaryKey,
            child: LayoutBuilder(
              builder: (context, box) => GestureDetector(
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
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(_lastActionBanner,
                                  style: const TextStyle(
                                      color: Colors.amber,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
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
                            onPanUpdate: (d) => setState(() {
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
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: sel
                                  ? BoxDecoration(
                                      border: Border.all(
                                          color: Colors.amber, width: 1.2),
                                      borderRadius: BorderRadius.circular(4))
                                  : null,
                              child: Text(ov.content,
                                  style: TextStyle(
                                      color: ov.color,
                                      fontSize: ov.fontSize,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        );
                      }),
                      if (_showCenterPlayIndicator)
                        Center(
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                shape: BoxShape.circle),
                            child: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 30),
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
    );
  }

  Widget _buildAudioSubToolPanel() {
    if (!_isInAudioMode || _activeAudioSubTool.isEmpty) {
      return const SizedBox.shrink();
    }
    final track = _selectedAudioTrack;
    Widget panelBody;
    if (_activeAudioSubTool == 'Volume') {
      final v = track?.volumePercent ?? _bgMusicVolumePercent;
      panelBody = Row(
        children: [
          const Icon(Icons.volume_up, color: Colors.white70, size: 18),
          Expanded(
            child: Slider(
              value: v.clamp(0.0, 200.0),
              min: 0.0,
              max: 200.0,
              activeColor: Colors.white,
              onChanged: (val) async {
                _bgMusicVolumePercent = val;
                if (track != null) {
                  _updateSelectedTrack((t) => t.copyWith(volumePercent: val));
                }
                await _audioPlayer.setVolume((val / 100.0).clamp(0.0, 1.0));
              },
            ),
          ),
          Text('${v.round()}',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      );
    } else if (_activeAudioSubTool == 'Speed' && track != null) {
      panelBody = Row(
        children: [
          Text('Speed ${track.speed.toStringAsFixed(1)}x',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
          Expanded(
            child: Slider(
              value: track.speed.clamp(0.5, 2.0),
              min: 0.5,
              max: 2.0,
              onChanged: (val) async {
                _updateSelectedTrack((t) => t.copyWith(speed: val));
                await _audioPlayer.setPlaybackRate(val);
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
                      onSelected: (_) => _updateSelectedTrack(
                          (t) => t.copyWith(voiceEffect: vx)),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeAudioSubTool == 'Denoise' && track != null) {
      panelBody = Row(children: [
        const Text('Denoise',
            style: TextStyle(color: Colors.white, fontSize: 12)),
        Switch(
            value: track.denoise,
            onChanged: (v) =>
                _updateSelectedTrack((t) => t.copyWith(denoise: v))),
      ]);
    } else if (_activeAudioSubTool == 'Voice Enhance' && track != null) {
      panelBody = Row(children: [
        const Text('Voice Enhance',
            style: TextStyle(color: Colors.white, fontSize: 12)),
        Switch(
            value: track.voiceEnhance,
            onChanged: (v) =>
                _updateSelectedTrack((t) => t.copyWith(voiceEnhance: v))),
      ]);
    } else if (_activeAudioSubTool == 'Edit' && track != null) {
      panelBody = Row(children: [
        Expanded(
            child: Text(track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12))),
        TextButton(
          onPressed: () {
            _updateSelectedTrack((t) => t.copyWith(
                startOffset: Duration(milliseconds: _cursorMs.round())));
            setState(() => _activeAudioSubTool = '');
          },
          child: const Text('Snap to Cursor',
              style: TextStyle(color: Colors.amber, fontSize: 11)),
        ),
      ]);
    } else {
      panelBody = Text('Audio Tool: $_activeAudioSubTool',
          style: const TextStyle(color: Colors.white70, fontSize: 12));
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: const Color(0xFF14161D),
      child: Row(children: [
        Expanded(child: panelBody),
        IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _activeAudioSubTool = ''),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16)),
      ]),
    );
  }

  Widget _buildMainToolDrawer() {
    if (_isInAudioMode || !_showToolDrawer) return const SizedBox.shrink();
    Widget content;
    if (_activeTool == 'Canvas') {
      content = SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: _allRatios
              .map((opt) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(opt.shortTag,
                          style: const TextStyle(fontSize: 11)),
                      selected: (_selectedRatio.ratio - opt.ratio).abs() < 0.02,
                      selectedColor: Colors.amber,
                      onSelected: (_) => setState(() => _selectedRatio = opt),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeTool == 'Sticker') {
      content = SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: _stickerPacks
              .map((em) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => setState(() {
                        final it = _OverlayItem(
                            id: 'stk_${DateTime.now().microsecondsSinceEpoch}',
                            isSticker: true,
                            content: em,
                            fontSize: 36);
                        _overlays.add(it);
                        _selectedOverlayId = it.id;
                      }),
                      child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: const Color(0xFF1E222D),
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(em, style: const TextStyle(fontSize: 18))),
                    ),
                  ))
              .toList(),
        ),
      );
    } else if (_activeTool == 'Text') {
      content = Row(children: [
        Expanded(
            child: TextField(
                controller: _textOverlayController,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration:
                    const InputDecoration(isDense: true, hintText: 'Text...'))),
        ElevatedButton(
          onPressed: () {
            final txt = _textOverlayController.text.trim();
            if (txt.isEmpty) return;
            setState(() {
              final it = _OverlayItem(
                  id: 'txt_${DateTime.now().microsecondsSinceEpoch}',
                  isSticker: false,
                  content: txt,
                  color: Colors.amber);
              _overlays.add(it);
              _selectedOverlayId = it.id;
            });
          },
          child: const Text('+ Add', style: TextStyle(fontSize: 11)),
        ),
      ]);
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
                onSelected: (_) => setState(() => _selectedFilterIndex = i)),
          ),
        ),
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
                    borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: Text(_backgrounds[i].name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold))),
          ),
        ),
      );
    } else if (_activeTool == 'Volume' || _activeTool == 'Voice') {
      content = Row(children: [
        const Icon(Icons.volume_up, color: Colors.white70, size: 18),
        Expanded(
            child: Slider(
                value: _volumePercent.clamp(0.0, 200.0),
                min: 0.0,
                max: 200.0,
                onChanged: (v) async {
                  setState(() => _volumePercent = v);
                  await _controller?.setVolume(_effectivePlayerGain());
                })),
        Text('${_volumePercent.round()}%',
            style: const TextStyle(color: Colors.white, fontSize: 12)),
      ]);
    } else if (_activeTool == 'Speed') {
      content = Row(children: [
        Text('${_playbackSpeed.toStringAsFixed(1)}x',
            style: const TextStyle(color: Colors.white, fontSize: 12)),
        Expanded(
            child: Slider(
                value: _playbackSpeed.clamp(0.25, 4.0),
                min: 0.25,
                max: 4.0,
                onChanged: (v) async {
                  setState(() => _playbackSpeed = v);
                  await _controller?.setPlaybackSpeed(_effectiveSpeed());
                })),
      ]);
    } else if (_activeTool == 'Flip') {
      content = Row(children: [
        FilterChip(
            label: const Text('Horizontal', style: TextStyle(fontSize: 11)),
            selected: _flipHorizontal,
            onSelected: (v) => setState(() => _flipHorizontal = v)),
        const SizedBox(width: 8),
        FilterChip(
            label: const Text('Vertical', style: TextStyle(fontSize: 11)),
            selected: _flipVertical,
            onSelected: (v) => setState(() => _flipVertical = v)),
      ]);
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
                          onSelected: (_) =>
                              setState(() => _animationPreset = a))))
                  .toList()));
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
                          selected: (_activeTool == 'Mask'
                                  ? _maskMode
                                  : _cutoutMode) ==
                              m,
                          onSelected: (_) => setState(() {
                                if (_activeTool == 'Mask') {
                                  _maskMode = m;
                                } else {
                                  _cutoutMode = m;
                                }
                              }))))
                  .toList()));
    } else {
      content = Text('$_activeTool ready',
          style: const TextStyle(color: Colors.white70, fontSize: 12));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: const Color(0xFF14161D),
      child: Row(children: [
        Expanded(child: content),
        IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16)),
      ]),
    );
  }

  Widget _buildToolsBar() {
    final list = _isInAudioMode
        ? (_addedAudioTracks.isEmpty ? _audioTopFourTools : _audioModeTools)
        : _mainVideoTools;
    return Container(
      height: 52,
      color: const Color(0xFF0E1015),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        itemBuilder: (ctx, i) {
          final tool = list[i];
          return GestureDetector(
            onTap: () {
              if (_isInAudioMode) {
                switch (tool.id) {
                  case 'Music':
                    unawaited(_openAudioScreen(startTab: 'Featured'));
                    break;
                  case 'Effects':
                    unawaited(_openAudioScreen(startTab: 'Effects'));
                    break;
                  case 'Record':
                  case 'Pick':
                    unawaited(FilePicker.platform
                        .pickFiles(type: FileType.audio)
                        .then((res) {
                      final p = res?.files.single.path;
                      if (p != null) {
                        unawaited(_addTrackToTimeline(_ZapCutAudioTrack(
                            id: 'picked_${DateTime.now().microsecondsSinceEpoch}',
                            title: res!.files.single.name,
                            artist: 'My Music',
                            category: 'My Music',
                            filePath: p)));
                      }
                    }));
                    break;
                  case 'AI Speech':
                    unawaited(_openAudioScreen(startTab: 'My Music'));
                    break;
                  case 'Split':
                    if (_addedAudioTracks.isNotEmpty) {
                      final idx = _findTargetAudioTrackIndex();
                      final t = _addedAudioTracks[idx];
                      final half = t.duration ~/ 2;
                      setState(() {
                        _addedAudioTracks.replaceRange(idx, idx + 1, [
                          t.copyWith(id: '${t.id}_L', duration: half),
                          t.copyWith(
                              id: '${t.id}_R',
                              startOffset: t.startOffset + half,
                              duration: half),
                        ]);
                      });
                    }
                    break;
                  case 'Delete':
                    setState(() {
                      _addedAudioTracks.clear();
                      _isAudioPlaying = false;
                    });
                    unawaited(_audioPlayer.stop());
                    break;
                  case 'Copy':
                  case 'Duplicate':
                    if (_addedAudioTracks.isNotEmpty) {
                      final t = _addedAudioTracks.last;
                      setState(() => _addedAudioTracks.add(t.copyWith(
                          id: 'dup_${DateTime.now().microsecondsSinceEpoch}',
                          startOffset: t.startOffset + t.duration)));
                    }
                    break;
                  case 'Loop':
                    _updateSelectedTrack((t) => t.copyWith(loop: !t.loop));
                    break;
                  case 'Move Here':
                    _updateSelectedTrack((t) => t.copyWith(
                        startOffset: Duration(milliseconds: _cursorMs.round())));
                    break;
                  default:
                    setState(() => _activeAudioSubTool =
                        _activeAudioSubTool == tool.id ? '' : tool.id);
                }
                return;
              }
              switch (tool.id) {
                case 'Audio':
                  _enterAudioSubMode(initialTab: 'Featured');
                  break;
                case 'PIP':
                  unawaited(_addVideoClip());
                  break;
                case 'Split':
                  unawaited(_splitAtCursor());
                  break;
                case 'Delete':
                  unawaited(_deleteSelectedSegment());
                  break;
                case 'Rotate':
                  setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
                  break;
                case 'Duplicate':
                  if (_currentSegment != null) {
                    setState(() => _segments.insert(
                        _selectedSegmentIndex + 1,
                        _currentSegment!.copyWith(
                            id: 'dup_${DateTime.now().microsecondsSinceEpoch}')));
                  }
                  break;
                case 'Freeze':
                  if (_currentSegment != null) {
                    setState(() => _segments.insert(
                        _selectedSegmentIndex + 1,
                        _currentSegment!.copyWith(
                            id: 'frz_${DateTime.now().microsecondsSinceEpoch}',
                            startMs: _currentSegment!.startMs,
                            endMs: (_currentSegment!.startMs + 1500)
                                .clamp(0, _currentSegment!.sourceDurationMs),
                            isMuted: true,
                            isFrozen: true)));
                  }
                  break;
                case 'Capture':
                  unawaited(() async {
                    final bytes = await _captureBoundaryPng(_canvasBoundaryKey);
                    if (bytes != null && mounted) {
                      await Gal.putImageBytes(bytes,
                          name:
                              'ZapCut_Frame_${DateTime.now().millisecondsSinceEpoch}');
                      _showStatusBanner('Frame Captured');
                    }
                  }());
                  break;
                case 'Reverse':
                  if (_currentSegment != null) {
                    setState(() => _currentSegment!.isReversed =
                        !_currentSegment!.isReversed);
                  }
                  break;
                case 'Replace':
                  unawaited(_picker
                      .pickVideo(source: ImageSource.gallery)
                      .then((x) {
                    if (x != null && _segments.isNotEmpty) {
                      setState(() => _segments[_selectedSegmentIndex] =
                          _ClipSegment(
                              id: 'rep_${DateTime.now().microsecondsSinceEpoch}',
                              file: File(x.path),
                              sourceDurationMs: 15000,
                              startMs: 0,
                              endMs: 15000));
                    }
                  }));
                  break;
                case 'Switch':
                  if (_segments.length >= 2) {
                    setState(() {
                      final item = _segments.removeAt(_selectedSegmentIndex);
                      _segments.insert(
                          (_selectedSegmentIndex + 1) % _segments.length, item);
                    });
                  }
                  break;
                case 'AI Cut':
                  setState(() => _aiCutActive = !_aiCutActive);
                  break;
                case 'Enhance':
                  setState(() => _enhanceActive = !_enhanceActive);
                  break;
                case 'Stabilizer':
                  setState(() => _stabilizerActive = !_stabilizerActive);
                  break;
                default:
                  setState(() {
                    _activeTool = tool.id;
                    _showToolDrawer = true;
                  });
              }
            },
            child: SizedBox(
              width: 58,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(tool.icon,
                      size: 19, color: tool.accentColor ?? Colors.white),
                  const SizedBox(height: 2),
                  Text(tool.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 9.5, color: Colors.white70)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSegmentFrameStrip(_ClipSegment seg, double width) {
    if (seg.isImageClip && seg.file != null && seg.file!.existsSync()) {
      return Image.file(seg.file!, fit: BoxFit.cover, gaplessPlayback: true);
    }
    if (seg.isBlank || seg.file == null) {
      return Container(
          color: const Color(0xFF141720),
          alignment: Alignment.center,
          child: const Text('BLANK',
              style: TextStyle(color: Colors.white54, fontSize: 9)));
    }
    final thumbs = _clipThumbnailsCache[seg.file!.path];
    final first = _instantFirstFrameCache[seg.file!.path];
    if ((thumbs == null || thumbs.isEmpty) && first == null) {
      unawaited(_extractFirstFrameInstant(seg.file!));
      unawaited(_extractClipThumbnailsIfNeeded(seg.file!));
    }
    final tileCount = math.max(1, math.min(14, (width / 54.0).ceil()));
    return Row(
      children: List.generate(tileCount, (tIdx) {
        final f = (thumbs != null && thumbs.isNotEmpty)
            ? thumbs[tIdx % thumbs.length]
            : first;
        return Expanded(
          child: (f != null && f.existsSync())
              ? Image.file(f, fit: BoxFit.cover, gaplessPlayback: true)
              : Container(
                  color: const Color(0xFF232836),
                  alignment: Alignment.center,
                  child: const Icon(Icons.movie,
                      color: Colors.white54, size: 14)),
        );
      }),
    );
  }

  Widget _buildBottomTimelineRow() {
    final totalMs = _totalTimelineMs;
    final clampedCursor =
        _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();
    final isPlaying = _isPlayingUi || _isAudioPlaying;
    final showMuteClip =
        !isPlaying && !_isDraggingTimeline && !_hideMuteAfterNaturalEnd;
    const double pxPerSec = 44.0;
    final double clipsWidth = math.max(160.0, (totalMs / 1000.0) * pxPerSec);
    const double rulerStepSec = 2.0;
    final double rulerStepPx = pxPerSec * rulerStepSec;
    final int rulerTicks = math.max(8, (clipsWidth / rulerStepPx).ceil());

    return Container(
      color: const Color(0xFF0E1015),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => unawaited(_openZapCutGalleryPicker(
                    initialTab: 'VIDEO', startInExplore: true)),
                child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: const Color(0xFFFF3B30),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.add, color: Colors.white)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _segments.isEmpty
                    ? Container(
                        height: 54,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                            color: const Color(0xFF141720),
                            borderRadius: BorderRadius.circular(6)),
                        child: const Text('Tap + to add video or photo clip',
                            style:
                                TextStyle(color: Colors.white54, fontSize: 11)))
                    : SizedBox(
                        height: 70,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final halfWidth = constraints.maxWidth / 2;
                            final progress = totalMs > 0
                                ? (clampedCursor / totalMs).clamp(0.0, 1.0)
                                : 0.0;
                            final clipLeft = halfWidth - (progress * clipsWidth);
                            final muteLeft = clipLeft - 56.0;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragStart: (_) {
                                _imageClipTimer?.cancel();
                                unawaited(_controller?.pause());
                                unawaited(_audioPlayer.pause());
                                setState(() {
                                  _isDraggingTimeline = true;
                                  _isPlayingUi = false;
                                });
                              },
                              onHorizontalDragUpdate: (d) {
                                if (totalMs <= 0) return;
                                _previewCursorDuringDragFast(_cursorMs +
                                    (-d.delta.dx / pxPerSec) * 1000.0 * 2.2);
                              },
                              onHorizontalDragEnd: (_) => unawaited(
                                  _commitSeekToCursor(_cursorMs,
                                      selectSegment: true)),
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: clipLeft,
                                      top: 2,
                                      bottom: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: 44,
                                            child: Row(
                                              children: List.generate(
                                                  _segments.length, (i) {
                                                final seg = _segments[i];
                                                final w = math.max(
                                                    48.0,
                                                    (seg.durationMs / 1000.0) *
                                                        pxPerSec);
                                                return GestureDetector(
                                                  onTap: () =>
                                                      _selectSegmentAtIndex(i),
                                                  child: Container(
                                                    width: w,
                                                    decoration: BoxDecoration(
                                                        border: Border.all(
                                                            color: i ==
                                                                    _selectedSegmentIndex
                                                                ? Colors.amber
                                                                : Colors
                                                                    .white24,
                                                            width: i ==
                                                                    _selectedSegmentIndex
                                                                ? 1.6
                                                                : 0.8)),
                                                    child:
                                                        _buildSegmentFrameStrip(
                                                            seg, w),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                          SizedBox(
                                            width: rulerTicks * rulerStepPx,
                                            height: 18,
                                            child: Row(
                                              children: List.generate(
                                                rulerTicks,
                                                (t) => SizedBox(
                                                  width: rulerStepPx,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Container(
                                                        width: 1.2,
                                                        height: 5,
                                                        color: Colors.amber
                                                            .withValues(
                                                                alpha: 0.7),
                                                      ),
                                                      Text(
                                                        _formatRulerSec(t *
                                                            rulerStepSec *
                                                            1000.0),
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 9,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      left: muteLeft,
                                      top: 6,
                                      child: IgnorePointer(
                                        ignoring: !showMuteClip,
                                        child: Opacity(
                                          opacity: showMuteClip ? 1.0 : 0.0,
                                          child: InkWell(
                                            onTap: _toggleMuteCurrentClip,
                                            child: Container(
                                              width: 50,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                  color: const Color(0xFF1A1D26),
                                                  borderRadius:
                                                      BorderRadius.circular(6)),
                                              child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                        _isCurrentClipMuted
                                                            ? Icons.volume_off
                                                            : Icons.volume_up,
                                                        color:
                                                            _isCurrentClipMuted
                                                                ? Colors.amber
                                                                : Colors.white,
                                                        size: 18),
                                                    const Text('Mute Clip',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 8)),
                                                  ]),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                        left: halfWidth - 1.25,
                                        top: 0,
                                        bottom: 0,
                                        child: Container(
                                            width: 2.5, color: Colors.white)),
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
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatClock(clampedCursor),
                  style: const TextStyle(color: Colors.white70, fontSize: 10)),
              Text('${_segments.length} clip • ${_formatClock(totalMs)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10)),
            ],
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
        leading: IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.white),
            onPressed: () => setState(() => _mode = _StudioMode.hub)),
        title: Row(children: [
          _buildZapCutLogo(size: 22),
          const SizedBox(width: 6),
          const Text('ZapCut',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800))
        ]),
        actions: [
          TextButton.icon(
              onPressed: _returnToExploreDirectly,
              icon: const Icon(Icons.explore_outlined,
                  color: Color(0xFFFFC700), size: 17),
              label: const Text('Explore',
                  style: TextStyle(
                      color: Color(0xFFFFC700),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800))),
          DropdownButton<String>(
            value: _selectedExportRes,
            dropdownColor: const Color(0xFF1C202B),
            underline: const SizedBox.shrink(),
            style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 11.5,
                fontWeight: FontWeight.bold),
            items: const [
              DropdownMenuItem(value: '720p', child: Text('720p')),
              DropdownMenuItem(value: '1080p', child: Text('1080p'))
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
                        strokeWidth: 2, color: Colors.amber))
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('Export',
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                            fontSize: 12))),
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
                      style:
                          const TextStyle(color: Colors.amber, fontSize: 11))),
            Expanded(
                flex: _isInAudioMode ? 4 : 5,
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: _buildPreviewCanvas())),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  IconButton(
                      onPressed: _undoStack.isNotEmpty ? _undo : null,
                      icon: const Icon(Icons.undo, color: Colors.white70)),
                  IconButton(
                      onPressed: _redoStack.isNotEmpty ? _redo : null,
                      icon: const Icon(Icons.redo, color: Colors.white70)),
                ]),
                IconButton(
                    onPressed: _togglePlayPauseVideo,
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white, size: 28)),
                _isInAudioMode
                    ? IconButton(
                        onPressed: () => unawaited(_confirmAndExitAudioSubMode()),
                        icon: const Icon(Icons.check, color: Colors.amber))
                    : IconButton(
                        onPressed: () => setState(() => _fitMode = !_fitMode),
                        icon: Icon(
                            _fitMode ? Icons.fullscreen_exit : Icons.fullscreen,
                            color: Colors.white70)),
              ],
            ),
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
          child: img);
    }
    img = Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(_photoFlipH ? -1.0 : 1.0, 1.0, 1.0),
        child: RotatedBox(quarterTurns: _photoQuarterTurns, child: img));
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => setState(() => _mode = _StudioMode.hub)),
        title: const Text('ZapCut Photo', style: TextStyle(fontSize: 16)),
        actions: [
          TextButton(
              onPressed: _returnToExploreDirectly,
              child: const Text('Explore',
                  style: TextStyle(
                      color: Color(0xFFFFC700), fontWeight: FontWeight.w800))),
          if (_photoFile != null)
            TextButton(
                onPressed: () => unawaited(
                    _addMediaFileToTimeline(_photoFile!, isImage: true)),
                child: const Text('+ Timeline',
                    style: TextStyle(
                        color: Color(0xFF38BDF8), fontWeight: FontWeight.w800))),
          TextButton(
              onPressed: _isSavingPhoto ? null : _saveEditedPhoto,
              child: const Text('Save',
                  style: TextStyle(
                      color: Colors.amber, fontWeight: FontWeight.bold))),
        ],
      ),
      body: Column(
        children: [
          Expanded(
              child: Center(
                  child: RepaintBoundary(key: _photoBoundaryKey, child: img))),
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF14161D),
            child: Row(children: [
              Expanded(
                  child: Slider(
                      value: _photoBrightness.clamp(-50.0, 50.0),
                      min: -50.0,
                      max: 50.0,
                      activeColor: Colors.amber,
                      onChanged: (v) =>
                          setState(() => _photoBrightness = v))),
              IconButton(
                  icon: const Icon(Icons.rotate_90_degrees_cw,
                      color: Colors.white70),
                  onPressed: () => setState(() =>
                      _photoQuarterTurns = (_photoQuarterTurns + 1) % 4)),
              IconButton(
                  icon: const Icon(Icons.flip, color: Colors.white70),
                  onPressed: () => setState(() => _photoFlipH = !_photoFlipH)),
            ]),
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
            onPressed: () => setState(() => _mode = _StudioMode.hub)),
        title: Text('ZapCut Collage (${_collageFiles.length})',
            style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
              onPressed: _returnToExploreDirectly,
              child: const Text('Explore',
                  style: TextStyle(
                      color: Color(0xFFFFC700), fontWeight: FontWeight.w800))),
          TextButton(
              onPressed: _isSavingCollage ? null : _saveCollageImage,
              child: const Text('Save',
                  style: TextStyle(
                      color: Colors.amber, fontWeight: FontWeight.bold))),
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
                        mainAxisSpacing: _collageGap),
                    itemCount: _collageFiles.length,
                    itemBuilder: (ctx, i) => GestureDetector(
                      onTap: () => setState(() => _selectedCollageSlot = i),
                      child: Container(
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: i == _selectedCollageSlot
                                      ? Colors.amber
                                      : Colors.white24)),
                          child: Image.file(_collageFiles[i],
                              fit: _collageSmartFit
                                  ? BoxFit.cover
                                  : BoxFit.contain)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF14161D),
            child: Row(children: [
              FilterChip(
                  label: const Text('Smart Fit', style: TextStyle(fontSize: 11)),
                  selected: _collageSmartFit,
                  onSelected: (v) => setState(() => _collageSmartFit = v)),
              Expanded(
                  child: Slider(
                      value: _collageGap.clamp(0.0, 20.0),
                      min: 0.0,
                      max: 20.0,
                      activeColor: Colors.amber,
                      onChanged: (v) => setState(() => _collageGap = v))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildHubView() {
    const zapYellow = Color(0xFFFFC700);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        title: Row(children: [
          _buildZapCutLogo(size: 28),
          const SizedBox(width: 8),
          const Text('ZapCut',
              style: TextStyle(
                  color: zapYellow,
                  fontWeight: FontWeight.w900,
                  fontSize: 21))
        ]),
        actions: [
          TextButton.icon(
              onPressed: () => unawaited(_openZapCutGalleryPicker(
                  initialTab: 'VIDEO', startInExplore: true)),
              icon: const Icon(Icons.explore, color: zapYellow, size: 18),
              label: const Text('Explore',
                  style: TextStyle(
                      color: zapYellow, fontWeight: FontWeight.w800))),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HubCard(
                    title: 'Video',
                    subtitle: 'MY VAULT & EXPLORE • Real Comedy Clips + Photo',
                    icon: Icons.videocam_rounded,
                    color: zapYellow,
                    onTap: () => unawaited(
                        _openZapCutGalleryPicker(initialTab: 'VIDEO'))),
                const SizedBox(height: 12),
                _HubCard(
                    title: 'Photo',
                    subtitle: 'MY VAULT & EXPLORE • Photo Editor & Timeline',
                    icon: Icons.photo_library_rounded,
                    color: const Color(0xFF38BDF8),
                    onTap: () => unawaited(
                        _openZapCutGalleryPicker(initialTab: 'PHOTO'))),
                const SizedBox(height: 12),
                _HubCard(
                    title: 'Collage',
                    subtitle: 'Multi-photo Grid & Spacing',
                    icon: Icons.grid_view_rounded,
                    color: const Color(0xFFFB7185),
                    onTap: _pickPhotosForCollage),
              ]),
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
  final Future<void> Function(File file) onAddPhotoToTimeline;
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
    required this.onAddPhotoToTimeline,
    required this.onOpenPhotoEditor,
  });

  @override
  State<_ZapCutMediaTabsSheet> createState() => _ZapCutMediaTabsSheetState();
}

class _ZapCutMediaTabsSheetState extends State<_ZapCutMediaTabsSheet> {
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

  late String _section;
  late String _mediaFilter;
  late String _selectedCategory;
  late String _selectedSubFilter;
  String _searchQuery = '';
  List<_ExploreClipItem> _mergedItems = _ZapCutExploreCatalog.items;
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
    unawaited(_loadMergedCatalog());
  }

  Future<void> _loadMergedCatalog() async {
    final localMedia =
        _ZapCutExploreCatalog.items.map((e) => e.toMediaItem()).toList();
    final merged =
        await ExploreCatalogService.loadMergedCatalog(localFallback: localMedia);
    if (!mounted || merged.isEmpty) return;

    final localById = {
      for (final item in _ZapCutExploreCatalog.items) item.id: item,
    };

    final converted = List<_ExploreClipItem>.generate(merged.length, (i) {
      final m = merged[i];
      final existing = localById[m.id];
      return _ExploreClipItem(
        id: m.id,
        title: m.title,
        category: m.category,
        subTag: m.subTag,
        mediaType: m.mediaType,
        durationLabel: m.durationLabel.isNotEmpty
            ? m.durationLabel
            : (m.mediaType == 'photo' ? 'PHOTO' : '0:05'),
        previewUrl: m.previewUrl.isNotEmpty ? m.previewUrl : null,
        remoteUrl: (m.remoteUrl != null && m.remoteUrl!.isNotEmpty)
            ? m.remoteUrl
            : null,
        gradientColors:
            existing?.gradientColors ?? _palettes[i % _palettes.length],
      );
    });

    setState(() => _mergedItems = converted);
  }

  List<String> _subFiltersForCategory(String category) {
    if (category == 'Clips') return _ZapCutExploreCatalog.clipLanguages;
    if (category == 'Festival') return _ZapCutExploreCatalog.festivalNames;
    if (category == 'ZapCut') return _ZapCutExploreCatalog.animalTypes;
    return const [];
  }

  Future<File> _renderPosterImageFile(_ExploreClipItem item) async {
    final dir = await getTemporaryDirectory();
    final outFile = File('${dir.path}/zapcut_poster_${item.id}.png');
    if (await outFile.exists() && await outFile.length() > 0) return outFile;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 720, 900));
    canvas.drawRect(
        const Rect.fromLTWH(0, 0, 720, 900),
        Paint()
          ..shader = ui.Gradient.linear(
              Offset.zero,
              const Offset(720, 900),
              [
                item.gradientColors.first,
                item.gradientColors.last,
                const Color(0xFF0B0D18)
              ],
              [0.0, 0.55, 1.0]));
    final tp = TextPainter(
        text: TextSpan(
            text: item.title,
            style: const TextStyle(
                color: Color(0xFFFFC700),
                fontSize: 38,
                fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr,
        maxLines: 2)
      ..layout(maxWidth: 640);
    tp.paint(canvas, Offset((720 - tp.width) / 2, 410));
    final picture = recorder.endRecording();
    final image = await picture.toImage(720, 900);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await outFile.writeAsBytes(data!.buffer.asUint8List(), flush: true);
    return outFile;
  }

  Future<File> _downloadPhotoOnly(_ExploreClipItem item) async {
    final mediaKey = '${item.id}_${(item.previewUrl ?? '').hashCode}';
    final cached = _downloadedFiles[mediaKey];
    if (cached != null && cached.existsSync() && await cached.length() > 0) {
      return cached;
    }
    setState(() => _downloadingId = item.id);
    try {
      if (item.previewUrl != null && item.previewUrl!.isNotEmpty) {
        HttpClient? imgClient;
        try {
          final dir = await getTemporaryDirectory();
          final imgFile = File('${dir.path}/zapcut_photo_${mediaKey}.jpg');
          imgClient = HttpClient()
            ..connectionTimeout = const Duration(seconds: 5);
          final req = await imgClient.getUrl(Uri.parse(item.previewUrl!));
          req.headers.set('User-Agent', 'ZapCut-Android/1.0');
          final resp = await req.close().timeout(const Duration(seconds: 6));
          if (resp.statusCode == 200) {
            final bytes = await resp.fold<List<int>>(
              [],
              (acc, chunk) => acc..addAll(chunk),
            );
            if (bytes.length > 2000) {
              await imgFile.writeAsBytes(bytes, flush: true);
              _downloadedFiles[mediaKey] = imgFile;
              _downloadedIds.add(item.id);
              return imgFile;
            }
          }
        } catch (_) {
        } finally {
          imgClient?.close(force: true);
        }
      }
      final posterFile = await _renderPosterImageFile(item);
      _downloadedFiles[mediaKey] = posterFile;
      _downloadedIds.add(item.id);
      return posterFile;
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  Future<File> _downloadOrCreateEditableMedia(_ExploreClipItem item) async {
    if (item.mediaType == 'photo') {
      return _downloadPhotoOnly(item);
    }
    final mediaKey =
        '${item.id}_${(item.remoteUrl ?? item.previewUrl ?? '').hashCode}';
    final cached = _downloadedFiles[mediaKey];
    if (cached != null && cached.existsSync() && await cached.length() > 0) {
      return cached;
    }
    setState(() => _downloadingId = item.id);
    try {
      final dir = await getTemporaryDirectory();
      final outFile = File('${dir.path}/zapcut_exp_${mediaKey}.mp4');

      if (item.remoteUrl != null && item.remoteUrl!.isNotEmpty) {
        HttpClient? vidClient;
        try {
          vidClient = HttpClient()
            ..connectionTimeout = const Duration(seconds: 5);
          final req = await vidClient.getUrl(Uri.parse(item.remoteUrl!));
          req.headers.set('User-Agent', 'ZapCut-Android/1.0');
          final resp = await req.close().timeout(const Duration(seconds: 6));
          if (resp.statusCode == 200) {
            final bytes = await resp.fold<List<int>>(
              [],
              (acc, chunk) => acc..addAll(chunk),
            );
            if (bytes.length > 50000) {
              await outFile.writeAsBytes(bytes, flush: true);
              _downloadedFiles[mediaKey] = outFile;
              _downloadedIds.add(item.id);
              return outFile;
            }
          }
        } catch (_) {
        } finally {
          vidClient?.close(force: true);
        }
      }

      try {
        final bundledClip = await _materializeAssetToTemp(
          'fallback_clip.mp4',
          'zapcut_fallback_clip.mp4',
        );
        if (await bundledClip.exists() && await bundledClip.length() > 1000) {
          final seed = item.id.hashCode.abs();
          final startSec = (seed % 12).toString();
          final eqHue = (((seed % 120) - 60) * 0.5).toStringAsFixed(1);
          final s = await FFmpegKit.execute(
            '-y -ss $startSec -t 5 -i "${bundledClip.path}" '
            '-vf "scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2:black,hue=h=$eqHue,format=yuv420p" '
            '-c:v libx264 -preset ultrafast -c:a aac "${outFile.path}"',
          );
          if (ReturnCode.isSuccess(await s.getReturnCode()) &&
              outFile.existsSync() &&
              await outFile.length() > 1000) {
            _downloadedFiles[mediaKey] = outFile;
            _downloadedIds.add(item.id);
            return outFile;
          }
          _downloadedFiles[mediaKey] = bundledClip;
          _downloadedIds.add(item.id);
          return bundledClip;
        }
      } catch (_) {}

      final posterFile = await _renderPosterImageFile(item);
      final s = await FFmpegKit.execute(
        '-y -loop 1 -i "${posterFile.path}" -f lavfi -i sine=frequency=520:duration=5 -t 5 '
        '-vf "scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p" '
        '-c:v libx264 -preset ultrafast -c:a aac -shortest "${outFile.path}"',
      );
      if (ReturnCode.isSuccess(await s.getReturnCode()) &&
          outFile.existsSync() &&
          await outFile.length() > 1000) {
        _downloadedFiles[mediaKey] = outFile;
        _downloadedIds.add(item.id);
        return outFile;
      }
      return posterFile;
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  Future<void> _openSingleItem(BuildContext context, _ExploreClipItem item,
      {bool photoEditorOnly = false}) async {
    if (_downloadingId != null || _isApplyingSelection) return;
    setState(() => _activePreviewId = null);
    final isPhotoItem = item.mediaType == 'photo';
    final file = isPhotoItem
        ? await _downloadPhotoOnly(item)
        : await _downloadOrCreateEditableMedia(item);
    if (!context.mounted) return;
    Navigator.pop(context);
    if (isPhotoItem && photoEditorOnly) {
      await widget.onOpenPhotoEditor(file);
    } else if (isPhotoItem) {
      await widget.onAddPhotoToTimeline(file);
    } else {
      await widget.onAddVideoToTimeline(file);
    }
  }

  Future<void> _applySelectedTray(
      BuildContext context, List<_ExploreClipItem> catalog) async {
    if (_selectedIds.isEmpty || _isApplyingSelection) return;
    setState(() {
      _isApplyingSelection = true;
      _activePreviewId = null;
    });
    try {
      final chosen =
          catalog.where((item) => _selectedIds.contains(item.id)).toList();
      final files = <({File file, bool isPhoto})>[];
      for (final item in chosen) {
        final isPhotoItem = item.mediaType == 'photo';
        final f = isPhotoItem
            ? await _downloadPhotoOnly(item)
            : await _downloadOrCreateEditableMedia(item);
        files.add((file: f, isPhoto: isPhotoItem));
      }
      if (!context.mounted) return;
      Navigator.pop(context);
      for (final entry in files) {
        if (entry.isPhoto) {
          await widget.onAddPhotoToTimeline(entry.file);
        } else {
          await widget.onAddVideoToTimeline(entry.file);
        }
      }
    } finally {
      if (mounted) setState(() => _isApplyingSelection = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const zapYellow = Color(0xFFFFC700);
    final subFilters = _subFiltersForCategory(_selectedCategory);
    final q = _searchQuery.trim().toLowerCase();
    final exploreList = _mergedItems.where((item) {
      if (item.category != _selectedCategory) return false;
      if (subFilters.isNotEmpty &&
          _selectedSubFilter != 'All' &&
          item.subTag != _selectedSubFilter) return false;
      if (q.isNotEmpty &&
          !item.title.toLowerCase().contains(q) &&
          !item.subTag.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D18),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
              child: Row(children: [
                _SectionPill(
                    label: 'MY VAULT',
                    active: _section == 'MY_VAULT',
                    onTap: () => setState(() {
                          _section = 'MY_VAULT';
                          _activePreviewId = null;
                        })),
                const Spacer(),
                _SectionPill(
                    label: 'EXPLORE',
                    active: _section == 'EXPLORE',
                    onTap: () => setState(() => _section = 'EXPLORE')),
                const SizedBox(width: 28),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70)),
              ]),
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
                      label: Text(tab,
                          style: TextStyle(
                              color: active ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                      selected: active,
                      selectedColor: zapYellow,
                      backgroundColor: const Color(0xFF24232C),
                      onSelected: (_) async {
                        setState(() => _mediaFilter = tab);
                        if (tab == 'PHOTO') {
                          final f = await widget.onPickPhotoFallback();
                          if (f != null && context.mounted) {
                            Navigator.pop(context);
                            await widget.onOpenPhotoEditor(f);
                          }
                        } else {
                          final f = await widget.onPickVideoFallback();
                          if (f != null && context.mounted) {
                            Navigator.pop(context);
                            await widget.onAddVideoToTimeline(f);
                          }
                        }
                      },
                    ),
                  );
                }).toList()),
              ),
              const Expanded(
                  child: Center(
                      child: Text(
                          'VIDEO ya PHOTO tap karke gallery se add karein',
                          style: TextStyle(
                              color: Colors.white54, fontSize: 12.5)))),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search comedy clips, festival, animal...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.white70, size: 18),
                      filled: true,
                      fillColor: const Color(0xFF1A1D26),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none)),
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
                            label:
                                Text(cat, style: const TextStyle(fontSize: 12)),
                            selected: sel,
                            selectedColor: zapYellow,
                            backgroundColor: const Color(0xFF24232C),
                            labelStyle: TextStyle(
                                color: sel ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w800),
                            onSelected: (_) => setState(() {
                                  _selectedCategory = cat;
                                  _selectedSubFilter = 'All';
                                  _activePreviewId = null;
                                  widget.onExploreStateChanged?.call(
                                      _selectedCategory, _selectedSubFilter);
                                })));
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
                                  fontWeight: FontWeight.w700),
                              onSelected: (_) => setState(() {
                                    _selectedSubFilter = sub;
                                    _activePreviewId = null;
                                    widget.onExploreStateChanged?.call(
                                        _selectedCategory, _selectedSubFilter);
                                  })));
                    }).toList(),
                  ),
                ),
              ],
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.78),
                  itemCount: exploreList.length,
                  itemBuilder: (ctx, i) {
                    final item = exploreList[i];
                    final cacheKey = item.mediaType == 'photo'
                        ? '${item.id}_${(item.previewUrl ?? '').hashCode}'
                        : '${item.id}_${(item.remoteUrl ?? item.previewUrl ?? '').hashCode}';
                    return _ExploreVideoCard(
                      item: item,
                      isSelected: _selectedIds.contains(item.id),
                      isDownloaded: _downloadedIds.contains(item.id),
                      isBusy: _downloadingId == item.id,
                      isPreviewActive: _activePreviewId == item.id,
                      cachedFile: _downloadedFiles[cacheKey],
                      onRequestPreview: () => setState(() => _activePreviewId =
                          _activePreviewId == item.id ? null : item.id),
                      onOpenPreviewModal: () {
                        setState(() => _activePreviewId = null);
                        unawaited(Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) => _ClipPreviewModal(
                                      item: item,
                                      initialFile: _downloadedFiles[cacheKey],
                                      ensureFile: _downloadOrCreateEditableMedia,
                                      onAddToTimeline: () => unawaited(
                                          _openSingleItem(context, item)),
                                      onEditPhotoOnly: item.mediaType == 'photo'
                                          ? () => unawaited(_openSingleItem(
                                              context, item,
                                              photoEditorOnly: true))
                                          : null,
                                      onBackToExplore: () {
                                        widget.onExploreStateChanged
                                            ?.call(item.category, 'All');
                                        setState(() {
                                          _section = 'EXPLORE';
                                          _selectedCategory = item.category;
                                          _selectedSubFilter = 'All';
                                        });
                                      },
                                    ))));
                      },
                      onSelectToggle: () => setState(() {
                        if (!_selectedIds.remove(item.id)) {
                          _selectedIds.add(item.id);
                        }
                      }),
                      onOpenEdit: () =>
                          unawaited(_openSingleItem(context, item)),
                    );
                  },
                ),
              ),
              if (_selectedIds.isNotEmpty)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  color: const Color(0xFF141722),
                  child: Row(children: [
                    Text('${_selectedIds.length} selected',
                        style: const TextStyle(
                            color: zapYellow, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF22C55E),
                            foregroundColor: Colors.white),
                        onPressed: _isApplyingSelection
                            ? null
                            : () => unawaited(
                                _applySelectedTray(context, _mergedItems)),
                        child: const Text('Add Selected')),
                  ]),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SectionPill(
      {required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
              color: active ? const Color(0xFFFFC700) : const Color(0xFF24232C),
              borderRadius: BorderRadius.circular(18)),
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.black : Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5)),
        ),
      );
}

class _ZapCutAudioPickerSheet extends StatefulWidget {
  final String initialTab;
  final List<_ZapCutAudioTrack> featuredSongs;
  final List<_ZapCutAudioTrack> hindiSongs;
  final List<_ZapCutAudioTrack> effectsSongs;
  final Future<bool> Function(_ZapCutAudioTrack track) onPreviewTrack;
  final Future<_ZapCutAudioTrack?> Function() onPickFromFiles;
  final Future<_ZapCutAudioTrack?> Function() onExtractFromVideo;
  const _ZapCutAudioPickerSheet(
      {required this.initialTab,
      required this.featuredSongs,
      required this.hindiSongs,
      required this.effectsSongs,
      required this.onPreviewTrack,
      required this.onPickFromFiles,
      required this.onExtractFromVideo});
  @override
  State<_ZapCutAudioPickerSheet> createState() => _ZapCutAudioPickerSheetState();
}

class _ZapCutAudioPickerSheetState extends State<_ZapCutAudioPickerSheet> {
  late String _activeTab;
  String _moodFilter = 'Hot';
  String _myMusicSubFilter = 'All';
  List<_ZapCutAudioTrack> _myMusic = [];
  bool _loadingLocal = true;
  bool _showSearch = false;
  String _query = '';
  String? _previewingId;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    unawaited(_loadLocal());
  }

  Future<void> _loadLocal() async {
    final list = await _ZapCutLocalAudioScanner.scanAllLocalAudio();
    if (mounted) {
      setState(() {
        _myMusic = list;
        _loadingLocal = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<_ZapCutAudioTrack> source = _activeTab == 'My Music'
        ? (_myMusicSubFilter == 'All'
            ? _myMusic
            : _myMusic
                .where((t) => t.artist
                    .toLowerCase()
                    .contains(_myMusicSubFilter.toLowerCase()))
                .toList())
        : (_activeTab == 'Hindi Song'
            ? widget.hindiSongs
                .where((t) =>
                    _moodFilter == 'Hot' ||
                    t.artist.toLowerCase().contains(_moodFilter.toLowerCase()))
                .toList()
            : (_activeTab == 'Effects'
                ? widget.effectsSongs
                : widget.featuredSongs
                    .where((t) =>
                        _moodFilter == 'Hot' ||
                        t.artist
                            .toLowerCase()
                            .contains(_moodFilter.toLowerCase()))
                    .toList()));
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? source
        : source
            .where((t) =>
                t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q))
            .toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.88,
      child: Column(children: [
        const SizedBox(height: 8),
        Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(4))),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            ...['Featured', 'My Music', 'Hindi Song', 'Effects'].map((t) =>
                Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: ChoiceChip(
                        label: Text(t, style: const TextStyle(fontSize: 12)),
                        selected: _activeTab == t,
                        onSelected: (_) => setState(() => _activeTab = t)))),
            IconButton(
                onPressed: () => setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) _query = '';
                    }),
                icon: const Icon(Icons.search, color: Colors.white)),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white)),
          ]),
        ),
        if (_showSearch)
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: TextField(
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                      hintText: 'Search song...',
                      filled: true,
                      fillColor: Color(0xFF22252F)))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: InkWell(
            onTap: () async {
              final extracted = await widget.onExtractFromVideo();
              if (extracted != null && context.mounted) {
                Navigator.pop(context, extracted);
              }
            },
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                    color: const Color(0xFF22252F),
                    borderRadius: BorderRadius.circular(10)),
                child: const Row(children: [
                  Text('Extract audio from video',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  Spacer(),
                  Icon(Icons.folder_open_outlined, color: Colors.white70)
                ])),
          ),
        ),
        if (_activeTab == 'Featured' || _activeTab == 'Hindi Song')
          SizedBox(
              height: 36,
              child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: ['Hot', 'Chill', 'Happy', 'Romantic', 'Dreamy']
                      .map((m) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                              label:
                                  Text(m, style: const TextStyle(fontSize: 11)),
                              selected: _moodFilter == m,
                              onSelected: (_) =>
                                  setState(() => _moodFilter = m))))
                      .toList()))
        else if (_activeTab == 'My Music')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(children: [
              ...['All', 'Recording', 'Ringtone'].map((sub) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                      label: Text(sub, style: const TextStyle(fontSize: 11)),
                      selected: _myMusicSubFilter == sub,
                      onSelected: (_) =>
                          setState(() => _myMusicSubFilter = sub)))),
              const Spacer(),
              InkWell(
                  onTap: () async {
                    final picked = await widget.onPickFromFiles();
                    if (picked != null && context.mounted) {
                      Navigator.pop(context, picked);
                    }
                  },
                  child: const Text('OPEN FROM',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700))),
            ]),
          ),
        Expanded(
          child: _activeTab == 'My Music' && _loadingLocal
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.amber))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final song = filtered[i];
                    final playing = _previewingId == song.id;
                    return ListTile(
                      leading: IconButton(
                          icon: Icon(playing ? Icons.pause : Icons.play_arrow,
                              color: Colors.white),
                          onPressed: () async {
                            final ok = await widget.onPreviewTrack(song);
                            if (mounted) {
                              setState(
                                  () => _previewingId = ok ? song.id : null);
                            }
                          }),
                      title: Text(song.title,
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(song.artist,
                          style: const TextStyle(color: Colors.white54)),
                      trailing: IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: Color(0xFFFF2E7E)),
                          onPressed: () => Navigator.pop(context, song)),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _HubCard(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: const Color(0xFF121522),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.4))),
          child: Row(children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12))
                ])),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ]),
        ),
      );
}
