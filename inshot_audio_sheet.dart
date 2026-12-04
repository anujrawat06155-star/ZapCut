import 'package:flutter/material.dart';

class AudioTrackItem {
  final String id;
  final String title;
  final String subtitle;
  final String durationText;
  final String filePath;

  const AudioTrackItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationText,
    required this.filePath,
  });
}

class InShotStyleAudioSheet extends StatefulWidget {
  final List<AudioTrackItem> myMusicList;
  final List<AudioTrackItem> featuredList;
  final List<AudioTrackItem> effectsList;
  final VoidCallback onExtractFromVideo;
  final VoidCallback onPickFromDevice;
  final ValueChanged<AudioTrackItem> onUseTrack;

  const InShotStyleAudioSheet({
    super.key,
    required this.myMusicList,
    required this.featuredList,
    required this.effectsList,
    required this.onExtractFromVideo,
    required this.onPickFromDevice,
    required this.onUseTrack,
  });

  @override
  State<InShotStyleAudioSheet> createState() => _InShotStyleAudioSheetState();
}

class _InShotStyleAudioSheetState extends State<InShotStyleAudioSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _previewingId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color: Color(0xFF16161A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Bade & Clear InShot-style Tabs
          TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFFFF4D6D),
            indicatorWeight: 3.5,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(height: 52, text: 'Featured'),
              Tab(height: 52, text: 'My Music'),
              Tab(height: 52, text: 'Effects'),
            ],
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Gaana ya audio search karein...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 15),
                prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 22),
                filled: true,
                fillColor: const Color(0xFF23232A),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTrackList(widget.featuredList, showTopActions: false),
                _buildTrackList(widget.myMusicList, showTopActions: true),
                _buildTrackList(widget.effectsList, showTopActions: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackList(
    List<AudioTrackItem> tracks, {
    required bool showTopActions,
  }) {
    final filtered = _searchQuery.isEmpty
        ? tracks
        : tracks
            .where((t) =>
                t.title.toLowerCase().contains(_searchQuery) ||
                t.subtitle.toLowerCase().contains(_searchQuery))
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        if (showTopActions) ...[
          // Bada "Extract audio from video" Card
          _BigActionCard(
            icon: Icons.video_library_rounded,
            accentColor: const Color(0xFFFF4D6D),
            title: 'Extract audio from video',
            subtitle: 'Kisi bhi video se seedha audio nikalein',
            onTap: widget.onExtractFromVideo,
          ),
          const SizedBox(height: 10),
          // Bada "Open from Phone Storage" Card
          _BigActionCard(
            icon: Icons.folder_open_rounded,
            accentColor: const Color(0xFF4EA8DE),
            title: 'Phone Storage se Audio Chunein',
            subtitle: 'MP3, WAV, AAC files browse karein',
            onTap: widget.onPickFromDevice,
          ),
          const SizedBox(height: 14),
        ],
        ...filtered.map((item) {
          final isSelected = _previewingId == item.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF2A2633)
                  : const Color(0xFF202026),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? const Color(0xFFFF4D6D) : Colors.white10,
                width: 1.2,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _previewingId = item.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    // Bada 52x52 Music Icon Box
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4D6D), Color(0xFFFF8FA3)],
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        isSelected
                            ? Icons.pause_rounded
                            : Icons.music_note_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Bada Clear Title & Duration
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.subtitle}  •  ${item.durationText}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Bada "USE" Button
                    ElevatedButton(
                      onPressed: () => widget.onUseTrack(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4D6D),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(74, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Use',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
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
  }
}

class _BigActionCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BigActionCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF24242C),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accentColor, size: 26),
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
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
