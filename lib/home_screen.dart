import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

class _ExploreClipItem {
  final String id;
  final String title;
  final String category;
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
  static const String remoteCatalogUrl =
      'https://raw.githubusercontent.com/anujrawat06155-star/ZapCut/main/catalog.json';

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
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/WeAreGoingOnBullrun.mp4',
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

  static Future<List<_ExploreClipItem>> fetchRemoteItems() async {
    HttpClient? client;
    try {
      client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5);
      final uri = Uri.parse(
        '$remoteCatalogUrl?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'ZapCut-Android/1.0');
      req.headers.set('Cache-Control', 'no-cache');
      final resp = await req.close().timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return const [];
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! List) return const [];

      final List<_ExploreClipItem> parsed = [];
      for (int i = 0; i < decoded.length; i++) {
        final raw = decoded[i];
        if (raw is! Map) continue;
        final id = (raw['id'] ?? 'remote_$i').toString();
        final title = (raw['title'] ?? 'ZapCut Item').toString();
        final category = (raw['category'] ?? 'Clips').toString();
        final subTag = (raw['subTag'] ?? 'All').toString();
        final mediaType = (raw['mediaType'] ?? 'video').toString();
        final durationLabel = (raw['durationLabel'] ??
                (mediaType == 'photo' ? 'PHOTO' : '0:05'))
            .toString();
        final previewUrl = raw['previewUrl']?.toString();
        final remoteUrl = raw['remoteUrl']?.toString();
        parsed.add(
          _ExploreClipItem(
            id: id,
            title: title,
            category: category,
            subTag: subTag,
            mediaType: mediaType,
            durationLabel: durationLabel,
            previewUrl:
                (previewUrl != null && previewUrl.isNotEmpty) ? previewUrl : null,
            remoteUrl:
                (remoteUrl != null && remoteUrl.isNotEmpty) ? remoteUrl : null,
            gradientColors: _palettes[i % _palettes.length],
          ),
        );
      }
      return parsed;
    } catch (_) {
      return const [];
    } finally {
      client?.close(force: true);
    }
  }

  static String _buildPreviewUrl(int index,
      {String? category, String? subTag}) {
    final safeCat = (category ?? 'gen').toLowerCase().replaceAll(' ', '_');
    final safeSub = (subTag ?? 'all').toLowerCase().replaceAll(' ', '_');
    return 'https://picsum.photos/seed/zc_${safeCat}_${safeSub}_$index/720/1080';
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
          previewUrl:
              _buildPreviewUrl(i + 5, category: 'Picture', subTag: 'Frame'),
          gradientColors: _palettes[(i + 1) % _palettes.length],
        ),
      );
    }

    return list;
  }
}

class _ExplorePosterArtwork extends StatefulWidget {
  final _ExploreClipItem item;

  const _ExplorePosterArtwork({required this.item});

  @override
  State<_ExplorePosterArtwork> createState() => _ExplorePosterArtworkState();
}

class _ExplorePosterArtworkState extends State<_ExplorePosterArtwork> {
  bool _failed = false;

  Color _categoryTint(String category) {
    switch (category) {
      case 'Festival':
        return const Color(0xFFFF6B00);
      case 'Background':
        return const Color(0xFF0EA5E9);
      case 'Social':
        return const Color(0xFFEC4899);
      case 'ZapCut':
        return const Color(0xFF10B981);
      case 'Picture':
        return const Color(0xFFA855F7);
      default:
        return const Color(0xFFFFC700);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final url = item.previewUrl;

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                item.gradientColors.first,
                item.gradientColors.last,
                const Color(0xFF090B14),
              ],
            ),
          ),
        ),
        if (!_failed && url != null && url.isNotEmpty)
          Image.network(
            url,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_failed) setState(() => _failed = true);
              });
              return const SizedBox.shrink();
            },
          ),
        Container(
          color: _categoryTint(item.category).withValues(alpha: 0.14),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.18),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.78),
              ],
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _failed ? 'CARD' : item.category.toUpperCase(),
              style: TextStyle(
                color: _failed ? Colors.amberAccent : Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.black54,
                child: Icon(
                  item.mediaType == 'photo'
                      ? Icons.photo_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.subTag.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFC700),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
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

class ZapCutMediaTabsSheet extends StatefulWidget {
  final void Function(_ExploreClipItem item)? onSelectItem;

  const ZapCutMediaTabsSheet({super.key, this.onSelectItem});

  @override
  State<ZapCutMediaTabsSheet> createState() => _ZapCutMediaTabsSheetState();
}

class _ZapCutMediaTabsSheetState extends State<ZapCutMediaTabsSheet> {
  String _selectedCategory = 'Clips';
  String _selectedSubTag = 'All';
  List<_ExploreClipItem> _remoteItems = const [];
  bool _loadingRemote = true;

  @override
  void initState() {
    super.initState();
    _loadRemoteCatalog();
  }

  Future<void> _loadRemoteCatalog() async {
    final fetched = await _ZapCutExploreCatalog.fetchRemoteItems();
    if (!mounted) return;
    setState(() {
      _remoteItems = fetched;
      _loadingRemote = false;
    });
  }

  List<String> _subTagsForCategory(String category) {
    switch (category) {
      case 'Clips':
        return _ZapCutExploreCatalog.clipLanguages;
      case 'Festival':
        return _ZapCutExploreCatalog.festivalNames;
      case 'ZapCut':
        return _ZapCutExploreCatalog.animalTypes;
      case 'Social':
        return const ['All', 'Reels', 'Shorts'];
      case 'Picture':
        return const ['All', 'Frame'];
      default:
        return const ['All'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteIds = _remoteItems.map((e) => e.id).toSet();
    final combinedCatalog = <_ExploreClipItem>[
      ..._remoteItems,
      ..._ZapCutExploreCatalog.items.where((e) => !remoteIds.contains(e.id)),
    ];

    final filtered = combinedCatalog.where((item) {
      if (item.category != _selectedCategory) return false;
      if (_selectedSubTag != 'All' && item.subTag != _selectedSubTag) {
        return false;
      }
      return true;
    }).toList();

    final subTags = _subTagsForCategory(_selectedCategory);

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: Color(0xFF10131C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _ZapCutExploreCatalog.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final cat = _ZapCutExploreCatalog.categories[index];
                final active = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = cat;
                      _selectedSubTag = 'All';
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: subTags.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, index) {
                final tag = subTags[index];
                final active = tag == _selectedSubTag;
                return FilterChip(
                  label: Text(tag, style: const TextStyle(fontSize: 12)),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedSubTag = tag),
                );
              },
            ),
          ),
          if (_loadingRemote)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.68,
              ),
              itemCount: filtered.length,
              itemBuilder: (_, index) {
                final item = filtered[index];
                return GestureDetector(
                  onTap: () => widget.onSelectItem?.call(item),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _ExplorePosterArtwork(item: item),
                        Positioned(
                          left: 6,
                          right: 6,
                          bottom: 6,
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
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
    );
  }
}
