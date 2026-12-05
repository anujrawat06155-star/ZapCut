import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ZapCutStickerItem {
  final String id;
  final String label;
  final String category;
  final String? emoji;
  final String? assetPath;
  final String? imageUrl;
  final Color accentColor;
  final bool isAnimated;

  const ZapCutStickerItem({
    required this.id,
    required this.label,
    required this.category,
    this.emoji,
    this.assetPath,
    this.imageUrl,
    this.accentColor = const Color(0xFF00C4B4),
    this.isAnimated = false,
  });
}

class PlacedSticker {
  final String instanceId;
  final ZapCutStickerItem item;
  final File? customFile;
  Offset position;
  double scale;
  double rotation;

  PlacedSticker({
    required this.instanceId,
    required this.item,
    this.customFile,
    this.position = const Offset(140, 140),
    this.scale = 1.0,
    this.rotation = 0.0,
  });
}

const List<ZapCutStickerItem> kZapCutStickers = [
  // Trending
  ZapCutStickerItem(id: 's1', label: 'Subscribe', category: 'Trending', emoji: '🔔', accentColor: Color(0xFFFF3B5C), isAnimated: true),
  ZapCutStickerItem(id: 's2', label: 'Like & Share', category: 'Trending', emoji: '👍', accentColor: Color(0xFF2979FF), isAnimated: true),
  ZapCutStickerItem(id: 's3', label: 'Hot Trend', category: 'Trending', emoji: '🔥', accentColor: Color(0xFFFF6D00), isAnimated: true),
  ZapCutStickerItem(id: 's4', label: 'Crown', category: 'Trending', emoji: '👑', accentColor: Color(0xFFFFC107)),
  ZapCutStickerItem(id: 's5', label: 'Breaking', category: 'Trending', emoji: '🚨', accentColor: Color(0xFFD50000)),
  ZapCutStickerItem(id: 's6', label: 'Sparkles', category: 'Trending', emoji: '✨', accentColor: Color(0xFFE040FB), isAnimated: true),

  // Neon Effect
  ZapCutStickerItem(id: 'n1', label: 'Neon Lightning', category: 'Neon Effect', emoji: '⚡', accentColor: Color(0xFF00E5FF), isAnimated: true),
  ZapCutStickerItem(id: 'n2', label: 'Neon Heart', category: 'Neon Effect', emoji: '💖', accentColor: Color(0xFFFF1744), isAnimated: true),
  ZapCutStickerItem(id: 'n3', label: 'Neon Star', category: 'Neon Effect', emoji: '🌟', accentColor: Color(0xFF76FF03), isAnimated: true),
  ZapCutStickerItem(id: 'n4', label: 'Neon Music', category: 'Neon Effect', emoji: '🎵', accentColor: Color(0xFFD500F9), isAnimated: true),

  // Celebrate
  ZapCutStickerItem(id: 'c1', label: 'Party Popper', category: 'Celebrate', emoji: '🎉', accentColor: Color(0xFFFFAB00), isAnimated: true),
  ZapCutStickerItem(id: 'c2', label: 'Fireworks', category: 'Celebrate', emoji: '🎆', accentColor: Color(0xFFFF4081), isAnimated: true),
  ZapCutStickerItem(id: 'c3', label: 'Cake', category: 'Celebrate', emoji: '🎂', accentColor: Color(0xFFFF80AB)),
  ZapCutStickerItem(id: 'c4', label: 'Balloon', category: 'Celebrate', emoji: '🎈', accentColor: Color(0xFF40C4FF)),

  // Fitness
  ZapCutStickerItem(id: 'f1', label: 'Strong', category: 'Fitness', emoji: '💪', accentColor: Color(0xFF00E676)),
  ZapCutStickerItem(id: 'f2', label: 'Trophy', category: 'Fitness', emoji: '🏆', accentColor: Color(0xFFFFD600)),
  ZapCutStickerItem(id: 'f3', label: 'Goal', category: 'Fitness', emoji: '🎯', accentColor: Color(0xFFFF5252)),
  ZapCutStickerItem(id: 'f4', label: 'Timer', category: 'Fitness', emoji: '⏱️', accentColor: Color(0xFF448AFF)),

  // Love
  ZapCutStickerItem(id: 'l1', label: 'Love Eyes', category: 'Love', emoji: '😍', accentColor: Color(0xFFFF1744), isAnimated: true),
  ZapCutStickerItem(id: 'l2', label: 'Flying Kiss', category: 'Love', emoji: '😘', accentColor: Color(0xFFFF4081)),
  ZapCutStickerItem(id: 'l3', label: 'Couple Heart', category: 'Love', emoji: '💘', accentColor: Color(0xFFF50057), isAnimated: true),
  ZapCutStickerItem(id: 'l4', label: 'Rose', category: 'Love', emoji: '🌹', accentColor: Color(0xFFD50000)),

  // Emoji
  ZapCutStickerItem(id: 'e1', label: 'Laugh', category: 'Emoji', emoji: '😂', accentColor: Color(0xFFFFD54F)),
  ZapCutStickerItem(id: 'e2', label: 'Cool', category: 'Emoji', emoji: '😎', accentColor: Color(0xFF4FC3F7)),
  ZapCutStickerItem(id: 'e3', label: 'Shocked', category: 'Emoji', emoji: '😱', accentColor: Color(0xFFFF8A65)),
  ZapCutStickerItem(id: 'e4', label: 'Thinking', category: 'Emoji', emoji: '🤔', accentColor: Color(0xFFFFCA28)),
  ZapCutStickerItem(id: 'e5', label: 'Clap', category: 'Emoji', emoji: '👏', accentColor: Color(0xFFFFB74D)),
  ZapCutStickerItem(id: 'e6', label: '100', category: 'Emoji', emoji: '💯', accentColor: Color(0xFFFF5252)),
];

class InShotStickerSheet extends StatefulWidget {
  final ValueChanged<PlacedSticker> onStickerSelected;

  const InShotStickerSheet({
    super.key,
    required this.onStickerSelected,
  });

  @override
  State<InShotStickerSheet> createState() => _InShotStickerSheetState();
}

class _InShotStickerSheetState extends State<InShotStickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedCategory = 'Trending';
  String _searchQuery = '';
  int _selectedTopTab = 1; // 1 = Stickers, 2 = Emoji

  final List<String> _categories = const [
    'Trending',
    'Neon Effect',
    'Celebrate',
    'Fitness',
    'Love',
    'Emoji',
  ];

  List<ZapCutStickerItem> get _filteredStickers {
    return kZapCutStickers.where((item) {
      final matchesCategory = _selectedTopTab == 2
          ? item.category == 'Emoji'
          : (_selectedCategory == 'Trending' || item.category == _selectedCategory);

      final matchesQuery = _searchQuery.trim().isEmpty ||
          item.label.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final placed = PlacedSticker(
      instanceId: DateTime.now().microsecondsSinceEpoch.toString(),
      item: const ZapCutStickerItem(
        id: 'custom_gallery',
        label: 'Custom Sticker',
        category: 'Gallery',
      ),
      customFile: File(picked.path),
    );

    widget.onStickerSelected(placed);
    if (mounted) Navigator.pop(context);
  }

  Widget _buildStickerTile(ZapCutStickerItem item) {
    return GestureDetector(
      onTap: () {
        final placed = PlacedSticker(
          instanceId: DateTime.now().microsecondsSinceEpoch.toString(),
          item: item,
        );
        widget.onStickerSelected(placed);
        Navigator.pop(context);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF25262B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.assetPath != null)
                    Image.asset(item.assetPath!, width: 42, height: 42, fit: BoxFit.contain)
                  else if (item.imageUrl != null)
                    Image.network(item.imageUrl!, width: 42, height: 42, fit: BoxFit.contain)
                  else
                    Text(
                      item.emoji ?? '⭐',
                      style: const TextStyle(fontSize: 34),
                    ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (item.isAnimated)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: item.accentColor.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'GIF',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stickers = _filteredStickers;

    return Container(
      height: MediaQuery.of(context).size.height * 0.58,
      decoration: const BoxDecoration(
        color: Color(0xFF18191D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.add_photo_alternate_outlined, color: Colors.white70),
                  tooltip: 'Gallery Sticker',
                ),
                const SizedBox(width: 4),
                ChoiceChip(
                  label: const Text('Stickers'),
                  selected: _selectedTopTab == 1,
                  onSelected: (_) => setState(() => _selectedTopTab = 1),
                  selectedColor: const Color(0xFFFFC107),
                  labelStyle: TextStyle(
                    color: _selectedTopTab == 1 ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: const Color(0xFF25262B),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Emoji'),
                  selected: _selectedTopTab == 2,
                  onSelected: (_) => setState(() => _selectedTopTab = 2),
                  selectedColor: const Color(0xFFFFC107),
                  labelStyle: TextStyle(
                    color: _selectedTopTab == 2 ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: const Color(0xFF25262B),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check, color: Color(0xFFFFC107)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search stickers, neon, love, fitness...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF25262B),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_selectedTopTab != 2)
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final active = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? Colors.white.withOpacity(0.16) : const Color(0xFF25262B),
                        borderRadius: BorderRadius.circular(20),
                        border: active ? Border.all(color: const Color(0xFFFFC107)) : null,
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: active ? const Color(0xFFFFC107) : Colors.white70,
                          fontSize: 12,
                          fontWeight: active ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: stickers.isEmpty
                ? const Center(
                    child: Text(
                      'Koi sticker nahi mila',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: stickers.length,
                    itemBuilder: (context, index) => _buildStickerTile(stickers[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
