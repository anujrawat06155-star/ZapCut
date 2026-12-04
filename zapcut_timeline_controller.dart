import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

class VideoSegment {
  final String id;
  final Duration start;
  final Duration end;
  bool isMuted;
  double volume;

  VideoSegment({
    required this.id,
    required this.start,
    required this.end,
    this.isMuted = false,
    this.volume = 1.0,
  });

  Duration get duration => end - start;
}

class ZapCutPlaybackController extends ChangeNotifier {
  final VideoPlayerController videoController;
  final List<VideoSegment> segments = [];

  final ValueNotifier<Duration> positionNotifier = ValueNotifier(Duration.zero);
  int _activeSegmentIndex = 0;
  bool _isSeeking = false;

  ZapCutPlaybackController(this.videoController) {
    final total = videoController.value.duration;
    segments.add(
      VideoSegment(
        id: 'seg_0',
        start: Duration.zero,
        end: total,
      ),
    );
    videoController.addListener(_onTick);
  }

  int get activeSegmentIndex => _activeSegmentIndex;
  VideoSegment get activeSegment => segments[_activeSegmentIndex];

  void _onTick() {
    if (!videoController.value.isInitialized || _isSeeking) return;

    final pos = videoController.value.position;
    positionNotifier.value = pos;

    // Bina video pause/re-init kiye active segment track karein
    final idx = segments.indexWhere((s) => pos >= s.start && pos < s.end);
    if (idx != -1 && idx != _activeSegmentIndex) {
      _activeSegmentIndex = idx;
      _applySegmentAudio(segments[idx]);
      notifyListeners();
    }
  }

  void _applySegmentAudio(VideoSegment seg) {
    final targetVol = seg.isMuted ? 0.0 : seg.volume;
    if ((videoController.value.volume - targetVol).abs() > 0.01) {
      videoController.setVolume(targetVol);
    }
  }

  /// InShot-style instant split: Playback state ko bina chhede split karta hai
  bool splitAtCurrentPosition() {
    final currentPos = videoController.value.position;
    final idx = segments.indexWhere(
      (s) => currentPos > s.start + const Duration(milliseconds: 120) &&
             currentPos < s.end - const Duration(milliseconds: 120),
    );

    if (idx == -1) return false;

    final target = segments[idx];
    final firstPart = VideoSegment(
      id: '${target.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      start: target.start,
      end: currentPos,
      isMuted: target.isMuted,
      volume: target.volume,
    );
    final secondPart = VideoSegment(
      id: '${target.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      start: currentPos,
      end: target.end,
      isMuted: target.isMuted,
      volume: target.volume,
    );

    segments
      ..removeAt(idx)
      ..insertAll(idx, [firstPart, secondPart]);

    _activeSegmentIndex = idx + 1;
    // Note: yahan videoController.play() ya pause() dubara call nahi kar rahe,
    // isliye chal rahi video bilkul nahi rukegi.
    notifyListeners();
    return true;
  }

  Future<void> seekToTimeline(Duration position) async {
    _isSeeking = true;
    await videoController.seekTo(position);
    positionNotifier.value = position;
    _isSeeking = false;
  }

  @override
  void dispose() {
    videoController.removeListener(_onTick);
    positionNotifier.dispose();
    super.dispose();
  }
}
