import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

class VideoSegment {
  final String id;
  final Duration start;
  final Duration end;
  final bool isMuted;
  final double volume;

  const VideoSegment({
    required this.id,
    required this.start,
    required this.end,
    this.isMuted = false,
    this.volume = 1.0,
  });

  Duration get duration => end - start;

  VideoSegment copyWith({
    String? id,
    Duration? start,
    Duration? end,
    bool? isMuted,
    double? volume,
  }) {
    return VideoSegment(
      id: id ?? this.id,
      start: start ?? this.start,
      end: end ?? this.end,
      isMuted: isMuted ?? this.isMuted,
      volume: volume ?? this.volume,
    );
  }
}

class ZapCutPlaybackController extends ChangeNotifier {
  final VideoPlayerController videoController;
  final List<VideoSegment> segments = [];

  final ValueNotifier<Duration> positionNotifier =
      ValueNotifier<Duration>(Duration.zero);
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
  VideoSegment get activeSegment =>
      segments[_activeSegmentIndex.clamp(0, segments.length - 1)];

  void _onTick() {
    if (!videoController.value.isInitialized || _isSeeking || segments.isEmpty) {
      return;
    }

    final pos = videoController.value.position;
    positionNotifier.value = pos;

    final idx = segments.indexWhere((s) => pos >= s.start && pos <= s.end);
    if (idx != -1 && idx != _activeSegmentIndex) {
      _activeSegmentIndex = idx;
      _applySegmentAudio(segments[idx]);
      notifyListeners();
    }
  }

  void _applySegmentAudio(VideoSegment seg) {
    final targetVol = seg.isMuted ? 0.0 : seg.volume.clamp(0.0, 1.0);
    if ((videoController.value.volume - targetVol).abs() > 0.01) {
      videoController.setVolume(targetVol);
    }
  }

  // SPLIT: Playback state ko bina chhede current position par clip split karna
  bool splitAtCurrentPosition() {
    final currentPos = videoController.value.position;
    final idx = segments.indexWhere(
      (s) =>
          currentPos > s.start + const Duration(milliseconds: 120) &&
          currentPos < s.end - const Duration(milliseconds: 120),
    );

    if (idx == -1) return false;

    final target = segments[idx];
    final firstPart = target.copyWith(
      id: '${target.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      end: currentPos,
    );
    final secondPart = target.copyWith(
      id: '${target.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      start: currentPos,
    );

    segments
      ..removeAt(idx)
      ..insertAll(idx, [firstPart, secondPart]);

    _activeSegmentIndex = idx + 1;
    _applySegmentAudio(segments[_activeSegmentIndex]);
    notifyListeners();
    return true;
  }

  // CUT: Current position ke aas-paas unwanted middle slice kaatna
  bool cutMiddleSlice(
      {Duration sliceDuration = const Duration(milliseconds: 1500)}) {
    final currentPos = videoController.value.position;
    final idx = segments.indexWhere(
      (s) => currentPos > s.start && currentPos < s.end,
    );
    if (idx == -1) return false;

    final target = segments[idx];
    final half = Duration(milliseconds: sliceDuration.inMilliseconds ~/ 2);
    final cutStart =
        (currentPos - half) < target.start ? target.start : (currentPos - half);
    final cutEnd =
        (currentPos + half) > target.end ? target.end : (currentPos + half);

    const minPart = Duration(milliseconds: 250);
    if ((cutStart - target.start) < minPart || (target.end - cutEnd) < minPart) {
      return splitAtCurrentPosition();
    }

    final leftPart = target.copyWith(
      id: '${target.id}_cutL_${DateTime.now().microsecondsSinceEpoch}',
      end: cutStart,
    );
    final rightPart = target.copyWith(
      id: '${target.id}_cutR_${DateTime.now().microsecondsSinceEpoch}',
      start: cutEnd,
    );

    segments
      ..removeAt(idx)
      ..insertAll(idx, [leftPart, rightPart]);

    _activeSegmentIndex = idx + 1;
    _applySegmentAudio(segments[_activeSegmentIndex]);
    notifyListeners();
    return true;
  }

  // TRIM: Active clip ka start point current position par set karna
  bool trimStartToCurrent() {
    if (segments.isEmpty) return false;
    final idx = _activeSegmentIndex.clamp(0, segments.length - 1);
    final seg = segments[idx];
    final pos = videoController.value.position;
    final maxStart = seg.end - const Duration(milliseconds: 250);
    if (maxStart <= Duration.zero) return false;

    final nextStart = pos < Duration.zero
        ? Duration.zero
        : (pos > maxStart ? maxStart : pos);

    segments[idx] = seg.copyWith(start: nextStart);
    notifyListeners();
    return true;
  }

  // TRIM: Active clip ka end point current position par set karna
  bool trimEndToCurrent() {
    if (segments.isEmpty) return false;
    final idx = _activeSegmentIndex.clamp(0, segments.length - 1);
    final seg = segments[idx];
    final pos = videoController.value.position;
    final minEnd = seg.start + const Duration(milliseconds: 250);
    final totalDur = videoController.value.duration;
    final nextEnd = pos < minEnd ? minEnd : (pos > totalDur ? totalDur : pos);

    segments[idx] = seg.copyWith(end: nextEnd);
    notifyListeners();
    return true;
  }

  // PRECUT: Exact start aur end range set karna
  bool precutRange({required Duration newStart, required Duration newEnd}) {
    if (segments.isEmpty) return false;
    final idx = _activeSegmentIndex.clamp(0, segments.length - 1);
    final seg = segments[idx];
    final totalDur = videoController.value.duration;

    final clampedStart = newStart < Duration.zero
        ? Duration.zero
        : (newStart > totalDur ? totalDur : newStart);
    final clampedEnd = newEnd < clampedStart + const Duration(milliseconds: 250)
        ? (clampedStart + const Duration(milliseconds: 250))
        : (newEnd > totalDur ? totalDur : newEnd);

    segments[idx] = seg.copyWith(start: clampedStart, end: clampedEnd);
    notifyListeners();
    return true;
  }

  // MUTE CLIP: Active clip ka mute toggle aur turant audio apply karna
  void toggleActiveClipMute() {
    if (segments.isEmpty) return;
    final idx = _activeSegmentIndex.clamp(0, segments.length - 1);
    final seg = segments[idx];
    final updated = seg.copyWith(isMuted: !seg.isMuted);
    segments[idx] = updated;
    _applySegmentAudio(updated);
    notifyListeners();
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
