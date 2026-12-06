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
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

enum _StudioMode { hub, video, photo, collage }

class _RatioOption {
  final String label;
  final String shortTag;
  final double ratio;
  final int exportWidth;
  final int exportHeight;
  final IconData platformIcon;
  final Color platformColor;

  const _RatioOption({
    required this.label,
    required this.shortTag,
    required this.ratio,
    required this.exportWidth,
    required this.exportHeight,
    this.platformIcon = Icons.aspect_ratio,
    this.platformColor = Colors.amber,
  });
}

class _FilterPreset {
  final String name;
  final List<double>? matrix;

  const _FilterPreset({required this.name, this.matrix});
}

class _EffectPreset {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  final double defaultStrength;

  const _EffectPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    this.defaultStrength = 0.85,
  });
}

class _BackgroundPreset {
  final String name;
  final List<Color> colors;

  const _BackgroundPreset({required this.name, required this.colors});
}

class _VoicePreset {
  final String id;
  final String name;
  final String tag;
  final IconData icon;
  final Color color;
  final double pitchScale;
  final double brightnessShift;

  const _VoicePreset({
    required this.id,
    required this.name,
    required this.tag,
    required this.icon,
    required this.color,
    this.pitchScale = 1.0,
    this.brightnessShift = 0.0,
  });
}

class _AnimPreset {
  final String id;
  final String name;
  final String category;
  final IconData icon;

  const _AnimPreset({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
  });
}

class _StickerItem {
  final String id;
  final String label;
  final String category;
  final IconData icon;
  final Color color;
  final bool isGif;
  final bool isTextBadge;

  const _StickerItem({
    required this.id,
    required this.label,
    required this.category,
    required this.icon,
    required this.color,
    this.isGif = false,
    this.isTextBadge = false,
  });
}

class _StickerPackSpec {
  final String id;
  final String title;
  final int count;
  final IconData icon;
  final Color accent;
  final List<String> sampleTags;

  const _StickerPackSpec({
    required this.id,
    required this.title,
    required this.count,
    required this.icon,
    required this.accent,
    required this.sampleTags,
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

class _SongTrackSpec {
  final String title;
  final String artist;
  final String language;
  final String mood;
  final String durationText;
  final Color accent;

  const _SongTrackSpec({
    required this.title,
    required this.artist,
    required this.language,
    required this.mood,
    required this.durationText,
    required this.accent,
  });
}

class _SfxItemSpec {
  final String name;
  final String category;
  final IconData icon;
  final Color color;

  const _SfxItemSpec({
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _ClipSegment {
  final String id;
  final File file;
  final double sourceDurationMs;
  double startMs;
  double endMs;
  String storyRole;
  bool isFreeze;
  double? freezeAtMs;
  bool isMuted;

  _ClipSegment({
    required this.id,
    required this.file,
    required this.sourceDurationMs,
    required this.startMs,
    required this.endMs,
    this.storyRole = 'Middle',
    this.isFreeze = false,
    this.freezeAtMs,
    this.isMuted = false,
  });

  double get durationMs => (endMs - startMs).clamp(100.0, sourceDurationMs);

  _ClipSegment clone({String? newId}) {
    return _ClipSegment(
      id: newId ?? '${id}_copy_${DateTime.now().microsecondsSinceEpoch}',
      file: file,
      sourceDurationMs: sourceDurationMs,
      startMs: startMs,
      endMs: endMs,
      storyRole: storyRole,
      isFreeze: isFreeze,
      freezeAtMs: freezeAtMs,
      isMuted: isMuted,
    );
  }
}

class _DirectorPlanItem {
  final String actionType;
  final String title;
  final String detail;
  final double targetGlobalMs;
  final IconData icon;
  final Color color;

  const _DirectorPlanItem({
    required this.actionType,
    required this.title,
    required this.detail,
    required this.targetGlobalMs,
    required this.icon,
    required this.color,
  });
}

class _MistakeIssue {
  final String id;
  final String category;
  final String title;
  final String fixLabel;
  final double targetGlobalMs;
  final IconData icon;
  final Color color;

  const _MistakeIssue({
    required this.id,
    required this.category,
    required this.title,
    required this.fixLabel,
    required this.targetGlobalMs,
    required this.icon,
    required this.color,
  });
}

class _EmotionSoundOption {
  final String id;
  final String emotionLabel;
  final String soundTitle;
  final String fxNote;
  final IconData icon;
  final Color color;

  const _EmotionSoundOption({
    required this.id,
    required this.emotionLabel,
    required this.soundTitle,
    required this.fxNote,
    required this.icon,
    required this.color,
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
  final AudioRecorder _audioRecorder = AudioRecorder();

  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final GlobalKey _photoBoundaryKey = GlobalKey();
  final GlobalKey _collageBoundaryKey = GlobalKey();

  final TextEditingController _textInputController =
      TextEditingController(text: 'ZapCut Pro');
  final TextEditingController _thumbnailTitleController =
      TextEditingController(text: 'BIG REVEAL!');
  final TextEditingController _stickerSearchController = TextEditingController();

  _StudioMode _mode = _StudioMode.hub;

  VideoPlayerController? _controller;
  String? _loadedFilePath;
  bool _isSwitchingController = false;
  bool _isDraggingTimeline = false;

  Uint8List? _lastCapturedBytes;
  bool _isCapturing = false;
  String _lastCaptureInfo = '';

  VideoPlayerController? _pipVideoController;
  File? _pipMediaFile;
  bool _pipIsVideo = false;
  Offset _pipOffset = const Offset(70, -60);
  double _pipScale = 0.34;
  bool _pipShowBorder = true;

  // InShot-style Effect states
  String _effectCategory = 'Basic';
  String _selectedEffectId = 'none';
  double _effectIntensity = 0.85;
  double _effectDurationSec = 2.0; // 1.0s, 2.0s, 3.0s, 99.0 (Full)
  double _effectStartMs = 0.0;

  // Sticker Studio state
  String _stickerMainTab = 'GIF';
  String _stickerCategory = 'Trending';
  String _stickerSearchQuery = '';
  String? _selectedStickerId;
  final Set<String> _addedStickers = {};
  final Map<String, Offset> _stickerOffsets = {};
  final Map<String, double> _stickerScales = {};
  final Set<String> _downloadedPackIds = {'social_media'};
  File? _importedCustomStickerFile;
  bool _cutoutFocusMode = false;

  String _animTab = 'In';
  String _selectedInAnim = 'Fade In';
  String _selectedOutAnim = 'Fade Out';
  String _selectedComboAnim = 'Zoom Pop';
  String _selectedLoopAnim = 'Pulse';

  double _cropZoomScale = 1.0;
  String _cropPresetTag = 'Auto';
  int _quarterTurns = 0;
  bool _flipHorizontal = false;
  bool _flipVertical = false;

  final List<_ClipSegment> _segments = [];
  int _selectedSegmentIndex = 0;
  double _cursorMs = 0.0;
  bool _expandPreview = false;

  bool _thumbnailModeActive = false;
  bool _showThumbnailBanner = true;
  String _thumbnailBadge = 'CLICKBAIT';
  Alignment _thumbnailTitleAlign = Alignment.topLeft;
  double _thumbnailFontSize = 15.0;
  bool _thumbnailHighlightBox = true;
  bool _isSavingThumbnail = false;

  double _previewZoomScale = 1.0;
  String _activeEmotionSoundTag = '';
  final Set<String> _fixedIssueIds = {};

  String _selectedExportRes = '1080p';
  int _selectedExportFps = 30;

  String _audioSubTab = 'Songs';
  String _songLangFilter = 'Hindi';
  String _sfxCategoryFilter = 'Popular';
  File? _attachedAudioFile;
  String? _selectedAudioLabel;
  bool _isAudioPlaying = false;
  double _bgMusicVolumePercent = 75.0;
  bool _isRecordingMic = false;
  int _countdownSec = 0;
  Timer? _countdownTimer;

  File? _photoFile;
  int _photoFilterIndex = 0;
  int _photoBlendIndex = 0;
  double _photoBrightness = 0.0;
  int _photoQuarterTurns = 0;
  bool _photoFlipH = false;
  bool _photoShowText = false;
  Color _photoTextColor = Colors.white;
  Offset _photoTextOffset = Offset.zero;
  double _photoFrameBorder = 0.0;
  int _photoRatioIndex = 3;
  bool _isSavingPhoto = false;

  List<File> _collageFiles = [];
  String _collageLayoutType = 'Grid';
  int _collageBlendIndex = 0;
  int _selectedCollageSlot = 0;
  bool _collageSmartFit = true;
  double _collageGap = 6.0;
  double _collageRadius = 10.0;
  int _collageBgIndex = 0;
  int _collageRatioIndex = 2;
  final List<Offset> _freestyleOffsets = [];
  bool _isSavingCollage = false;

  static const List<({String name, Color tint, IconData icon})>
      _blendModesList = [
    (name: 'Basic', tint: Colors.transparent, icon: Icons.auto_awesome),
    (name: 'Comic', tint: Color(0x33FFD54F), icon: Icons.bolt),
    (name: 'RGB Pop', tint: Color(0x2E00E5FF), icon: Icons.gradient),
    (name: 'Rose Glow', tint: Color(0x33FF4081), icon: Icons.favorite),
    (name: 'Starlight', tint: Color(0x33FFE082), icon: Icons.star),
    (name: 'Dreamy', tint: Color(0x33CE93D8), icon: Icons.cloud),
    (name: 'Frosted', tint: Color(0x2EB2EBF2), icon: Icons.ac_unit),
  ];

  static const List<String> _effectCategories = [
    'Basic',
    'Glitch',
    'Vibrate',
    'Shake',
    'Twist',
    'Fade',
    'Film',
    'Blur',
    'Beats',
    'Analog',
    'Split',
    'Retro',
    'Retro2',
    'Lens',
    'Bling',
    'Glass',
    'Netting',
    'Weather',
    'Celebrate',
    'Style',
    'Distort',
  ];

  static const List<_EffectPreset> _effectsList = [
    // Basic
    _EffectPreset(id: 'none', name: 'Original', category: 'Basic', icon: Icons.block, color: Colors.white54, defaultStrength: 0.0),
    _EffectPreset(id: 'jump_zoom', name: 'Jump Zoom', category: 'Basic', icon: Icons.zoom_in, color: Colors.amber),
    _EffectPreset(id: 'slow_zoom', name: 'Slow Zoom', category: 'Basic', icon: Icons.motion_photos_on, color: Colors.cyanAccent),
    _EffectPreset(id: 'zoom_out', name: 'Zoom Out', category: 'Basic', icon: Icons.zoom_out, color: Colors.orangeAccent),
    _EffectPreset(id: 'tremble', name: 'Tremble', category: 'Basic', icon: Icons.vibration, color: Colors.pinkAccent),
    _EffectPreset(id: 'bounce', name: 'Bounce', category: 'Basic', icon: Icons.keyboard_double_arrow_up, color: Colors.lightGreenAccent),
    _EffectPreset(id: 'thrill', name: 'Thrill', category: 'Basic', icon: Icons.whatshot, color: Colors.deepOrangeAccent),
    _EffectPreset(id: 'roll', name: 'Roll', category: 'Basic', icon: Icons.rotate_right, color: Colors.lightBlueAccent),

    // Glitch
    _EffectPreset(id: 'glitch_rgb', name: 'RGB Glitch', category: 'Glitch', icon: Icons.bolt, color: Colors.redAccent),
    _EffectPreset(id: 'scan_flash', name: 'Flash Pulse', category: 'Glitch', icon: Icons.flash_on, color: Colors.yellowAccent),
    _EffectPreset(id: 'vhs_shift', name: 'VHS Shift', category: 'Glitch', icon: Icons.tv, color: Colors.cyanAccent),
    _EffectPreset(id: 'flicker_pro', name: 'Flicker', category: 'Glitch', icon: Icons.fluorescent, color: Colors.purpleAccent),
    _EffectPreset(id: 'noise', name: 'Noise', category: 'Glitch', icon: Icons.grain, color: Colors.grey),
    _EffectPreset(id: 'convex', name: 'Convex', category: 'Glitch', icon: Icons.lens, color: Colors.amber),
    _EffectPreset(id: 'ghost', name: 'Ghost', category: 'Glitch', icon: Icons.blur_on, color: Colors.purpleAccent),
    _EffectPreset(id: 'jpeg', name: 'JPEG', category: 'Glitch', icon: Icons.broken_image, color: Colors.orangeAccent),

    // Vibrate
    _EffectPreset(id: 'vibrate_fast', name: 'Vibrate', category: 'Vibrate', icon: Icons.sensors, color: Colors.greenAccent),
    _EffectPreset(id: 'beat_punch', name: 'Beat Punch', category: 'Vibrate', icon: Icons.graphic_eq, color: Colors.amber),
    _EffectPreset(id: 'pulse_ring', name: 'Pulse Zoom', category: 'Vibrate', icon: Icons.radio_button_checked, color: Colors.pinkAccent),
    _EffectPreset(id: 'strobe', name: 'Strobe', category: 'Vibrate', icon: Icons.flash_auto, color: Colors.yellowAccent),
    _EffectPreset(id: 'flash', name: 'Flash', category: 'Vibrate', icon: Icons.flare, color: Colors.white),
    _EffectPreset(id: 'flip', name: 'Flip', category: 'Vibrate', icon: Icons.flip, color: Colors.amber),
    _EffectPreset(id: 'multi', name: 'Multi', category: 'Vibrate', icon: Icons.filter_none, color: Colors.pinkAccent),
    _EffectPreset(id: 'leap', name: 'Leap', category: 'Vibrate', icon: Icons.arrow_upward, color: Colors.lightGreenAccent),
    _EffectPreset(id: 'node', name: 'Node', category: 'Vibrate', icon: Icons.hub, color: Colors.purpleAccent),

    // Shake
    _EffectPreset(id: 'shake_pro', name: 'Shake Pro', category: 'Shake', icon: Icons.waves, color: Colors.purpleAccent),
    _EffectPreset(id: 'earthquake', name: 'Earthquake', category: 'Shake', icon: Icons.crisis_alert, color: Colors.deepOrangeAccent),
    _EffectPreset(id: 'swing_shake', name: 'Swing Shake', category: 'Shake', icon: Icons.swap_horiz, color: Colors.cyanAccent),
    _EffectPreset(id: 'left', name: 'Left', category: 'Shake', icon: Icons.arrow_back, color: Colors.cyanAccent),
    _EffectPreset(id: 'flutter', name: 'Flutter', category: 'Shake', icon: Icons.air, color: Colors.amber),
    _EffectPreset(id: 'bass', name: 'Bass', category: 'Shake', icon: Icons.speaker, color: Colors.redAccent),
    _EffectPreset(id: 'cam_shake', name: 'Cam Shake', category: 'Shake', icon: Icons.videocam, color: Colors.pinkAccent),

    // Twist
    _EffectPreset(id: 'twist_wave', name: 'Twist Wave', category: 'Twist', icon: Icons.sync, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'skew_warp', name: 'Warp Skew', category: 'Twist', icon: Icons.transform, color: Colors.amber),
    _EffectPreset(id: 'wave_roll', name: 'Wave Roll', category: 'Twist', icon: Icons.waves, color: Colors.pinkAccent),
    _EffectPreset(id: 'soul', name: 'Soul', category: 'Twist', icon: Icons.auto_awesome, color: Colors.purpleAccent),
    _EffectPreset(id: 'choppy', name: 'Choppy', category: 'Twist', icon: Icons.content_cut, color: Colors.amber),
    _EffectPreset(id: 'elastic', name: 'Elastic', category: 'Twist', icon: Icons.open_with, color: Colors.pinkAccent),
    _EffectPreset(id: 'sway', name: 'Sway', category: 'Twist', icon: Icons.swap_horiz, color: Colors.lightGreenAccent),
    _EffectPreset(id: 'circle', name: 'Circle', category: 'Twist', icon: Icons.circle_outlined, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'raindrop', name: 'Raindrop', category: 'Twist', icon: Icons.water_drop, color: Colors.cyanAccent),
    _EffectPreset(id: 'tilt_x', name: 'Tilt X', category: 'Twist', icon: Icons.stay_current_landscape, color: Colors.orangeAccent),
    _EffectPreset(id: 'tilt_y', name: 'Tilt Y', category: 'Twist', icon: Icons.stay_current_portrait, color: Colors.amber),

    // Fade
    _EffectPreset(id: 'black', name: 'Black', category: 'Fade', icon: Icons.brightness_2, color: Colors.white70),
    _EffectPreset(id: 'blur', name: 'Blur', category: 'Fade', icon: Icons.blur_circular, color: Colors.cyanAccent),
    _EffectPreset(id: 'glass', name: 'Glass', category: 'Fade', icon: Icons.window, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'mosaic', name: 'Mosaic', category: 'Fade', icon: Icons.grid_4x4, color: Colors.amber),

    // Film
    _EffectPreset(id: 'bw', name: 'B&W', category: 'Film', icon: Icons.monochrome_photos, color: Colors.white70),
    _EffectPreset(id: 'focus', name: 'Focus', category: 'Film', icon: Icons.center_focus_strong, color: Colors.cyanAccent),
    _EffectPreset(id: 'zoom_film', name: 'Zoom', category: 'Film', icon: Icons.zoom_in_map, color: Colors.amber),
    _EffectPreset(id: 'shutter', name: 'Shutter', category: 'Film', icon: Icons.camera, color: Colors.pinkAccent),

    // Blur
    _EffectPreset(id: 'blur_bass', name: 'Bass', category: 'Blur', icon: Icons.blur_linear, color: Colors.redAccent),
    _EffectPreset(id: 'blur_circle', name: 'Circle', category: 'Blur', icon: Icons.lens_blur, color: Colors.cyanAccent),
    _EffectPreset(id: 'blur_diamond', name: 'Diamond', category: 'Blur', icon: Icons.diamond, color: Colors.amber),
    _EffectPreset(id: 'blur_hexagon', name: 'Hexagon', category: 'Blur', icon: Icons.hexagon, color: Colors.purpleAccent),

    // Beats
    _EffectPreset(id: 'beat_zoom', name: 'Zoom', category: 'Beats', icon: Icons.graphic_eq, color: Colors.amber),
    _EffectPreset(id: 'beat_soul', name: 'Soul', category: 'Beats', icon: Icons.music_note, color: Colors.pinkAccent),
    _EffectPreset(id: 'beat_shake', name: 'Shake', category: 'Beats', icon: Icons.vibration, color: Colors.redAccent),
    _EffectPreset(id: 'beat_white', name: 'White', category: 'Beats', icon: Icons.wb_incandescent, color: Colors.white),

    // Analog
    _EffectPreset(id: 'bright', name: 'Bright', category: 'Analog', icon: Icons.wb_sunny, color: Colors.yellowAccent),
    _EffectPreset(id: 'analog_rgb', name: 'RGB', category: 'Analog', icon: Icons.gradient, color: Colors.pinkAccent),
    _EffectPreset(id: 'analog_noise', name: 'Noise', category: 'Analog', icon: Icons.texture, color: Colors.cyanAccent),
    _EffectPreset(id: 'date', name: 'Date', category: 'Analog', icon: Icons.calendar_today, color: Colors.orangeAccent),
    _EffectPreset(id: 'short_film', name: 'Short Film', category: 'Analog', icon: Icons.movie, color: Colors.amber),
    _EffectPreset(id: 'super_8', name: 'Super 8', category: 'Analog', icon: Icons.theaters, color: Colors.brown),
    _EffectPreset(id: 'analog_flicker', name: 'Flicker', category: 'Analog', icon: Icons.lightbulb, color: Colors.purpleAccent),
    _EffectPreset(id: 'classic', name: 'Classic', category: 'Analog', icon: Icons.photo_camera, color: Colors.lightGreenAccent),

    // Split
    _EffectPreset(id: 'split_2', name: 'Split 2x', category: 'Split', icon: Icons.vertical_split, color: Colors.amber),
    _EffectPreset(id: 'split_4', name: 'Split 4x', category: 'Split', icon: Icons.grid_view, color: Colors.greenAccent),
    _EffectPreset(id: 'split_nine', name: 'Nine', category: 'Split', icon: Icons.grid_3x3, color: Colors.cyanAccent),
    _EffectPreset(id: 'split_kaleido', name: 'Kaleido', category: 'Split', icon: Icons.auto_awesome_mosaic, color: Colors.purpleAccent),

    // Retro & Retro2
    _EffectPreset(id: 'retro_noise', name: 'Noise', category: 'Retro', icon: Icons.radio, color: Colors.amber),
    _EffectPreset(id: 'retro_bw', name: 'B&W', category: 'Retro', icon: Icons.filter_b_and_w, color: Colors.white70),
    _EffectPreset(id: 'retro2_light', name: 'Light', category: 'Retro2', icon: Icons.highlight, color: Colors.yellowAccent),
    _EffectPreset(id: 'retro2_rec', name: 'REC', category: 'Retro2', icon: Icons.fiber_manual_record, color: Colors.redAccent),
    _EffectPreset(id: 'retro2_vhs', name: 'VHS', category: 'Retro2', icon: Icons.settings_input_svideo, color: Colors.cyanAccent),
    _EffectPreset(id: 'retro2_line', name: 'Line', category: 'Retro2', icon: Icons.dehaze, color: Colors.pinkAccent),
    _EffectPreset(id: 'retro2_grain', name: 'Grain', category: 'Retro2', icon: Icons.grain, color: Colors.orangeAccent),
    _EffectPreset(id: 'retro2_flash', name: 'Flash', category: 'Retro2', icon: Icons.bolt, color: Colors.white),

    // Lens
    _EffectPreset(id: 'lens_light', name: 'Light', category: 'Lens', icon: Icons.wb_iridescent, color: Colors.yellowAccent),
    _EffectPreset(id: 'lens_number', name: 'Number', category: 'Lens', icon: Icons.pin, color: Colors.cyanAccent),
    _EffectPreset(id: 'lens_invert', name: 'Invert', category: 'Lens', icon: Icons.invert_colors, color: Colors.pinkAccent),
    _EffectPreset(id: 'lens_leakage', name: 'Leakage', category: 'Lens', icon: Icons.blur_on, color: Colors.redAccent),

    // Bling
    _EffectPreset(id: 'bling_spark', name: 'Spark', category: 'Bling', icon: Icons.auto_fix_high, color: Colors.amber),
    _EffectPreset(id: 'bling_shimmer', name: 'Shimmer', category: 'Bling', icon: Icons.star_border, color: Colors.cyanAccent),
    _EffectPreset(id: 'bling_glow', name: 'Glow', category: 'Bling', icon: Icons.brightness_high, color: Colors.pinkAccent),
    _EffectPreset(id: 'bling_pink', name: 'Pink', category: 'Bling', icon: Icons.favorite, color: Colors.pinkAccent),
    _EffectPreset(id: 'bling_shine', name: 'Shine', category: 'Bling', icon: Icons.wb_twilight, color: Colors.yellowAccent),
    _EffectPreset(id: 'bling_twinkle', name: 'Twinkle', category: 'Bling', icon: Icons.stars, color: Colors.purpleAccent),
    _EffectPreset(id: 'bling_glimmer', name: 'Glimmer', category: 'Bling', icon: Icons.flare, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'bling_love', name: 'Love', category: 'Bling', icon: Icons.favorite_border, color: Colors.redAccent),
    _EffectPreset(id: 'bling_star', name: 'Star', category: 'Bling', icon: Icons.star, color: Colors.amber),

    // Glass & Netting
    _EffectPreset(id: 'glass_crack', name: 'Crack', category: 'Glass', icon: Icons.call_split, color: Colors.cyanAccent),
    _EffectPreset(id: 'glass_fracture', name: 'Fracture', category: 'Glass', icon: Icons.broken_image, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'glass_shard', name: 'Shard', category: 'Glass', icon: Icons.change_history, color: Colors.white),
    _EffectPreset(id: 'glass_grid', name: 'Grid', category: 'Glass', icon: Icons.grid_on, color: Colors.amber),
    _EffectPreset(id: 'net_dot', name: 'Dot', category: 'Netting', icon: Icons.blur_circular, color: Colors.cyanAccent),
    _EffectPreset(id: 'net_arc', name: 'Arc', category: 'Netting', icon: Icons.architecture, color: Colors.pinkAccent),
    _EffectPreset(id: 'net_moire', name: 'Moire', category: 'Netting', icon: Icons.line_weight, color: Colors.purpleAccent),
    _EffectPreset(id: 'net_bandhnu', name: 'Bandhnu', category: 'Netting', icon: Icons.pattern, color: Colors.orangeAccent),

    // Weather & Celebrate
    _EffectPreset(id: 'weather_snow', name: 'Snow', category: 'Weather', icon: Icons.ac_unit, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'weather_ripple', name: 'Ripple', category: 'Weather', icon: Icons.water, color: Colors.cyanAccent),
    _EffectPreset(id: 'weather_lightning', name: 'Lightning', category: 'Weather', icon: Icons.electric_bolt, color: Colors.yellowAccent),
    _EffectPreset(id: 'weather_sunlight', name: 'Sunlight', category: 'Weather', icon: Icons.wb_sunny, color: Colors.orangeAccent),
    _EffectPreset(id: 'cel_scan', name: 'Scan', category: 'Celebrate', icon: Icons.radar, color: Colors.cyanAccent),
    _EffectPreset(id: 'cel_colorama', name: 'Colorama', category: 'Celebrate', icon: Icons.palette, color: Colors.pinkAccent),
    _EffectPreset(id: 'cel_neon', name: 'Neon', category: 'Celebrate', icon: Icons.light_mode, color: Colors.purpleAccent),
    _EffectPreset(id: 'cel_flash', name: 'Flash', category: 'Celebrate', icon: Icons.flash_auto, color: Colors.amber),
    _EffectPreset(id: 'cel_interstellar', name: 'Interstellar', category: 'Celebrate', icon: Icons.nights_stay, color: Colors.indigoAccent),
    _EffectPreset(id: 'cel_fire', name: 'Fire', category: 'Celebrate', icon: Icons.local_fire_department, color: Colors.deepOrangeAccent),
    _EffectPreset(id: 'cel_ribbon', name: 'Ribbon', category: 'Celebrate', icon: Icons.card_giftcard, color: Colors.pinkAccent),
    _EffectPreset(id: 'cel_bubble', name: 'Bubble', category: 'Celebrate', icon: Icons.bubble_chart, color: Colors.lightBlueAccent),

    // Style & Distort
    _EffectPreset(id: 'cinema_bar', name: 'Cinema Bars', category: 'Style', icon: Icons.movie_filter, color: Colors.white),
    _EffectPreset(id: 'motion_blur', name: 'Motion Blur', category: 'Style', icon: Icons.blur_linear, color: Colors.cyanAccent),
    _EffectPreset(id: 'style_motion_h', name: 'Motion H', category: 'Style', icon: Icons.swap_horiz, color: Colors.amber),
    _EffectPreset(id: 'style_motion_v', name: 'Motion V', category: 'Style', icon: Icons.swap_vert, color: Colors.cyanAccent),
    _EffectPreset(id: 'style_motion_x', name: 'Motion X', category: 'Style', icon: Icons.close, color: Colors.pinkAccent),
    _EffectPreset(id: 'dist_print', name: 'Print', category: 'Distort', icon: Icons.print, color: Colors.white70),
    _EffectPreset(id: 'dist_comic', name: 'Comic', category: 'Distort', icon: Icons.auto_stories, color: Colors.amber),
    _EffectPreset(id: 'dist_flip', name: 'Flip', category: 'Distort', icon: Icons.flip_camera_android, color: Colors.cyanAccent),
    _EffectPreset(id: 'dist_mirror', name: 'Mirror', category: 'Distort', icon: Icons.compare, color: Colors.pinkAccent),
    _EffectPreset(id: 'dist_scan_v', name: 'Scan V', category: 'Distort', icon: Icons.vertical_align_center, color: Colors.greenAccent),
    _EffectPreset(id: 'dist_scan_h', name: 'Scan H', category: 'Distort', icon: Icons.align_horizontal_center, color: Colors.orangeAccent),
    _EffectPreset(id: 'dist_fisheye', name: 'Fisheye', category: 'Distort', icon: Icons.camera_enhance, color: Colors.purpleAccent),
    _EffectPreset(id: 'dist_swirl', name: 'Swirl', category: 'Distort', icon: Icons.cyclone, color: Colors.lightBlueAccent),
    _EffectPreset(id: 'dist_wave', name: 'Wave', category: 'Distort', icon: Icons.waves, color: Colors.amber),
  ];

  static const List<_SongTrackSpec> _curatedSongs = [
    _SongTrackSpec(title: 'Desi Energetic Beat', artist: 'ZapCut Hindi Studio', language: 'Hindi', mood: 'जोश / रील', durationText: '01:12', accent: Colors.amber),
    _SongTrackSpec(title: 'Emotional Kahani', artist: 'Desi Acoustic', language: 'Hindi', mood: 'भावनात्मक / स्टोरी', durationText: '01:38', accent: Colors.cyanAccent),
    _SongTrackSpec(title: 'Sufi Lo-Fi Raat', artist: 'Mehfil Chill', language: 'Hindi', mood: 'रोमांटिक / सुकून', durationText: '01:50', accent: Colors.pinkAccent),
    _SongTrackSpec(title: 'Dhol Dhamaka Hook', artist: 'Desi Groove', language: 'Hindi', mood: 'पार्टी / धमाका', durationText: '00:58', accent: Colors.orangeAccent),
    _SongTrackSpec(title: 'Dil Se Baat Lo-Fi', artist: 'Shayari Beat', language: 'Hindi', mood: 'सैड / डीप', durationText: '01:24', accent: Colors.purpleAccent),
    _SongTrackSpec(title: 'Slip And Slide', artist: 'Pro Groove Lab', language: 'English', mood: 'Trendy / Vlog', durationText: '01:15', accent: Colors.greenAccent),
    _SongTrackSpec(title: 'Rise (Epic Trailer)', artist: 'Cinema Score', language: 'English', mood: 'Dramatic / Action', durationText: '01:42', accent: Colors.redAccent),
    _SongTrackSpec(title: 'Voyage (Cityscape)', artist: 'Night Synth', language: 'English', mood: 'Travel / Aesthetic', durationText: '01:30', accent: Colors.lightBlueAccent),
    _SongTrackSpec(title: 'Spitfire Lo-Fi Beat', artist: 'Urban Chill', language: 'English', mood: 'Focus / Reel', durationText: '01:18', accent: Colors.tealAccent),
    _SongTrackSpec(title: 'Can You Feel My Love', artist: 'Pop Pulse', language: 'English', mood: 'Upbeat / Love', durationText: '01:35', accent: Colors.amberAccent),
  ];

  static const List<_SfxItemSpec> _sfxItems = [
    _SfxItemSpec(name: 'Whoosh Fast', category: 'Popular', icon: Icons.air, color: Colors.cyanAccent),
    _SfxItemSpec(name: 'Success Chime', category: 'Popular', icon: Icons.check_circle, color: Colors.greenAccent),
    _SfxItemSpec(name: 'Pop Click', category: 'Popular', icon: Icons.touch_app, color: Colors.amber),
    _SfxItemSpec(name: 'Cash Register', category: 'Popular', icon: Icons.attach_money, color: Colors.lightGreenAccent),
    _SfxItemSpec(name: 'Transition 01', category: 'Transition', icon: Icons.swap_horiz, color: Colors.purpleAccent),
    _SfxItemSpec(name: 'Rewind Tape', category: 'Transition', icon: Icons.fast_rewind, color: Colors.orangeAccent),
    _SfxItemSpec(name: 'Dun Dun Dun', category: 'Dramatic', icon: Icons.campaign, color: Colors.redAccent),
    _SfxItemSpec(name: 'Heartbeat Pulse', category: 'Dramatic', icon: Icons.favorite, color: Colors.pinkAccent),
    _SfxItemSpec(name: 'Coin Collect', category: 'Game', icon: Icons.monetization_on, color: Colors.amber),
    _SfxItemSpec(name: 'Level Up', category: 'Game', icon: Icons.sports_esports, color: Colors.cyanAccent),
  ];

  static const List<_RatioOption> _thumbnailSizes = [
    _RatioOption(label: '16:9 YouTube', shortTag: '16:9', ratio: 16 / 9, exportWidth: 1280, exportHeight: 720, platformIcon: Icons.smart_display, platformColor: Colors.redAccent),
    _RatioOption(label: '9:16 Reels/Shorts', shortTag: '9:16', ratio: 9 / 16, exportWidth: 720, exportHeight: 1280, platformIcon: Icons.play_circle_fill, platformColor: Colors.pinkAccent),
    _RatioOption(label: '4:5 Post', shortTag: '4:5', ratio: 4 / 5, exportWidth: 864, exportHeight: 1080, platformIcon: Icons.view_agenda, platformColor: Colors.cyanAccent),
    _RatioOption(label: '1:1 Square', shortTag: '1:1', ratio: 1 / 1, exportWidth: 1080, exportHeight: 1080, platformIcon: Icons.crop_square, platformColor: Colors.greenAccent),
    _RatioOption(label: '3:4 Portrait', shortTag: '3:4', ratio: 3 / 4, exportWidth: 810, exportHeight: 1080, platformIcon: Icons.portrait, platformColor: Colors.purpleAccent),
    _RatioOption(label: '2.35:1 Cinema', shortTag: '2.35:1', ratio: 2.35 / 1, exportWidth: 1410, exportHeight: 600, platformIcon: Icons.movie_filter, platformColor: Colors.amber),
  ];

  static const List<_RatioOption> _allRatios = [
    _RatioOption(label: '16:9', shortTag: '16:9', ratio: 16 / 9, exportWidth: 1280, exportHeight: 720, platformIcon: Icons.smart_display, platformColor: Colors.redAccent),
    _RatioOption(label: '9:16', shortTag: '9:16', ratio: 9 / 16, exportWidth: 720, exportHeight: 1280, platformIcon: Icons.play_circle_fill, platformColor: Colors.pinkAccent),
    _RatioOption(label: '1:1', shortTag: '1:1', ratio: 1 / 1, exportWidth: 1080, exportHeight: 1080, platformIcon: Icons.crop_square, platformColor: Colors.greenAccent),
    _RatioOption(label: '4:5', shortTag: '4:5', ratio: 4 / 5, exportWidth: 864, exportHeight: 1080, platformIcon: Icons.view_agenda, platformColor: Colors.cyanAccent),
    _RatioOption(label: '3:4', shortTag: '3:4', ratio: 3 / 4, exportWidth: 810, exportHeight: 1080, platformIcon: Icons.portrait, platformColor: Colors.purpleAccent),
    _RatioOption(label: '4:3', shortTag: '4:3', ratio: 4 / 3, exportWidth: 960, exportHeight: 720, platformIcon: Icons.tv, platformColor: Colors.lightBlueAccent),
    _RatioOption(label: '2:3', shortTag: '2:3', ratio: 2 / 3, exportWidth: 720, exportHeight: 1080, platformIcon: Icons.photo, platformColor: Colors.orangeAccent),
    _RatioOption(label: '3:2', shortTag: '3:2', ratio: 3 / 2, exportWidth: 1080, exportHeight: 720, platformIcon: Icons.camera_alt, platformColor: Colors.tealAccent),
    _RatioOption(label: '2.35:1', shortTag: '2.35:1', ratio: 2.35 / 1, exportWidth: 1410, exportHeight: 600, platformIcon: Icons.movie_filter, platformColor: Colors.amber),
  ];

  static const List<_AnimPreset> _animPresets = [
    _AnimPreset(id: 'Fade In', name: 'Fade In', category: 'In', icon: Icons.blur_on),
    _AnimPreset(id: 'Slide Up', name: 'Slide Up', category: 'In', icon: Icons.arrow_upward),
    _AnimPreset(id: 'Zoom In', name: 'Zoom In', category: 'In', icon: Icons.zoom_in),
    _AnimPreset(id: 'Pop In', name: 'Pop In', category: 'In', icon: Icons.open_in_full),
    _AnimPreset(id: 'Fade Out', name: 'Fade Out', category: 'Out', icon: Icons.blur_off),
    _AnimPreset(id: 'Slide Down', name: 'Slide Down', category: 'Out', icon: Icons.arrow_downward),
    _AnimPreset(id: 'Zoom Out', name: 'Zoom Out', category: 'Out', icon: Icons.zoom_out),
    _AnimPreset(id: 'Shrink Out', name: 'Shrink Out', category: 'Out', icon: Icons.close_fullscreen),
    _AnimPreset(id: 'Zoom Pop', name: 'Zoom Pop', category: 'Combo', icon: Icons.auto_awesome),
    _AnimPreset(id: 'Swing Combo', name: 'Swing Combo', category: 'Combo', icon: Icons.swap_horiz),
    _AnimPreset(id: 'Dramatic Push', name: 'Dramatic Push', category: 'Combo', icon: Icons.trending_up),
    _AnimPreset(id: 'Smooth Wave', name: 'Smooth Wave', category: 'Combo', icon: Icons.waves),
    _AnimPreset(id: 'Pulse', name: 'Pulse', category: 'Loop', icon: Icons.favorite_border),
    _AnimPreset(id: 'Shake', name: 'Shake', category: 'Loop', icon: Icons.vibration),
    _AnimPreset(id: 'Float', name: 'Float', category: 'Loop', icon: Icons.air),
    _AnimPreset(id: 'Heartbeat', name: 'Heartbeat', category: 'Loop', icon: Icons.monitor_heart),
  ];

  static const List<_FilterPreset> _filters = [
    _FilterPreset(name: 'Clean', matrix: null),
    _FilterPreset(name: 'Pink Glow', matrix: [1.25, 0.04, 0.14, 0, 8, 0.02, 0.96, 0.06, 0, 2, 0.16, 0.04, 1.18, 0, 8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Crisp Pop', matrix: [1.22, 0, 0, 0, 8, 0, 1.18, 0, 0, 8, 0, 0, 1.22, 0, 8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Warm Reel', matrix: [1.26, 0.05, 0, 0, 10, 0, 1.08, 0, 0, 5, 0, 0, 0.86, 0, -5, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Moody', matrix: [0.88, 0, 0, 0, -8, 0, 0.90, 0, 0, -6, 0, 0, 1.10, 0, 5, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Golden Flash', matrix: [1.30, 0.08, 0, 0, 12, 0, 1.15, 0, 0, 6, 0, 0, 0.80, 0, -8, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Cyber Neon', matrix: [1.20, 0, 0.25, 0, 4, 0, 0.95, 0.15, 0, 0, 0.22, 0, 1.35, 0, 12, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Vintage Film', matrix: [1.12, 0.06, 0.02, 0, 12, 0.04, 1.02, 0.02, 0, 8, 0.02, 0.02, 0.82, 0, -6, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Emerald Lush', matrix: [0.92, 0.05, 0, 0, -2, 0.05, 1.28, 0.04, 0, 8, 0, 0.04, 0.94, 0, 0, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Sunset Glow', matrix: [1.35, 0.10, 0, 0, 10, 0.05, 1.02, 0, 0, 2, 0, 0, 0.84, 0, -4, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Ice Blue', matrix: [0.84, 0, 0.05, 0, -4, 0, 1.02, 0.08, 0, 4, 0.05, 0.10, 1.32, 0, 14, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Sepia Story', matrix: [0.393, 0.769, 0.189, 0, 6, 0.349, 0.686, 0.168, 0, 4, 0.272, 0.534, 0.131, 0, 0, 0, 0, 0, 1, 0]),
    _FilterPreset(name: 'Dramatic B&W', matrix: [0.35, 0.35, 0.35, 0, -6, 0.35, 0.35, 0.35, 0, -6, 0.35, 0.35, 0.35, 0, -6, 0, 0, 0, 1, 0]),
  ];

  static final List<_BackgroundPreset> _backgrounds = List.generate(45, (idx) {
    final num = (idx + 1).toString().padLeft(2, '0');
    const palettes = [
      [Color(0xFF141824), Color(0xFF28324B)],
      [Color(0xFFFF512F), Color(0xFFDD2476)],
      [Color(0xFF1FA2FF), Color(0xFF12D8FA)],
      [Color(0xFF833AB4), Color(0xFFFD1D1D)],
      [Color(0xFF11998E), Color(0xFF38EF7D)],
      [Color(0xFFF7971E), Color(0xFFFFD200)],
      [Color(0xFF654EA3), Color(0xFFEAAFC8)],
      [Color(0xFF00B4DB), Color(0xFF0083B0)],
      [Color(0xFFFF758C), Color(0xFFFF7EB3)],
      [Color(0xFF2B5876), Color(0xFF4E4376)],
      [Color(0xFF43C6AC), Color(0xFFF8FFAE)],
      [Color(0xFFDA22FF), Color(0xFF9733EE)],
      [Color(0xFFFF8008), Color(0xFFFFC837)],
      [Color(0xFF0F2027), Color(0xFF2C5364)],
      [Color(0xFFEC008C), Color(0xFFFC6767)],
    ];
    final pair = palettes[idx % palettes.length];
    return _BackgroundPreset(name: 'BG $num', colors: [pair[0], pair[1]]);
  });

  static const List<_VoicePreset> _voicePresets = [
    _VoicePreset(id: 'original', name: 'Clean Raw', tag: 'Natural', icon: Icons.graphic_eq, color: Colors.white, pitchScale: 1.0, brightnessShift: 0.0),
    _VoicePreset(id: 'studio', name: 'Studio Mic', tag: 'Crystal Vocal', icon: Icons.mic, color: Colors.amber, pitchScale: 1.03, brightnessShift: 4.0),
    _VoicePreset(id: 'radio', name: 'Deep Radio', tag: 'Rich Bass', icon: Icons.radio, color: Colors.cyanAccent, pitchScale: 0.90, brightnessShift: -2.0),
    _VoicePreset(id: 'chipmunk', name: 'High Cute', tag: 'Bright High', icon: Icons.face_retouching_natural, color: Colors.pinkAccent, pitchScale: 1.28, brightnessShift: 6.0),
    _VoicePreset(id: 'monster', name: 'Heavy Bass', tag: 'Deep Low', icon: Icons.speaker, color: Colors.deepOrangeAccent, pitchScale: 0.78, brightnessShift: -4.0),
    _VoicePreset(id: 'echo', name: 'Echo Hall', tag: 'Spacious', icon: Icons.surround_sound, color: Colors.purpleAccent, pitchScale: 1.0, brightnessShift: 2.0),
    _VoicePreset(id: 'podcast', name: 'Podcast Pro', tag: 'Warm Clear', icon: Icons.podcasts, color: Colors.greenAccent, pitchScale: 0.96, brightnessShift: 3.0),
    _VoicePreset(id: 'robot', name: 'Tech Voice', tag: 'Sharp Clean', icon: Icons.smart_toy, color: Colors.lightBlueAccent, pitchScale: 1.08, brightnessShift: 5.0),
  ];

  static const List<_EmotionSoundOption> _emotionSoundOptions = [
    _EmotionSoundOption(id: 'victory', emotionLabel: 'जीत / जोश', soundTitle: 'Desi Energetic Beat', fxNote: 'High-Energy Rise + Punch', icon: Icons.emoji_events, color: Colors.amber),
    _EmotionSoundOption(id: 'sad', emotionLabel: 'दुख / हल्का', soundTitle: 'Emotional Kahani', fxNote: 'Soft Piano + Calm Pad', icon: Icons.sentiment_dissatisfied, color: Colors.lightBlueAccent),
    _EmotionSoundOption(id: 'slowmo', emotionLabel: 'स्लो मोशन', soundTitle: 'Spitfire Lo-Fi Beat', fxNote: 'Deep Slow-Mo Whoosh + Bass Drop', icon: Icons.slow_motion_video, color: Colors.purpleAccent),
    _EmotionSoundOption(id: 'happy', emotionLabel: 'खुशी / व्लॉग', soundTitle: 'Slip And Slide', fxNote: 'Bright Pop + Tap SFX', icon: Icons.sentiment_very_satisfied, color: Colors.greenAccent),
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

  static const List<_StickerPackSpec> _stickerPacksList = [
    _StickerPackSpec(id: 'celebrate', title: 'CELEBRATE', count: 20, icon: Icons.celebration, accent: Colors.amber, sampleTags: ['Party', 'Confetti', 'Cheers']),
    _StickerPackSpec(id: 'neon_effect', title: 'NEON EFFECT', count: 32, icon: Icons.flash_on, accent: Colors.purpleAccent, sampleTags: ['Glow', 'Bolt', 'Frame']),
    _StickerPackSpec(id: 'line_trail', title: 'LINE ANIMATION - TRAIL', count: 20, icon: Icons.gesture, accent: Colors.cyanAccent, sampleTags: ['Arrow', 'Spark', 'Trail']),
    _StickerPackSpec(id: 'social_media', title: 'SOCIAL MEDIA', count: 16, icon: Icons.thumb_up, accent: Colors.redAccent, sampleTags: ['Like', 'Share', 'Sub']),
    _StickerPackSpec(id: 'cute_garden', title: 'CUTE GARDEN', count: 24, icon: Icons.local_florist, accent: Colors.greenAccent, sampleTags: ['Flower', 'Leaf', 'Nature']),
    _StickerPackSpec(id: 'line_anim', title: 'LINE ANIMATION', count: 32, icon: Icons.draw, accent: Colors.orangeAccent, sampleTags: ['Sketch', 'Doodle', 'Pop']),
    _StickerPackSpec(id: 'love_you', title: 'LOVE YOU', count: 20, icon: Icons.favorite, accent: Colors.pinkAccent, sampleTags: ['Heart', 'Kiss', 'Couple']),
    _StickerPackSpec(id: 'neon_time', title: 'NEON TIME', count: 16, icon: Icons.schedule, accent: Colors.lightBlueAccent, sampleTags: ['Clock', 'Timer', 'Now']),
    _StickerPackSpec(id: 'fitness', title: 'FITNESS', count: 19, icon: Icons.fitness_center, accent: Colors.limeAccent, sampleTags: ['Gym', 'Run', 'Focus']),
  ];

  static const List<_StickerItem> _stickersList = [
    _StickerItem(id: 'gif_sub', label: 'SUBSCRIBE GIF', category: 'Subscribe', icon: Icons.subscriptions, color: Colors.redAccent, isGif: true),
    _StickerItem(id: 'gif_like', label: 'LIKE & SHARE', category: 'Share', icon: Icons.share, color: Colors.cyanAccent, isGif: true),
    _StickerItem(id: 'gif_love', label: 'LOVE BURST', category: 'Love', icon: Icons.favorite, color: Colors.pinkAccent, isGif: true),
    _StickerItem(id: 'gif_bday', label: 'BIRTHDAY GIF', category: 'Birthday', icon: Icons.cake, color: Colors.amber, isGif: true),
    _StickerItem(id: 'gif_thanks', label: 'THANK YOU', category: 'Thank You', icon: Icons.volunteer_activism, color: Colors.greenAccent, isGif: true),
    _StickerItem(id: 'gif_xmas', label: 'CHRISTMAS GIF', category: 'Christmas', icon: Icons.ac_unit, color: Colors.lightBlueAccent, isGif: true),
    _StickerItem(id: 'gif_ny', label: 'NEW YEAR GIF', category: 'New Year', icon: Icons.auto_awesome, color: Colors.orangeAccent, isGif: true),
    _StickerItem(id: 'gif_hello', label: 'HELLO WAVE', category: 'Hello', icon: Icons.waving_hand, color: Colors.amberAccent, isGif: true),
    _StickerItem(id: 'gif_meme', label: 'MEME REACTION', category: 'Meme', icon: Icons.sentiment_very_satisfied, color: Colors.purpleAccent, isGif: true),

    _StickerItem(id: 'txt_sub', label: 'SUBSCRIBE', category: 'Trending', icon: Icons.play_arrow, color: Colors.redAccent, isTextBadge: true),
    _StickerItem(id: 'txt_new', label: 'NEW POST', category: 'Share', icon: Icons.new_releases, color: Colors.cyanAccent, isTextBadge: true),
    _StickerItem(id: 'txt_sale', label: '50% OFF', category: 'Trending', icon: Icons.local_offer, color: Colors.pinkAccent, isTextBadge: true),
    _StickerItem(id: 'txt_news', label: 'BREAKING', category: 'Trending', icon: Icons.campaign, color: Colors.amber, isTextBadge: true),
    _StickerItem(id: 'txt_love', label: 'LOVE YOU', category: 'Love', icon: Icons.favorite, color: Colors.pinkAccent, isTextBadge: true),
    _StickerItem(id: 'txt_ny26', label: 'HAPPY NEW YEAR', category: 'New Year', icon: Icons.celebration, color: Colors.greenAccent, isTextBadge: true),

    _StickerItem(id: 'fire', label: 'Fire', category: 'Trending', icon: Icons.local_fire_department, color: Colors.deepOrange),
    _StickerItem(id: 'angry', label: 'Angry', category: 'Reaction', icon: Icons.sentiment_very_dissatisfied, color: Colors.redAccent),
    _StickerItem(id: 'clap', label: 'Clap', category: 'Reaction', icon: Icons.front_hand, color: Color(0xFFFFCCBC)),
    _StickerItem(id: 'eyes', label: 'Eyes', category: 'Reaction', icon: Icons.visibility, color: Colors.lightBlueAccent),
    _StickerItem(id: 'love', label: 'Love', category: 'Love', icon: Icons.favorite, color: Colors.pinkAccent),
    _StickerItem(id: 'crown', label: 'Crown', category: 'Trending', icon: Icons.workspace_premium, color: Colors.amber),
    _StickerItem(id: 'share', label: 'Share', category: 'Share', icon: Icons.share, color: Colors.greenAccent),
    _StickerItem(id: 'rec', label: 'REC', category: 'Trending', icon: Icons.fiber_manual_record, color: Colors.redAccent),
    _StickerItem(id: 'news', label: 'NEWS', category: 'Trending', icon: Icons.campaign, color: Colors.amber),
    _StickerItem(id: 'pro', label: 'PRO', category: 'Trending', icon: Icons.verified, color: Colors.cyanAccent),
    _StickerItem(id: 'xmas_tree', label: 'Xmas Tree', category: 'Christmas', icon: Icons.park, color: Colors.greenAccent),
    _StickerItem(id: 'gift_box', label: 'Gift', category: 'Birthday', icon: Icons.card_giftcard, color: Colors.pinkAccent),
    _StickerItem(id: 'spark', label: 'Spark', category: 'New Year', icon: Icons.auto_awesome, color: Colors.cyanAccent),
  ];

  static const List<_ToolButtonSpec> _bottomTools = [
    _ToolButtonSpec(id: 'Canvas', label: 'Canvas', icon: Icons.aspect_ratio, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Audio', label: 'Audio', icon: Icons.music_note, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Effect', label: 'Effect', icon: Icons.auto_awesome, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Filter', label: 'Filter', icon: Icons.filter_vintage, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Sticker', label: 'Sticker', icon: Icons.emoji_emotions_outlined, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Text', label: 'Text', icon: Icons.text_fields, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Cut', label: 'Cut', icon: Icons.content_cut, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Trim', label: 'Trim', icon: Icons.straighten, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Precut', label: 'Precut', icon: Icons.tune, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Split', label: 'Split', icon: Icons.vertical_split, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Delete', label: 'Delete', icon: Icons.delete_outline, accentColor: Colors.redAccent),
    _ToolButtonSpec(id: 'Volume', label: 'Volume', icon: Icons.volume_up),
    _ToolButtonSpec(id: 'Background', label: 'Background', icon: Icons.wallpaper),
    _ToolButtonSpec(id: 'Speed', label: 'Speed', icon: Icons.speed),
    _ToolButtonSpec(id: 'PIP', label: 'PIP', icon: Icons.picture_in_picture_alt, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Animation', label: 'Animation', icon: Icons.animation, accentColor: Colors.pinkAccent),
    _ToolButtonSpec(id: 'Crop', label: 'Crop', icon: Icons.crop, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Rotate', label: 'Rotate', icon: Icons.rotate_90_degrees_cw, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Duplicate', label: 'Duplicate', icon: Icons.copy_all, accentColor: Colors.lightBlueAccent),
    _ToolButtonSpec(id: 'Freeze', label: 'Freeze', icon: Icons.ac_unit, accentColor: Colors.purpleAccent),
    _ToolButtonSpec(id: 'Thumbnail', label: 'Thumbnail', icon: Icons.add_photo_alternate, accentColor: Colors.orangeAccent),
    _ToolButtonSpec(id: 'Voice Effect', label: 'Voice FX', icon: Icons.graphic_eq, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Capture', label: 'Capture', icon: Icons.camera, accentColor: Colors.tealAccent),
    _ToolButtonSpec(id: 'Magic Director', label: 'Director', icon: Icons.auto_fix_high, accentColor: Colors.amber),
    _ToolButtonSpec(id: 'Mistake Doctor', label: 'Doctor', icon: Icons.healing, accentColor: Colors.cyanAccent),
    _ToolButtonSpec(id: 'Story Maker', label: 'Story', icon: Icons.auto_stories, accentColor: Colors.greenAccent),
    _ToolButtonSpec(id: 'Emotion Sound', label: 'Emotion FX', icon: Icons.mood, accentColor: Colors.pinkAccent),
  ];

  _RatioOption _selectedRatio = _allRatios[1];
  bool _fitMode = true;
  bool _showSafeZone = false;
  bool _isSaving = false;
  String _exportStatusText = '';

  double _volumePercent = 100.0;
  double _playbackSpeed = 1.0;

  int _selectedBgIndex = 0;
  File? _customBgImage;
  bool _useCustomBgImage = false;

  int _selectedVoiceIndex = 0;
  double _voiceClarity = 50.0;

  bool _showOverlayText = false;
  Color _selectedTextColor = Colors.white;
  bool _textHasBackground = true;
  double _textFontSize = 18.0;
  Offset _textOffset = Offset.zero;

  int _selectedFilterIndex = 0;
  double _brightnessOffset = 0.0;
  bool _pulseEffectEnabled = false;

  String _activeTool = 'Canvas';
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

  _ClipSegment? get _currentSegment {
    if (_segments.isEmpty) return null;
    return _segments[_selectedSegmentIndex.clamp(0, _segments.length - 1)];
  }

  bool get _isCurrentClipMuted => _currentSegment?.isMuted ?? false;

  _RatioOption _matchClosestRatio(double videoRatio) {
    if (videoRatio <= 0 || videoRatio.isNaN || videoRatio.isInfinite) {
      return _allRatios[1];
    }
    _RatioOption best = _allRatios.first;
    double bestDiff = (videoRatio - best.ratio).abs();
    for (final opt in _allRatios) {
      final diff = (videoRatio - opt.ratio).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = opt;
      }
    }
    return best;
  }

  double get _totalTimelineMs {
    double sum = 0;
    for (final s in _segments) {
      sum += s.durationMs;
    }
    return sum;
  }

  double _effectiveVolumeGain() {
    if (_isCurrentClipMuted || _volumePercent <= 0) return 0.0;
    return (_volumePercent / 100.0).clamp(0.0, 1.0);
  }

  double _effectiveSpeedWithVoice() {
    final voice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    if (_selectedVoiceIndex == 0) return _playbackSpeed;
    return (_playbackSpeed * voice.pitchScale).clamp(0.25, 3.0).toDouble();
  }

  Future<void> _applyAudioSettingsToPlayer() async {
    final gain = _effectiveVolumeGain();
    await _controller?.setVolume(gain);
    await _pipVideoController?.setVolume(gain * 0.6);
    await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
    await _controller?.setPlaybackSpeed(_effectiveSpeedWithVoice());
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

  String _estimateExportSizeMb() {
    if (_segments.isEmpty) return '0.0 MB';
    final totalSec = (_totalTimelineMs / 1000.0).clamp(1.0, 3600.0);
    final double mbPerSec = _selectedExportRes == '1080p' ? 1.8 : 0.9;
    final double fpsFactor = _selectedExportFps == 60 ? 1.35 : 1.0;
    final estMb = totalSec * mbPerSec * fpsFactor;
    return '${estMb.toStringAsFixed(1)} MB';
  }

  ({int index, double localMs}) _locateAtTimeline(double globalMs) {
    if (_segments.isEmpty) return (index: 0, localMs: 0.0);
    double acc = 0.0;
    for (int i = 0; i < _segments.length; i++) {
      final seg = _segments[i];
      final nextAcc = acc + seg.durationMs;
      if (globalMs <= nextAcc || i == _segments.length - 1) {
        final offsetInSeg = (globalMs - acc).clamp(0.0, seg.durationMs).toDouble();
        final localMs = (seg.startMs + offsetInSeg).clamp(seg.startMs, seg.endMs).toDouble();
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

  Future<void> _ensureControllerForSegment(int index, {double? seekLocalMs}) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];

    if (_loadedFilePath != seg.file.path || _controller == null) {
      final oldCtrl = _controller;
      _controller = null;
      _loadedFilePath = null;
      if (mounted) {
        setState(() => _isSwitchingController = true);
      }
      await oldCtrl?.dispose();

      final ctrl = VideoPlayerController.file(seg.file);
      await ctrl.initialize();
      ctrl.setLooping(false);
      await ctrl.setVolume(seg.isMuted ? 0.0 : (_volumePercent / 100.0).clamp(0.0, 1.0));
      await ctrl.setPlaybackSpeed(_effectiveSpeedWithVoice());
      ctrl.addListener(_onPlayerTick);

      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      _controller = ctrl;
      _loadedFilePath = seg.file.path;
      setState(() => _isSwitchingController = false);
    } else {
      await _controller?.setVolume(seg.isMuted ? 0.0 : (_volumePercent / 100.0).clamp(0.0, 1.0));
    }

    final rawTarget = seg.isFreeze && seg.freezeAtMs != null
        ? seg.freezeAtMs!
        : (seekLocalMs ?? seg.startMs);
    final targetMs = rawTarget.clamp(seg.startMs, seg.endMs).round();
    await _controller?.seekTo(Duration(milliseconds: targetMs));
  }

  void _onPlayerTick() {
    if (!mounted || _isDraggingTimeline || _controller == null || !_controller!.value.isInitialized) {
      return;
    }
    if (_segments.isEmpty) return;

    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final seg = _segments[idx];
    final posMs = _controller!.value.position.inMilliseconds.toDouble();
    final segStartGlobal = _timelineOffsetOfSegmentStart(idx);

    if (seg.isFreeze && seg.freezeAtMs != null && _controller!.value.isPlaying) {
      final nextCursor = (_cursorMs + 80.0).clamp(segStartGlobal, segStartGlobal + seg.durationMs);
      if (nextCursor >= segStartGlobal + seg.durationMs) {
        if (idx + 1 < _segments.length) {
          final nextIdx = idx + 1;
          setState(() {
            _selectedSegmentIndex = nextIdx;
            _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
          });
          _ensureControllerForSegment(nextIdx, seekLocalMs: _segments[nextIdx].startMs)
              .then((_) => _controller?.play());
        } else {
          _controller?.pause();
          _audioPlayer.pause();
          setState(() {
            _selectedSegmentIndex = 0;
            _cursorMs = 0.0;
          });
        }
      } else if ((nextCursor - _cursorMs).abs() >= 60.0) {
        setState(() => _cursorMs = nextCursor);
      }
      return;
    }

    if (_controller!.value.isPlaying && posMs >= seg.endMs) {
      if (idx + 1 < _segments.length) {
        final nextIdx = idx + 1;
        setState(() {
          _selectedSegmentIndex = nextIdx;
          _cursorMs = _timelineOffsetOfSegmentStart(nextIdx);
        });
        _ensureControllerForSegment(nextIdx, seekLocalMs: _segments[nextIdx].startMs)
            .then((_) => _controller?.play());
      } else {
        _controller?.pause();
        _audioPlayer.pause();
        _controller?.seekTo(Duration(milliseconds: seg.startMs.round()));
        setState(() {
          _selectedSegmentIndex = 0;
          _cursorMs = 0.0;
        });
      }
      return;
    }

    final currentGlobal = (segStartGlobal + (posMs - seg.startMs).clamp(0.0, seg.durationMs))
        .clamp(0.0, _totalTimelineMs)
        .toDouble();

    if ((currentGlobal - _cursorMs).abs() >= 60.0) {
      setState(() {
        _cursorMs = currentGlobal;
      });
    }
  }

  Future<Uint8List?> _captureBoundaryPng(GlobalKey key, {double pixelRatio = 2.5}) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _captureCanvasFrame({bool saveToGallery = true}) async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final pngBytes = await _captureBoundaryPng(_canvasBoundaryKey, pixelRatio: 2.5);
      if (pngBytes == null || !mounted) return;

      setState(() {
        _lastCapturedBytes = pngBytes;
        _lastCaptureInfo =
            '${_selectedRatio.shortTag} (${_selectedRatio.exportWidth}x${_selectedRatio.exportHeight})';
      });

      if (saveToGallery) {
        await Gal.putImageBytes(
          pngBytes,
          name: 'ZapCut_${_selectedRatio.shortTag.replaceAll(':', 'x')}_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo (${_selectedRatio.shortTag}) gallery mein save ho gayi!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture nahi ho paya: $e')),
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickPipImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _pipVideoController?.dispose();
    _pipVideoController = null;
    if (!mounted) return;
    setState(() {
      _pipMediaFile = File(picked.path);
      _pipIsVideo = false;
      _pipShowBorder = true;
    });
  }

  Future<void> _pickPipVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    await _pipVideoController?.dispose();
    final ctrl = VideoPlayerController.file(File(picked.path));
    await ctrl.initialize();
    ctrl.setLooping(true);
    await ctrl.setVolume(_effectiveVolumeGain() * 0.6);
    await ctrl.play();
    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    setState(() {
      _pipVideoController = ctrl;
      _pipMediaFile = File(picked.path);
      _pipIsVideo = true;
      _pipShowBorder = true;
    });
  }

  void _clearPip() async {
    await _pipVideoController?.dispose();
    _pipVideoController = null;
    if (!mounted) return;
    setState(() {
      _pipMediaFile = null;
      _pipIsVideo = false;
      _pipOffset = const Offset(70, -60);
      _pipScale = 0.34;
    });
  }

  Future<void> _duplicateCurrentClip() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle + se video clip add karein.')),
      );
      return;
    }
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);
    final copySeg = _segments[idx].clone();
    setState(() {
      _segments.insert(idx + 1, copySeg);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: copySeg.startMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Clip ${idx + 1} ka clean duplicate ban gaya!')),
    );
  }

  void _rotate90Right() => setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  void _rotate90Left() => setState(() => _quarterTurns = (_quarterTurns + 3) % 4);
  void _rotate180() => setState(() => _quarterTurns = (_quarterTurns + 2) % 4);
  void _toggleFlipHorizontal() => setState(() => _flipHorizontal = !_flipHorizontal);
  void _toggleFlipVertical() => setState(() => _flipVertical = !_flipVertical);

  Future<void> _createFreezeAtCursor() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Freeze ke liye pehle video add karein.')),
      );
      return;
    }
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final freezeFrameMs = loc.localMs.clamp(seg.startMs, seg.endMs);
    const freezeDurMs = 2000.0;

    final freezeSeg = _ClipSegment(
      id: 'freeze_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: freezeFrameMs,
      endMs: (freezeFrameMs + freezeDurMs).clamp(freezeFrameMs + 500.0, seg.sourceDurationMs),
      storyRole: seg.storyRole,
      isFreeze: true,
      freezeAtMs: freezeFrameMs,
      isMuted: seg.isMuted,
    );

    await _controller?.pause();
    setState(() {
      _segments.insert(idx + 1, freezeSeg);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: freezeFrameMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Freeze frame (2.0s) add ho gaya!')),
    );
  }

  Future<void> _pickThumbnailPhotoFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _customBgImage = File(picked.path);
      _useCustomBgImage = true;
      _thumbnailModeActive = true;
      _showThumbnailBanner = true;
    });
  }

  Future<void> _saveThumbnailImage() async {
    if (_isSavingThumbnail) return;
    setState(() => _isSavingThumbnail = true);
    try {
      await _captureCanvasFrame(saveToGallery: true);
    } finally {
      if (mounted) setState(() => _isSavingThumbnail = false);
    }
  }

  List<_DirectorPlanItem> _buildMagicDirectorPlan() {
    final total = _totalTimelineMs;
    if (total <= 0) return const [];
    return [
      _DirectorPlanItem(actionType: 'cut', title: 'कट लगाएं (Hook Cut)', detail: 'शुरुआती तेज़ हिस्से पर कट लगाएं', targetGlobalMs: (total * 0.22).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.cut, color: Colors.amber),
      _DirectorPlanItem(actionType: 'zoom', title: 'ज़ूम करें (Focus Zoom)', detail: 'मुख्य सीन को 1.25x ज़ूम करें', targetGlobalMs: (total * 0.45).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.zoom_in, color: Colors.cyanAccent),
      _DirectorPlanItem(actionType: 'music', title: 'म्यूजिक लगाएं (Beat Sync)', detail: 'वीडियो मूड के अनुसार बैकग्राउंड बीट जोड़ें', targetGlobalMs: (total * 0.65).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.music_note, color: Colors.greenAccent),
      _DirectorPlanItem(actionType: 'slowmo', title: 'स्लो मोशन रखें (0.5x Slow-Mo)', detail: 'खास पल को धीमी गति में चलाएं', targetGlobalMs: (total * 0.80).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.slow_motion_video, color: Colors.purpleAccent),
    ];
  }

  Future<void> _applyDirectorRecommendation(_DirectorPlanItem item) async {
    await _commitSeekToCursor(item.targetGlobalMs, selectSegment: true);
    if (item.actionType == 'cut') {
      await _splitAtCursor();
    } else if (item.actionType == 'zoom') {
      setState(() {
        _previewZoomScale = _previewZoomScale > 1.05 ? 1.0 : 1.25;
      });
    } else if (item.actionType == 'music') {
      _selectPresetTrack('Desi Energetic Beat');
    } else if (item.actionType == 'slowmo') {
      setState(() => _playbackSpeed = 0.5);
      await _applyAudioSettingsToPlayer();
    }
  }

  List<_MistakeIssue> _buildMistakeDoctorList() {
    final total = _totalTimelineMs;
    if (total <= 0) return const [];
    return [
      _MistakeIssue(id: 'shake_1', category: 'कैमरा हिला', title: 'संभावित कैमरा झटका (${_formatSec(total * 0.30)})', fixLabel: 'Zoom Stabilize', targetGlobalMs: (total * 0.30).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.vibration, color: Colors.orangeAccent),
      _MistakeIssue(id: 'audio_1', category: 'आवाज़ खराब', title: 'आवाज़ स्तर असंतुलित (${_formatSec(total * 0.55)})', fixLabel: 'Fix Voice', targetGlobalMs: (total * 0.55).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.mic_off, color: Colors.cyanAccent),
      _MistakeIssue(id: 'unwanted_1', category: 'अनचाहा हिस्सा', title: 'अंत का अतिरिक्त भाग (${_formatSec(total * 0.88)})', fixLabel: 'Cut End', targetGlobalMs: (total * 0.88).clamp(250.0, (total - 250).clamp(250.0, total)), icon: Icons.content_cut, color: Colors.redAccent),
    ];
  }

  Future<void> _fixMistakeWithOneTap(_MistakeIssue issue) async {
    await _commitSeekToCursor(issue.targetGlobalMs, selectSegment: true);
    if (issue.id == 'shake_1') {
      setState(() {
        _previewZoomScale = 1.15;
        _fixedIssueIds.add(issue.id);
      });
    } else if (issue.id == 'audio_1') {
      setState(() {
        if (_currentSegment != null) _currentSegment!.isMuted = false;
        _volumePercent = 120.0;
        _selectedVoiceIndex = 1;
        _fixedIssueIds.add(issue.id);
      });
      await _applyAudioSettingsToPlayer();
    } else if (issue.id == 'unwanted_1') {
      await _setTrimOutAtCursor();
      setState(() {
        _fixedIssueIds.add(issue.id);
      });
    }
  }

  Future<void> _arrangeStoryClipsInOrder() async {
    if (_segments.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कहानी क्रम के लिए कम से कम 2–20 क्लिप्स जोड़ें।')),
      );
      return;
    }

    final sorted = List<_ClipSegment>.from(_segments)
      ..sort((a, b) => a.durationMs.compareTo(b.durationMs));

    final arranged = <_ClipSegment>[];
    if (sorted.length == 2) {
      arranged.add(sorted[0]);
      arranged.add(sorted[1]);
    } else {
      final intro = sorted.first;
      final outro = sorted[1];
      final middle = sorted.sublist(2);
      arranged.add(intro);
      arranged.addAll(middle);
      arranged.add(outro);
    }

    for (int i = 0; i < arranged.length; i++) {
      if (i == 0) {
        arranged[i].storyRole = 'शुरुआत (Intro)';
      } else if (i == arranged.length - 1) {
        arranged[i].storyRole = 'अंत (Outro)';
      } else {
        arranged[i].storyRole = 'बीच (Middle)';
      }
    }

    setState(() {
      _segments
        ..clear()
        ..addAll(arranged);
      _selectedSegmentIndex = 0;
      _cursorMs = 0.0;
    });

    await _ensureControllerForSegment(0, seekLocalMs: _segments.first.startMs);
  }

  Future<void> _applyEmotionSoundOption(_EmotionSoundOption opt) async {
    setState(() {
      _selectedAudioLabel = opt.soundTitle;
      _activeEmotionSoundTag = '${opt.emotionLabel} • ${opt.fxNote}';
      if (opt.id == 'slowmo') {
        _playbackSpeed = 0.5;
      } else if (opt.id == 'victory') {
        _volumePercent = 130.0;
        if (_currentSegment != null) _currentSegment!.isMuted = false;
      } else if (opt.id == 'sad') {
        _volumePercent = 80.0;
        if (_currentSegment != null) _currentSegment!.isMuted = false;
      }
    });
    await _applyAudioSettingsToPlayer();
  }

  Future<void> _addVideoClip() async {
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;

      await _controller?.pause();
      final tempCtrl = VideoPlayerController.file(File(picked.path));
      await tempCtrl.initialize();

      final durMs =
          tempCtrl.value.duration.inMilliseconds.clamp(1000, 600000).toDouble();
      final vidW = tempCtrl.value.size.width;
      final vidH = tempCtrl.value.size.height;
      final vidRatio =
          (vidW > 0 && vidH > 0) ? (vidW / vidH) : _selectedRatio.ratio;
      await tempCtrl.dispose();

      final matchedRatio = _matchClosestRatio(vidRatio);

      final newSeg = _ClipSegment(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        file: File(picked.path),
        sourceDurationMs: durMs,
        startMs: 0.0,
        endMs: durMs,
      );

      final insertIndex = _segments.length;
      if (!mounted) return;
      setState(() {
        _mode = _StudioMode.video;
        _segments.add(newSeg);
        _selectedSegmentIndex = insertIndex;
        _cursorMs = _timelineOffsetOfSegmentStart(insertIndex);
        _fixedIssueIds.clear();
        _selectedRatio = matchedRatio;
        _fitMode = true;
        _cropZoomScale = 1.0;
        _previewZoomScale = 1.0;
        _quarterTurns = 0;
      });

      await _ensureControllerForSegment(insertIndex, seekLocalMs: 0.0);
      await _controller?.play();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video add nahi ho paayi: $e')),
      );
    }
  }

  Future<void> _pickCustomBackgroundFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!mounted) return;
    setState(() {
      _customBgImage = File(picked.path);
      _useCustomBgImage = true;
    });
  }

  Future<void> _pickCustomStickerFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final file = File(picked.path);
    setState(() {
      _importedCustomStickerFile = file;
      _addedStickers.add('custom_import');
      _stickerOffsets.putIfAbsent('custom_import', () => Offset.zero);
      _stickerScales.putIfAbsent('custom_import', () => 1.0);
      _selectedStickerId = 'custom_import';
    });
  }

  Future<void> _pickPhoneAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac', 'mp4'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;

      final file = File(path);
      final name = result.files.single.name;
      await _audioPlayer.stop();
      await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
      await _audioPlayer.play(DeviceFileSource(file.path));

      if (!mounted) return;
      setState(() {
        _attachedAudioFile = file;
        _selectedAudioLabel = name;
        _isAudioPlaying = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio file select nahi ho payi: $e')),
      );
    }
  }

  Future<void> _extractAudioFromPickedVideo() async {
    try {
      final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null) return;

      final tempDir = await getTemporaryDirectory();
      final outAudioPath =
          '${tempDir.path}/ZapCut_Extracted_${DateTime.now().millisecondsSinceEpoch}.m4a';

      final cmd =
          '-y -i ${_escapeFfArg(picked.path)} -vn -c:a aac -b:a 128k ${_escapeFfArg(outAudioPath)}';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();

      if (ReturnCode.isSuccess(rc) && File(outAudioPath).existsSync()) {
        final file = File(outAudioPath);
        await _audioPlayer.stop();
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(file.path));

        if (!mounted) return;
        setState(() {
          _attachedAudioFile = file;
          _selectedAudioLabel = 'Extracted Audio (${picked.name})';
          _isAudioPlaying = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video se audio extract hokar add ho gaya!')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Is video se audio extract nahi ho saka.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio extract error: $e')),
      );
    }
  }

  Future<void> _startMicRecordingWithCountdown() async {
    if (_isRecordingMic || _countdownSec > 0) return;

    final hasPerm = await _audioRecorder.hasPermission();
    if (!hasPerm) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mic permission dein voice record karne ke liye.')),
      );
      return;
    }

    setState(() => _countdownSec = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdownSec > 1) {
        setState(() => _countdownSec--);
      } else {
        timer.cancel();
        setState(() => _countdownSec = 0);
        await _beginActualMicRecord();
      }
    });
  }

  Future<void> _beginActualMicRecord() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final recPath =
          '${tempDir.path}/ZapCut_Voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: recPath,
      );
      if (!mounted) return;
      setState(() {
        _isRecordingMic = true;
        _selectedAudioLabel = 'Recording Mic...';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mic record start nahi hua: $e')),
      );
    }
  }

  Future<void> _stopMicRecording() async {
    if (!_isRecordingMic) return;
    try {
      final path = await _audioRecorder.stop();
      if (!mounted) return;
      setState(() => _isRecordingMic = false);

      if (path != null && File(path).existsSync()) {
        final file = File(path);
        await _audioPlayer.stop();
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(file.path));

        setState(() {
          _attachedAudioFile = file;
          _selectedAudioLabel = 'Mic Voiceover (Recorded)';
          _isAudioPlaying = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRecordingMic = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Recording save error: $e')),
      );
    }
  }

  void _previewCursorDuringDrag(double globalMs) {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);
    setState(() {
      _cursorMs = clamped;
      _selectedSegmentIndex = loc.index;
    });
  }

  Future<void> _commitSeekToCursor(double globalMs, {bool selectSegment = false}) async {
    if (_segments.isEmpty) return;
    final clamped = globalMs.clamp(0.0, _totalTimelineMs).toDouble();
    final loc = _locateAtTimeline(clamped);

    setState(() {
      _cursorMs = clamped;
      if (selectSegment) {
        _selectedSegmentIndex = loc.index;
      }
    });

    await _ensureControllerForSegment(loc.index, seekLocalMs: loc.localMs);
  }

  Future<void> _selectSegmentAtIndex(int index) async {
    if (index < 0 || index >= _segments.length) return;
    await _controller?.pause();
    final startGlobal = _timelineOffsetOfSegmentStart(index);
    setState(() {
      _selectedSegmentIndex = index;
      _cursorMs = startGlobal;
    });
    await _ensureControllerForSegment(index, seekLocalMs: _segments[index].startMs);
  }

  Future<void> _splitAtCursor() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle + se video add karein.')),
      );
      return;
    }

    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final cutLocalMs = loc.localMs;

    if ((cutLocalMs - seg.startMs) < 250 || (seg.endMs - cutLocalMs) < 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cursor ko clip ke andar rakhein jahan cut/split karna hai.')),
      );
      return;
    }

    final firstPart = _ClipSegment(
      id: '${seg.id}_a_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutLocalMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    final secondPart = _ClipSegment(
      id: '${seg.id}_b_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutLocalMs,
      endMs: seg.endMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    setState(() {
      _segments.replaceRange(idx, idx + 1, [firstPart, secondPart]);
      _selectedSegmentIndex = idx + 1;
    });
  }

  Future<void> _cutMiddleSliceAtCursor({double sliceMs = 1500.0}) async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final half = sliceMs * 0.5;
    final cutStart = (loc.localMs - half).clamp(seg.startMs, seg.endMs);
    final cutEnd = (loc.localMs + half).clamp(seg.startMs, seg.endMs);

    if ((cutStart - seg.startMs) < 250 || (seg.endMs - cutEnd) < 250) {
      await _splitAtCursor();
      return;
    }

    final leftPart = _ClipSegment(
      id: '${seg.id}_cutL_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: seg.startMs,
      endMs: cutStart,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    final rightPart = _ClipSegment(
      id: '${seg.id}_cutR_${DateTime.now().microsecondsSinceEpoch}',
      file: seg.file,
      sourceDurationMs: seg.sourceDurationMs,
      startMs: cutEnd,
      endMs: seg.endMs,
      storyRole: seg.storyRole,
      isMuted: seg.isMuted,
    );

    await _controller?.pause();
    setState(() {
      _segments.replaceRange(idx, idx + 1, [leftPart, rightPart]);
      _selectedSegmentIndex = idx + 1;
      _cursorMs = _timelineOffsetOfSegmentStart(idx + 1);
    });
    await _ensureControllerForSegment(idx + 1, seekLocalMs: rightPart.startMs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${(sliceMs / 1000).toStringAsFixed(1)}s unwanted part cut ho gaya!')),
    );
  }

  Future<void> _deleteSelectedSegment() async {
    if (_segments.isEmpty) return;
    final idx = _selectedSegmentIndex.clamp(0, _segments.length - 1);

    await _controller?.pause();
    setState(() {
      _segments.removeAt(idx);
      if (_segments.isEmpty) {
        _selectedSegmentIndex = 0;
        _cursorMs = 0.0;
        _loadedFilePath = null;
        _previewZoomScale = 1.0;
      } else {
        _selectedSegmentIndex = idx.clamp(0, _segments.length - 1);
        _cursorMs = _timelineOffsetOfSegmentStart(_selectedSegmentIndex);
      }
      _showToolDrawer = false;
    });

    if (_segments.isNotEmpty) {
      await _ensureControllerForSegment(
        _selectedSegmentIndex,
        seekLocalMs: _segments[_selectedSegmentIndex].startMs,
      );
    } else {
      await _controller?.dispose();
      _controller = null;
    }
  }

  Future<void> _setTrimInAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final nextStart = loc.localMs
        .clamp(0.0, (seg.endMs - 250).clamp(0.0, seg.sourceDurationMs))
        .toDouble();

    setState(() {
      seg.startMs = nextStart;
      _selectedSegmentIndex = idx;
      _cursorMs = _timelineOffsetOfSegmentStart(idx);
    });
    await _controller?.seekTo(Duration(milliseconds: nextStart.round()));
  }

  Future<void> _setTrimOutAtCursor() async {
    if (_segments.isEmpty) return;
    final loc = _locateAtTimeline(_cursorMs);
    final idx = loc.index;
    final seg = _segments[idx];
    final nextEnd = loc.localMs
        .clamp((seg.startMs + 250).clamp(0.0, seg.sourceDurationMs), seg.sourceDurationMs)
        .toDouble();

    setState(() {
      seg.endMs = nextEnd;
      _selectedSegmentIndex = idx;
      _cursorMs = (_timelineOffsetOfSegmentStart(idx) + seg.durationMs)
          .clamp(0.0, _totalTimelineMs)
          .toDouble();
    });
  }

  void _selectPresetTrack(String trackName) {
    setState(() {
      _attachedAudioFile = null;
      _selectedAudioLabel = trackName;
      _isAudioPlaying = false;
    });
  }

  Future<void> _toggleAudioPlayPause() async {
    if (_selectedAudioLabel == null) return;
    if (_isAudioPlaying) {
      await _audioPlayer.pause();
      setState(() => _isAudioPlaying = false);
    } else {
      if (_attachedAudioFile != null && _attachedAudioFile!.existsSync()) {
        await _audioPlayer.setVolume((_bgMusicVolumePercent / 100.0).clamp(0.0, 1.0));
        await _audioPlayer.play(DeviceFileSource(_attachedAudioFile!.path));
      }
      setState(() => _isAudioPlaying = true);
    }
  }

  Future<void> _removeAudio() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _attachedAudioFile = null;
      _selectedAudioLabel = null;
      _isAudioPlaying = false;
      _activeEmotionSoundTag = '';
    });
  }

  String _escapeFfArg(String input) => '"${input.replaceAll('"', '\\"')}"';

  bool get _isEffectActiveNow {
    if (_selectedEffectId == 'none') return false;
    if (_effectDurationSec >= 90.0) return true;
    final endMs = _effectStartMs + (_effectDurationSec * 1000.0);
    return _cursorMs >= _effectStartMs && _cursorMs <= endMs;
  }

  String _buildFfFilterChain() {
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

    final combinedZoom = (_cropZoomScale * _previewZoomScale).clamp(0.5, 2.5);
    if ((combinedZoom - 1.0).abs() > 0.02) {
      final sw = (w / combinedZoom).round().clamp(160, w);
      final sh = (h / combinedZoom).round().clamp(160, h);
      parts.add('crop=$sw:$sh:(iw-$sw)/2:(ih-$sh)/2');
    }

    if (_fitMode) {
      parts.add('scale=$w:$h:force_original_aspect_ratio=decrease');
      parts.add('pad=$w:$h:(ow-iw)/2:(oh-ih)/2:black');
    } else {
      parts.add('scale=$w:$h:force_original_aspect_ratio=increase');
      parts.add('crop=$w:$h');
    }

    final voice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    final totalBright = (_brightnessOffset + voice.brightnessShift) / 255.0;
    if (totalBright.abs() > 0.005) {
      parts.add('eq=brightness=${totalBright.toStringAsFixed(3)}');
    }

    final filterName = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)].name;
    if (filterName == 'Dramatic B&W' || filterName == 'Sepia Story') {
      parts.add('hue=s=0');
    }

    if (_selectedEffectId == 'bw' || _selectedEffectId == 'retro_bw') {
      parts.add('hue=s=0');
    } else if (_selectedEffectId == 'blur' || _selectedEffectId == 'ghost' || _selectedEffectId == 'glass') {
      parts.add('gblur=sigma=${(3.0 * _effectIntensity).toStringAsFixed(1)}');
    }

    if ((_playbackSpeed - 1.0).abs() > 0.02) {
      final ptsFactor = (1.0 / _playbackSpeed).clamp(0.33, 4.0);
      parts.add('setpts=${ptsFactor.toStringAsFixed(4)}*PTS');
    }

    return parts.join(',');
  }

  Future<void> _exportVideo() async {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export ke liye pehle + se video clip add karein.')),
      );
      return;
    }

    if (_isSaving) return;
    await _controller?.pause();
    await _audioPlayer.pause();

    setState(() {
      _isSaving = true;
      _exportStatusText = 'Exporting ${_selectedRatio.shortTag} (${_selectedExportRes}, ${_selectedExportFps}fps)...';
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final outPath =
          '${tempDir.path}/ZapCut_${_selectedRatio.shortTag.replaceAll(':', 'x')}_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final vf = _buildFfFilterChain();
      final firstSeg = _segments.first;
      final ssSec = (firstSeg.startMs / 1000.0).toStringAsFixed(2);
      final durSec = (firstSeg.durationMs / 1000.0).toStringAsFixed(2);
      final gain = _effectiveVolumeGain();
      final muteArg = gain <= 0.001 ? ' -an' : ' -af volume=${gain.toStringAsFixed(2)}';
      final fpsArg = ' -r $_selectedExportFps';

      final cmd =
          '-y -ss $ssSec -t $durSec -i ${_escapeFfArg(firstSeg.file.path)} -vf ${_escapeFfArg(vf)}$fpsArg$muteArg -c:v libx264 -preset fast -crf 22 ${_escapeFfArg(outPath)}';

      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();

      if (ReturnCode.isSuccess(rc) && File(outPath).existsSync()) {
        await Gal.putVideo(outPath);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Video (${_selectedRatio.shortTag}, ${_selectedExportRes}) gallery mein save ho gayi!'),
          ),
        );
      } else {
        await Gal.putVideo(firstSeg.file.path);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Original video gallery mein save ho gayi.')),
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

  Future<void> _pickPhotoForEditor() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    setState(() {
      _mode = _StudioMode.photo;
      _photoFile = File(picked.path);
      _photoFilterIndex = 0;
      _photoBlendIndex = 0;
      _photoBrightness = 0.0;
      _photoQuarterTurns = 0;
      _photoFlipH = false;
      _photoShowText = false;
      _photoTextOffset = Offset.zero;
      _photoFrameBorder = 0.0;
    });
  }

  Future<void> _saveEditedPhoto() async {
    if (_photoFile == null || _isSavingPhoto) return;
    setState(() => _isSavingPhoto = true);
    try {
      final pngBytes = await _captureBoundaryPng(_photoBoundaryKey, pixelRatio: 2.5);
      if (pngBytes == null || !mounted) return;
      await Gal.putImageBytes(
        pngBytes,
        name: 'ZapCut_Photo_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edited photo gallery mein save ho gayi!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Photo save error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  Future<void> _pickPhotosForCollage() async {
    final List<XFile> picked = await _picker.pickMultiImage();
    if (picked.isEmpty || !mounted) return;
    final files = picked.take(6).map((x) => File(x.path)).toList();
    setState(() {
      _mode = _StudioMode.collage;
      _collageFiles = files;
      _selectedCollageSlot = 0;
      _collageBlendIndex = 0;
      _freestyleOffsets
        ..clear()
        ..addAll(
          List.generate(
            files.length,
            (i) => Offset((i - 1) * 18.0, (i % 2 == 0 ? -1 : 1) * 14.0),
          ),
        );
    });
  }

  Future<void> _saveCollageImage() async {
    if (_collageFiles.isEmpty || _isSavingCollage) return;
    setState(() => _isSavingCollage = true);
    try {
      final pngBytes = await _captureBoundaryPng(_collageBoundaryKey, pixelRatio: 2.5);
      if (pngBytes == null || !mounted) return;
      await Gal.putImageBytes(
        pngBytes,
        name: 'ZapCut_Collage_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collage photo gallery mein save ho gayi!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Collage save error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSavingCollage = false);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _pipVideoController?.dispose();
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    _textInputController.dispose();
    _thumbnailTitleController.dispose();
    _stickerSearchController.dispose();
    super.dispose();
  }

  Widget _buildBackgroundLayer() {
    if (_useCustomBgImage &&
        _customBgImage != null &&
        _customBgImage!.existsSync()) {
      return Positioned.fill(
        child: Image.file(
          _customBgImage!,
          fit: BoxFit.cover,
        ),
      );
    }
    final bg = _backgrounds[_selectedBgIndex.clamp(0, _backgrounds.length - 1)];
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bg.colors,
          ),
        ),
      ),
    );
  }

  Widget _applyAnimationTransform(Widget child) {
    final bool isPlaying = _controller?.value.isPlaying ?? false;
    final bool effectOn = _isEffectActiveNow;
    final t = (_cursorMs / 1000.0);

    double scale = 1.0;
    double dx = 0.0;
    double dy = 0.0;
    double skewX = 0.0;
    double angle = 0.0;
    double opacity = 1.0;

    final totalSec = (_totalTimelineMs / 1000.0).clamp(0.1, 9999.0);
    final remSec = (totalSec - t).clamp(0.0, totalSec);

    if (t < 0.65) {
      final p = (t / 0.65).clamp(0.0, 1.0);
      if (_selectedInAnim == 'Fade In') {
        opacity = p;
      } else if (_selectedInAnim == 'Slide Up') {
        dy = (1.0 - p) * 32.0;
      } else if (_selectedInAnim == 'Zoom In') {
        scale = 0.75 + (0.25 * p);
      } else if (_selectedInAnim == 'Pop In') {
        scale = 0.5 + (0.5 * p);
      }
    }

    if (remSec < 0.65) {
      final pOut = (remSec / 0.65).clamp(0.0, 1.0);
      if (_selectedOutAnim == 'Fade Out') {
        opacity = math.min(opacity, pOut);
      } else if (_selectedOutAnim == 'Slide Down') {
        dy += (1.0 - pOut) * 32.0;
      } else if (_selectedOutAnim == 'Zoom Out') {
        scale *= 0.8 + (0.2 * pOut);
      } else if (_selectedOutAnim == 'Shrink Out') {
        scale *= 0.65 + (0.35 * pOut);
      }
    }

    if (_selectedComboAnim == 'Zoom Pop') {
      scale *= 1.0 + 0.04 * math.sin(t * 3.0);
    } else if (_selectedComboAnim == 'Swing Combo') {
      dx += 10.0 * math.sin(t * 2.5);
    } else if (_selectedComboAnim == 'Dramatic Push') {
      scale *= 1.0 + 0.05 * ((t * 0.4) % 1.0);
    } else if (_selectedComboAnim == 'Smooth Wave') {
      dy += 8.0 * math.cos(t * 2.8);
    }

    if (_selectedLoopAnim == 'Pulse') {
      scale *= 1.0 + 0.03 * math.sin(t * 5.0);
    } else if (_selectedLoopAnim == 'Shake') {
      dx += 4.0 * math.sin(t * 18.0);
    } else if (_selectedLoopAnim == 'Float') {
      dy += 6.0 * math.sin(t * 2.2);
    } else if (_selectedLoopAnim == 'Heartbeat') {
      final beat = math.pow(math.sin(t * 4.5).abs(), 6).toDouble();
      scale *= 1.0 + 0.06 * beat;
    }

    final k = _effectIntensity;
    if (effectOn) {
      if (!isPlaying) {
        switch (_selectedEffectId) {
          case 'jump_zoom':
          case 'pulse_ring':
          case 'beat_zoom':
          case 'zoom_film':
            scale *= 1.0 + (0.22 * k);
            break;
          case 'slow_zoom':
            scale *= 1.0 + (0.15 * k);
            break;
          case 'zoom_out':
            scale *= (1.0 - (0.14 * k)).clamp(0.72, 1.0);
            break;
          case 'bounce':
          case 'beat_punch':
          case 'leap':
            scale *= 1.0 + (0.16 * k);
            dy -= 9.0 * k;
            break;
          case 'tremble':
          case 'thrill':
          case 'beat_shake':
            scale *= 1.06;
            dx += 8.0 * k;
            dy -= 6.0 * k;
            break;
          case 'glitch_rgb':
          case 'vhs_shift':
          case 'analog_rgb':
          case 'retro2_vhs':
            scale *= 1.06;
            dx += 11.0 * k;
            break;
          case 'flicker_pro':
          case 'analog_flicker':
          case 'shutter':
            opacity *= 0.72;
            break;
          case 'vibrate_fast':
          case 'flutter':
          case 'node':
            scale *= 1.06;
            dx -= 8.0 * k;
            dy += 6.0 * k;
            break;
          case 'shake_pro':
          case 'earthquake':
          case 'cam_shake':
          case 'bass':
            scale *= 1.09;
            dx += 13.0 * k;
            dy += 9.0 * k;
            break;
          case 'swing_shake':
          case 'sway':
          case 'left':
          case 'style_motion_h':
          case 'dist_scan_h':
            scale *= 1.06;
            dx += 12.0 * k;
            break;
          case 'twist_wave':
          case 'skew_warp':
          case 'wave_roll':
          case 'warp':
          case 'flip':
          case 'elastic':
          case 'tilt_x':
          case 'dist_flip':
          case 'dist_swirl':
          case 'dist_wave':
            scale *= 1.07;
            skewX = 0.14 * k;
            dx += 8.0 * k;
            break;
          case 'roll':
            scale *= 1.07;
            angle = 0.25 * k;
            break;
          case 'convex':
          case 'dist_fisheye':
          case 'focus':
          case 'soul':
          case 'beat_soul':
            scale *= 1.18 + (0.12 * k);
            break;
          case 'motion_blur':
          case 'style_motion_v':
          case 'dist_scan_v':
          case 'tilt_y':
            scale *= 1.08;
            dy += 9.0 * k;
            break;
          default:
            break;
        }
      } else {
        switch (_selectedEffectId) {
          case 'jump_zoom':
          case 'pulse_ring':
          case 'beat_zoom':
          case 'zoom_film':
            scale *= 1.0 + 0.25 * k * (0.5 + 0.5 * math.sin(t * 7.0));
            break;
          case 'slow_zoom':
            scale *= 1.0 + 0.18 * k * ((t * 0.5) % 1.0);
            break;
          case 'zoom_out':
            scale *= (1.25 - 0.25 * k * ((t * 0.5) % 1.0)).clamp(0.75, 1.4);
            break;
          case 'bounce':
          case 'beat_punch':
          case 'leap':
            scale *= 1.0 + 0.20 * k * math.sin(t * 8.0).abs();
            dy -= 12.0 * k * math.sin(t * 8.0).abs();
            break;
          case 'tremble':
          case 'thrill':
          case 'beat_shake':
            scale *= 1.06;
            dx += 8.0 * k * math.sin(t * 28.0);
            dy += 6.0 * k * math.cos(t * 24.0);
            break;
          case 'glitch_rgb':
          case 'vhs_shift':
          case 'analog_rgb':
          case 'retro2_vhs':
            scale *= 1.06;
            dx += 12.0 * k * math.sin(t * 24.0);
            break;
          case 'flicker_pro':
          case 'analog_flicker':
          case 'shutter':
            opacity *= (0.55 + 0.45 * math.sin(t * 26.0).abs()).clamp(0.3, 1.0);
            break;
          case 'vibrate_fast':
          case 'flutter':
          case 'node':
            scale *= 1.07;
            dx += 9.0 * k * math.sin(t * 34.0);
            dy += 6.0 * k * math.cos(t * 30.0);
            break;
          case 'shake_pro':
          case 'earthquake':
          case 'cam_shake':
          case 'bass':
            scale *= 1.09;
            dx += 14.0 * k * math.sin(t * 16.0);
            dy += 10.0 * k * math.cos(t * 14.0);
            break;
          case 'swing_shake':
          case 'sway':
          case 'left':
          case 'style_motion_h':
          case 'dist_scan_h':
            scale *= 1.06;
            dx += 13.0 * k * math.sin(t * 7.5);
            break;
          case 'twist_wave':
          case 'skew_warp':
          case 'wave_roll':
          case 'warp':
          case 'flip':
          case 'elastic':
          case 'tilt_x':
          case 'dist_flip':
          case 'dist_swirl':
          case 'dist_wave':
            scale *= 1.07;
            skewX = 0.14 * k * math.sin(t * 6.5);
            dx += 9.0 * k * math.sin(t * 5.5);
            dy += 6.0 * k * math.cos(t * 6.5);
            break;
          case 'roll':
            scale *= 1.07;
            angle = t * 2.2 * k;
            break;
          case 'convex':
          case 'dist_fisheye':
          case 'focus':
          case 'soul':
          case 'beat_soul':
            scale *= 1.16 + 0.12 * k * (0.5 + 0.5 * math.sin(t * 6.0));
            break;
          case 'motion_blur':
          case 'style_motion_v':
          case 'dist_scan_v':
          case 'tilt_y':
            scale *= 1.08;
            dy += 9.0 * k * math.sin(t * 12.0);
            break;
          default:
            break;
        }
      }
    }

    final mat = Matrix4.identity()
      ..translate(dx, dy)
      ..rotateZ(angle)
      ..scale(scale.clamp(0.4, 2.5));
    if (skewX.abs() > 0.0001) {
      mat.setEntry(0, 1, skewX.clamp(-0.35, 0.35));
    }

    return Opacity(
      opacity: opacity.clamp(0.1, 1.0),
      child: Transform(
        alignment: Alignment.center,
        transform: mat,
        child: child,
      ),
    );
  }

  Widget _applyColorAndAdjust(Widget child) {
    Widget filtered = child;
    final bool isPlaying = _controller?.value.isPlaying ?? false;

    final voice = _voicePresets[_selectedVoiceIndex.clamp(0, _voicePresets.length - 1)];
    final totalBright = (_brightnessOffset + voice.brightnessShift).clamp(-80.0, 80.0);

    if (totalBright.abs() > 0.1) {
      filtered = ColorFiltered(
        colorFilter: ColorFilter.matrix(<double>[
          1, 0, 0, 0, totalBright,
          0, 1, 0, 0, totalBright,
          0, 0, 1, 0, totalBright,
          0, 0, 0, 1, 0,
        ]),
        child: filtered,
      );
    }

    final preset = _filters[_selectedFilterIndex.clamp(0, _filters.length - 1)];
    if (preset.matrix != null) {
      filtered = ColorFiltered(
        colorFilter: ColorFilter.matrix(preset.matrix!),
        child: filtered,
      );
    }

    if (_isEffectActiveNow) {
      final k = _effectIntensity;
      final id = _selectedEffectId;

      if (id == 'bw' || id == 'retro_bw' || id == 'dist_print' || id == 'dist_comic') {
        filtered = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: filtered,
        );
      } else if (id == 'lens_invert') {
        filtered = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            -1, 0, 0, 0, 255,
            0, -1, 0, 0, 255,
            0, 0, -1, 0, 255,
            0, 0, 0, 1, 0,
          ]),
          child: filtered,
        );
      }

      if (id == 'blur' ||
          id == 'ghost' ||
          id == 'glass' ||
          id == 'mosaic' ||
          id == 'blur_bass' ||
          id == 'blur_circle' ||
          id == 'blur_diamond' ||
          id == 'blur_hexagon' ||
          id == 'motion_blur' ||
          id == 'raindrop') {
        final sigma = (id == 'mosaic' || id == 'blur_diamond' || id == 'blur_hexagon')
            ? (6.5 * k)
            : (3.5 * k);
        filtered = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: filtered,
        );
      }

      if (id == 'glitch_rgb' || id == 'vhs_shift' || id == 'analog_rgb' || id == 'retro2_vhs') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(
              child: Container(color: Colors.redAccent.withValues(alpha: 0.14 * k)),
            ),
            IgnorePointer(
              child: Transform.translate(
                offset: Offset(6.0 * k, 0),
                child: Container(color: Colors.cyanAccent.withValues(alpha: 0.14 * k)),
              ),
            ),
          ],
        );
      } else if (id == 'scan_flash' || id == 'strobe' || id == 'flash' || id == 'beat_white' || id == 'retro2_flash' || id == 'cel_flash') {
        final flashAlpha = isPlaying
            ? (0.30 * k * (0.5 + 0.5 * math.sin(_cursorMs / 120.0))).clamp(0.05, 0.5)
            : (0.22 * k).clamp(0.05, 0.45);
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.white.withValues(alpha: flashAlpha))),
          ],
        );
      } else if (id == 'black') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.black.withValues(alpha: (0.45 * k).clamp(0.0, 0.85)))),
          ],
        );
      } else if (id == 'bright' || id == 'retro2_light' || id == 'lens_light' || id == 'weather_sunlight') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.amberAccent.withValues(alpha: 0.20 * k))),
          ],
        );
      } else if (id == 'date' || id == 'short_film' || id == 'super_8' || id == 'classic' || id == 'retro_noise' || id == 'retro2_grain') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: const Color(0xFFD99B52).withValues(alpha: 0.16 * k))),
          ],
        );
      } else if (id == 'cel_neon' || id == 'cel_colorama' || id == 'bling_twinkle') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.purpleAccent.withValues(alpha: 0.18 * k))),
          ],
        );
      } else if (id == 'bling_pink' || id == 'bling_love' || id == 'bling_glow' || id == 'cel_ribbon') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.pinkAccent.withValues(alpha: 0.18 * k))),
          ],
        );
      } else if (id == 'cel_fire' || id == 'retro2_rec' || id == 'lens_leakage') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.deepOrangeAccent.withValues(alpha: 0.18 * k))),
          ],
        );
      } else if (id == 'weather_snow' || id == 'weather_ripple' || id == 'cel_bubble' || id == 'glass_crack') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            IgnorePointer(child: Container(color: Colors.lightBlueAccent.withValues(alpha: 0.15 * k))),
          ],
        );
      } else if (id == 'split_2') {
        filtered = Column(
          children: [
            Expanded(child: ClipRect(child: filtered)),
            const SizedBox(height: 2),
            Expanded(child: ClipRect(child: filtered)),
          ],
        );
      } else if (id == 'split_4') {
        filtered = Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(child: ClipRect(child: filtered)),
                  const SizedBox(width: 2),
                  Expanded(child: ClipRect(child: filtered)),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: ClipRect(child: filtered)),
                  const SizedBox(width: 2),
                  Expanded(child: ClipRect(child: filtered)),
                ],
              ),
            ),
          ],
        );
      } else if (id == 'split_nine' || id == 'split_kaleido') {
        filtered = Column(
          children: List.generate(3, (r) {
            return Expanded(
              child: Row(
                children: List.generate(3, (c) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: c < 2 ? 2 : 0, bottom: r < 2 ? 2 : 0),
                      child: ClipRect(child: filtered),
                    ),
                  );
                }),
              ),
            );
          }),
        );
      } else if (id == 'cinema_bar') {
        filtered = Stack(
          fit: StackFit.expand,
          children: [
            filtered,
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(height: 24, color: Colors.black),
                Container(height: 24, color: Colors.black),
              ],
            ),
          ],
        );
      }
    }

    return filtered;
  }

  Widget _buildVideoMediaChild() {
    if (_isSwitchingController) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.amber),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: Text(
          'Tap + to add video clip',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      );
    }

    final w = _controller!.value.size.width;
    final h = _controller!.value.size.height;
    final safeW = w > 0 ? w : 1080.0;
    final safeH = h > 0 ? h : 1920.0;

    Widget videoCore = SizedBox(
      width: safeW,
      height: safeH,
      child: VideoPlayer(_controller!),
    );

    if (_fitMode) {
      videoCore = FittedBox(fit: BoxFit.contain, child: videoCore);
    } else {
      videoCore = SizedBox.expand(
        child: FittedBox(fit: BoxFit.cover, child: videoCore),
      );
    }

    Widget transformed = Transform.scale(
      scale: (_cropZoomScale * _previewZoomScale).clamp(0.5, 2.5),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scale(_flipHorizontal ? -1.0 : 1.0, _flipVertical ? -1.0 : 1.0),
        child: RotatedBox(
          quarterTurns: _quarterTurns,
          child: videoCore,
        ),
      ),
    );

    transformed = _applyAnimationTransform(transformed);
    return _applyColorAndAdjust(transformed);
  }

  Widget _buildStickerLayer() {
    if (_addedStickers.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: _addedStickers.map((id) {
        final offset = _stickerOffsets[id] ?? Offset.zero;
        final scale = _stickerScales[id] ?? 1.0;
        final isSelected = _selectedStickerId == id;

        if (id == 'custom_import' && _importedCustomStickerFile != null) {
          return Positioned(
            left: 110 + offset.dx,
            top: 90 + offset.dy,
            child: GestureDetector(
              onTap: () => setState(() => _selectedStickerId = id),
              onPanUpdate: (d) => setState(() {
                _selectedStickerId = id;
                _stickerOffsets[id] = offset + d.delta;
              }),
              child: Transform.scale(
                scale: scale.clamp(0.5, 2.4),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.amber : Colors.white54,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _importedCustomStickerFile!,
                      width: 66,
                      height: 66,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final item = _stickersList.firstWhere(
          (s) => s.id == id,
          orElse: () => _stickersList.first,
        );

        return Positioned(
          left: 110 + offset.dx,
          top: 90 + offset.dy,
          child: GestureDetector(
            onTap: () => setState(() => _selectedStickerId = id),
            onPanUpdate: (d) => setState(() {
              _selectedStickerId = id;
              _stickerOffsets[id] = offset + d.delta;
            }),
            child: Transform.scale(
              scale: scale.clamp(0.5, 2.4),
              child: item.isTextBadge
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.black26,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        item.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.amber : Colors.white24,
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: item.color, size: 28),
                          if (item.isGif)
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'GIF',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPipLayer() {
    if (_pipMediaFile == null) return const SizedBox.shrink();

    Widget pipContent;
    if (_pipIsVideo &&
        _pipVideoController != null &&
        _pipVideoController!.value.isInitialized) {
      pipContent = SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _pipVideoController!.value.size.width,
            height: _pipVideoController!.value.size.height,
            child: VideoPlayer(_pipVideoController!),
          ),
        ),
      );
    } else if (_pipMediaFile!.existsSync()) {
      pipContent = Image.file(_pipMediaFile!, fit: BoxFit.cover);
    } else {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: 110 + _pipOffset.dx,
      top: 90 + _pipOffset.dy,
      child: GestureDetector(
        onPanUpdate: (d) => setState(() => _pipOffset += d.delta),
        child: Transform.scale(
          scale: _pipScale.clamp(0.2, 0.9),
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: _pipShowBorder
                  ? Border.all(color: Colors.cyanAccent, width: 2)
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: pipContent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailBannerOverlay() {
    if (!_thumbnailModeActive || !_showThumbnailBanner) {
      return const SizedBox.shrink();
    }
    final titleText = _thumbnailTitleController.text.trim().isEmpty
        ? 'BIG REVEAL!'
        : _thumbnailTitleController.text.trim();

    return Positioned.fill(
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Align(
            alignment: _thumbnailTitleAlign,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _thumbnailBadge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: _thumbnailHighlightBox
                      ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
                      : EdgeInsets.zero,
                  decoration: _thumbnailHighlightBox
                      ? BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(6),
                        )
                      : null,
                  child: Text(
                    titleText,
                    style: TextStyle(
                      color: _thumbnailHighlightBox ? Colors.black : Colors.amber,
                      fontSize: _thumbnailFontSize,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCanvas() {
    final activeRatio = _thumbnailModeActive
        ? _thumbnailSizes.firstWhere(
            (r) => r.shortTag == _selectedRatio.shortTag,
            orElse: () => _thumbnailSizes.first,
          )
        : _selectedRatio;

    return Center(
      child: AspectRatio(
        aspectRatio: activeRatio.ratio,
        child: RepaintBoundary(
          key: _canvasBoundaryKey,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _thumbnailModeActive ? Colors.amber : Colors.white24,
                width: _thumbnailModeActive ? 2.0 : 1.2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildBackgroundLayer(),
                  _buildVideoMediaChild(),
                  _buildPipLayer(),
                  _buildStickerLayer(),
                  if (_showOverlayText && _textInputController.text.trim().isNotEmpty)
                    Positioned(
                      left: 90 + _textOffset.dx,
                      top: 85 + _textOffset.dy,
                      child: GestureDetector(
                        onPanUpdate: (d) => setState(() => _textOffset += d.delta),
                        child: Container(
                          padding: _textHasBackground
                              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
                              : EdgeInsets.zero,
                          decoration: _textHasBackground
                              ? BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.58),
                                  borderRadius: BorderRadius.circular(6),
                                )
                              : null,
                          child: Text(
                            _textInputController.text.trim(),
                            style: TextStyle(
                              color: _selectedTextColor,
                              fontSize: _textFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  _buildThumbnailBannerOverlay(),
                  if (_showSafeZone)
                    IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.cyanAccent.withValues(alpha: 0.55),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();

    Widget content;

    if (_activeTool == 'Canvas') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.aspect_ratio, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Canvas: ${_selectedRatio.label} • ${_fitMode ? "Fit" : "Fill"}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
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
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _allRatios.length,
              itemBuilder: (ctx, i) {
                final opt = _allRatios[i];
                final sel = opt.shortTag == _selectedRatio.shortTag;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    avatar: Icon(opt.platformIcon, size: 14, color: sel ? Colors.black : opt.platformColor),
                    label: Text(opt.shortTag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    selected: sel,
                    selectedColor: Colors.amber,
                    backgroundColor: const Color(0xFF1F232E),
                    onSelected: (_) => setState(() {
                      _selectedRatio = opt;
                      _fitMode = true;
                    }),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Fit', style: TextStyle(fontSize: 11)),
                selected: _fitMode,
                selectedColor: Colors.amber,
                onSelected: (_) => setState(() => _fitMode = true),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('Fill', style: TextStyle(fontSize: 11)),
                selected: !_fitMode,
                selectedColor: Colors.amber,
                onSelected: (_) => setState(() => _fitMode = false),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Safe Zone', style: TextStyle(fontSize: 11)),
                selected: _showSafeZone,
                selectedColor: Colors.cyanAccent,
                onSelected: (v) => setState(() => _showSafeZone = v),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Audio') {
      final filteredSongs =
          _curatedSongs.where((s) => s.language == _songLangFilter).toList();
      final filteredSfx =
          _sfxItems.where((s) => s.category == _sfxCategoryFilter).toList();

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _selectedAudioLabel != null
                      ? 'Audio: $_selectedAudioLabel'
                      : 'Audio Studio (Songs / SFX / Voiceover)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              if (_selectedAudioLabel != null) ...[
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: _toggleAudioPlayPause,
                  icon: Icon(
                    _isAudioPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: Colors.greenAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 24)),
                  onPressed: _removeAudio,
                  child: const Text('Remove', style: TextStyle(color: Colors.redAccent, fontSize: 11)),
                ),
              ],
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
              for (final tab in ['Songs', 'SFX', 'Voiceover'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(tab, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    selected: _audioSubTab == tab,
                    selectedColor: Colors.cyanAccent,
                    backgroundColor: const Color(0xFF1F232E),
                    onSelected: (_) => setState(() => _audioSubTab = tab),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (_audioSubTab == 'Songs') ...[
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Hindi', style: TextStyle(fontSize: 10.5)),
                  selected: _songLangFilter == 'Hindi',
                  selectedColor: Colors.amber,
                  onSelected: (_) => setState(() => _songLangFilter = 'Hindi'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text('English', style: TextStyle(fontSize: 10.5)),
                  selected: _songLangFilter == 'English',
                  selectedColor: Colors.amber,
                  onSelected: (_) => setState(() => _songLangFilter = 'English'),
                ),
                const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(60, 24)),
                  onPressed: _pickPhoneAudioFile,
                  icon: const Icon(Icons.folder_open, size: 14, color: Colors.cyanAccent),
                  label: const Text('Phone Audio', style: TextStyle(fontSize: 10.5, color: Colors.cyanAccent)),
                ),
              ],
            ),
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: filteredSongs.length,
                itemBuilder: (ctx, i) {
                  final song = filteredSongs[i];
                  final sel = _selectedAudioLabel == song.title;
                  return GestureDetector(
                    onTap: () => _selectPresetTrack(song.title),
                    child: Container(
                      width: 148,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: sel ? song.accent.withValues(alpha: 0.22) : const Color(0xFF0E1015),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: sel ? song.accent : Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${song.mood} • ${song.durationText}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white54, fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else if (_audioSubTab == 'SFX') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in ['Popular', 'Transition', 'Dramatic', 'Game'])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(cat, style: const TextStyle(fontSize: 10.5)),
                        selected: _sfxCategoryFilter == cat,
                        selectedColor: Colors.purpleAccent,
                        onSelected: (_) => setState(() => _sfxCategoryFilter = cat),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: filteredSfx.length,
                itemBuilder: (ctx, i) {
                  final sfx = filteredSfx[i];
                  final sel = _selectedAudioLabel == sfx.name;
                  return GestureDetector(
                    onTap: () => _selectPresetTrack(sfx.name),
                    child: Container(
                      width: 112,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: sel ? sfx.color.withValues(alpha: 0.22) : const Color(0xFF0E1015),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: sel ? sfx.color : Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Icon(sfx.icon, color: sfx.color, size: 16),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              sfx.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 10.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRecordingMic ? Colors.redAccent : Colors.greenAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: _countdownSec > 0
                      ? null
                      : (_isRecordingMic ? _stopMicRecording : _startMicRecordingWithCountdown),
                  icon: Icon(_isRecordingMic ? Icons.stop : Icons.mic, size: 16),
                  label: Text(
                    _countdownSec > 0
                        ? 'Starting in $_countdownSec...'
                        : (_isRecordingMic ? 'Stop Mic' : 'Record Voice'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber,
                    side: const BorderSide(color: Colors.amber),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: _extractAudioFromPickedVideo,
                  icon: const Icon(Icons.video_file, size: 15),
                  label: const Text('Extract Video Audio', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ],
          Row(
            children: [
              const Text('Music Vol', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
              Expanded(
                child: Slider(
                  value: _bgMusicVolumePercent.clamp(0.0, 150.0),
                  min: 0.0,
                  max: 150.0,
                  activeColor: Colors.cyanAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) async {
                    setState(() => _bgMusicVolumePercent = v);
                    await _audioPlayer.setVolume((v / 100.0).clamp(0.0, 1.0));
                  },
                ),
              ),
              Text('${_bgMusicVolumePercent.round()}%', style: const TextStyle(color: Colors.cyanAccent, fontSize: 10.5)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Effect') {
      final items = _effectsList.where((e) => e.category == _effectCategory).toList();
      final activeEff = _effectsList.firstWhere(
        (e) => e.id == _selectedEffectId,
        orElse: () => _effectsList.first,
      );

      final durationOptions = [
        (1.0, '1.0s'),
        (2.0, '2.0s'),
        (3.0, '3.0s'),
        (99.0, 'Full'),
      ];

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Effects: ${activeEff.name} (${_effectDurationSec >= 90 ? 'Full' : '${_effectDurationSec.toStringAsFixed(1)}s'})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: () => setState(() => _selectedEffectId = 'none'),
                child: const Text('Clear', style: TextStyle(color: Colors.amber, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _effectCategories.map((c) {
                final sel = _effectCategory == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      c,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.black : Colors.white70,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.amber,
                    backgroundColor: const Color(0xFF1F232E),
                    onSelected: (_) => setState(() => _effectCategory = c),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final eff = items[i];
                final sel = _selectedEffectId == eff.id;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedEffectId = eff.id;
                    _effectIntensity = eff.defaultStrength == 0 ? 0.85 : eff.defaultStrength;
                    _effectStartMs = _cursorMs;
                  }),
                  child: Container(
                    width: 84,
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? eff.color.withValues(alpha: 0.24) : const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: sel ? eff.color : Colors.white12, width: sel ? 1.8 : 1.0),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(eff.icon, color: eff.color, size: 17),
                        const SizedBox(height: 2),
                        Text(
                          eff.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Length: ', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                ...durationOptions.map((d) {
                  final sel = (_effectDurationSec - d.$1).abs() < 0.1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: ChoiceChip(
                      label: Text(
                        d.$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.black : Colors.white70,
                        ),
                      ),
                      selected: sel,
                      selectedColor: Colors.purpleAccent,
                      backgroundColor: const Color(0xFF1F232E),
                      onSelected: (_) => setState(() {
                        _effectDurationSec = d.$1;
                        _effectStartMs = _cursorMs;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          Row(
            children: [
              const Text('Strength', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
              Expanded(
                child: Slider(
                  value: _effectIntensity.clamp(0.1, 1.5).toDouble(),
                  min: 0.1,
                  max: 1.5,
                  activeColor: Colors.purpleAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) => setState(() => _effectIntensity = v),
                ),
              ),
              Text(
                '${(_effectIntensity * 100).round()}%',
                style: const TextStyle(color: Colors.purpleAccent, fontSize: 10.5),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Filter') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_vintage, color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Filter: ${_filters[_selectedFilterIndex].name}',
                  style: const TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (ctx, i) {
                final f = _filters[i];
                final sel = _selectedFilterIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(f.name, style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    selectedColor: Colors.pinkAccent,
                    backgroundColor: const Color(0xFF1F232E),
                    onSelected: (_) => setState(() => _selectedFilterIndex = i),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              const Text('Brightness', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
              Expanded(
                child: Slider(
                  value: _brightnessOffset.clamp(-50.0, 50.0),
                  min: -50.0,
                  max: 50.0,
                  activeColor: Colors.pinkAccent,
                  onChanged: (v) => setState(() => _brightnessOffset = v),
                ),
              ),
              Text('${_brightnessOffset.round()}', style: const TextStyle(color: Colors.pinkAccent, fontSize: 10.5)),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Sticker') {
      final matching = _stickersList.where((s) {
        final matchCat = _stickerCategory == 'Trending' || s.category == _stickerCategory;
        final q = _stickerSearchQuery.trim().toLowerCase();
        final matchQ = q.isEmpty || s.label.toLowerCase().contains(q) || s.category.toLowerCase().contains(q);
        return matchCat && matchQ;
      }).toList();

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_emotions_outlined, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Sticker & GIF Studio',
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 22)),
                onPressed: _pickCustomStickerFromGallery,
                child: const Text('+ Gallery', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              if (_selectedStickerId != null)
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 22)),
                  onPressed: () {
                    final id = _selectedStickerId!;
                    setState(() {
                      _addedStickers.remove(id);
                      _selectedStickerId = null;
                    });
                  },
                  child: const Text('Del', style: TextStyle(color: Colors.redAccent, fontSize: 11)),
                ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: matching.length,
              itemBuilder: (ctx, i) {
                final st = matching[i];
                return GestureDetector(
                  onTap: () => setState(() {
                    _addedStickers.add(st.id);
                    _stickerOffsets.putIfAbsent(st.id, () => Offset.zero);
                    _stickerScales.putIfAbsent(st.id, () => 1.0);
                    _selectedStickerId = st.id;
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1015),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(st.icon, color: st.color, size: 16),
                        const SizedBox(width: 4),
                        Text(st.label, style: const TextStyle(color: Colors.white, fontSize: 10.5)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Text') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.text_fields, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Text Overlay',
                  style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              Switch(
                value: _showOverlayText,
                activeThumbColor: Colors.greenAccent,
                onChanged: (v) => setState(() => _showOverlayText = v),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          TextField(
            controller: _textInputController,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Enter text...',
              hintStyle: TextStyle(color: Colors.white38),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() => _showOverlayText = true),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final col in _textColors)
                GestureDetector(
                  onTap: () => setState(() {
                    _selectedTextColor = col;
                    _showOverlayText = true;
                  }),
                  child: Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedTextColor == col ? Colors.amber : Colors.white38,
                        width: _selectedTextColor == col ? 2 : 1,
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              FilterChip(
                label: const Text('Box', style: TextStyle(fontSize: 10.5)),
                selected: _textHasBackground,
                onSelected: (v) => setState(() => _textHasBackground = v),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Cut' || _activeTool == 'Trim' || _activeTool == 'Precut' || _activeTool == 'Split' || _activeTool == 'Delete') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.content_cut, color: Colors.redAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Edit Clip • Cursor ${_formatSec(_cursorMs)}',
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: const Icon(Icons.vertical_split, size: 15, color: Colors.lightBlueAccent),
                label: const Text('Split', style: TextStyle(fontSize: 11)),
                onPressed: _splitAtCursor,
              ),
              ActionChip(
                avatar: const Icon(Icons.content_cut, size: 15, color: Colors.amber),
                label: const Text('Cut 1.5s', style: TextStyle(fontSize: 11)),
                onPressed: () => _cutMiddleSliceAtCursor(sliceMs: 1500.0),
              ),
              ActionChip(
                avatar: const Icon(Icons.first_page, size: 15, color: Colors.greenAccent),
                label: const Text('Trim In', style: TextStyle(fontSize: 11)),
                onPressed: _setTrimInAtCursor,
              ),
              ActionChip(
                avatar: const Icon(Icons.last_page, size: 15, color: Colors.orangeAccent),
                label: const Text('Trim Out', style: TextStyle(fontSize: 11)),
                onPressed: _setTrimOutAtCursor,
              ),
              ActionChip(
                avatar: const Icon(Icons.delete_outline, size: 15, color: Colors.redAccent),
                label: const Text('Delete Clip', style: TextStyle(fontSize: 11)),
                onPressed: _deleteSelectedSegment,
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Volume' || _activeTool == 'Voice Effect') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volume_up, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Volume: ${_volumePercent.round()}% • Voice: ${_voicePresets[_selectedVoiceIndex].name}',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
              const Text('Vol', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _volumePercent.clamp(0.0, 150.0),
                  min: 0.0,
                  max: 150.0,
                  activeColor: Colors.greenAccent,
                  onChanged: (v) async {
                    setState(() => _volumePercent = v);
                    await _applyAudioSettingsToPlayer();
                  },
                ),
              ),
              TextButton(
                onPressed: () async {
                  if (_currentSegment != null) {
                    setState(() => _currentSegment!.isMuted = !_currentSegment!.isMuted);
                    await _applyAudioSettingsToPlayer();
                  }
                },
                child: Text(
                  _isCurrentClipMuted ? 'Unmute' : 'Mute',
                  style: const TextStyle(color: Colors.amber, fontSize: 11),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _voicePresets.length,
              itemBuilder: (ctx, i) {
                final vp = _voicePresets[i];
                final sel = _selectedVoiceIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(vp.name, style: const TextStyle(fontSize: 10.5)),
                    selected: sel,
                    selectedColor: vp.color,
                    onSelected: (_) async {
                      setState(() => _selectedVoiceIndex = i);
                      await _applyAudioSettingsToPlayer();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Background') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wallpaper, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Background',
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _pickCustomBackgroundFromGallery,
                child: const Text('+ Photo BG', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _backgrounds.length,
              itemBuilder: (ctx, i) {
                final bg = _backgrounds[i];
                final sel = !_useCustomBgImage && _selectedBgIndex == i;
                return GestureDetector(
                  onTap: () => setState(() {
                    _useCustomBgImage = false;
                    _selectedBgIndex = i;
                  }),
                  child: Container(
                    width: 54,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: bg.colors),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: sel ? Colors.amber : Colors.white24,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      bg.name,
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Speed') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.speed, color: Colors.orangeAccent, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Speed: ${_playbackSpeed.toStringAsFixed(2)}x',
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
              for (final sp in [0.5, 0.75, 1.0, 1.25, 1.5, 2.0])
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: ChoiceChip(
                    label: Text('${sp}x', style: const TextStyle(fontSize: 10.5)),
                    selected: (_playbackSpeed - sp).abs() < 0.05,
                    selectedColor: Colors.orangeAccent,
                    onSelected: (_) async {
                      setState(() => _playbackSpeed = sp);
                      await _applyAudioSettingsToPlayer();
                    },
                  ),
                ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'PIP') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.picture_in_picture_alt, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'PIP Overlay',
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              if (_pipMediaFile != null)
                TextButton(
                  onPressed: _clearPip,
                  child: const Text('Clear', style: TextStyle(color: Colors.redAccent, fontSize: 11)),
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
              ActionChip(
                avatar: const Icon(Icons.image, size: 15, color: Colors.cyanAccent),
                label: const Text('Add Photo PIP', style: TextStyle(fontSize: 11)),
                onPressed: _pickPipImage,
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.videocam, size: 15, color: Colors.amber),
                label: const Text('Add Video PIP', style: TextStyle(fontSize: 11)),
                onPressed: _pickPipVideo,
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Animation') {
      final items = _animPresets.where((a) => a.category == _animTab).toList();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.animation, color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Animation',
                  style: TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
              for (final t in ['In', 'Out', 'Combo', 'Loop'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(t, style: const TextStyle(fontSize: 10.5)),
                    selected: _animTab == t,
                    selectedColor: Colors.pinkAccent,
                    onSelected: (_) => setState(() => _animTab = t),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final ap = items[i];
                final sel = (_animTab == 'In' && _selectedInAnim == ap.id) ||
                    (_animTab == 'Out' && _selectedOutAnim == ap.id) ||
                    (_animTab == 'Combo' && _selectedComboAnim == ap.id) ||
                    (_animTab == 'Loop' && _selectedLoopAnim == ap.id);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(ap.name, style: const TextStyle(fontSize: 10.5)),
                    selected: sel,
                    selectedColor: Colors.pinkAccent,
                    onSelected: (_) => setState(() {
                      if (_animTab == 'In') _selectedInAnim = ap.id;
                      if (_animTab == 'Out') _selectedOutAnim = ap.id;
                      if (_animTab == 'Combo') _selectedComboAnim = ap.id;
                      if (_animTab == 'Loop') _selectedLoopAnim = ap.id;
                    }),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Crop' || _activeTool == 'Rotate') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.crop, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Crop & Rotate',
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
          Wrap(
            spacing: 6,
            children: [
              ActionChip(label: const Text('Rotate 90°', style: TextStyle(fontSize: 11)), onPressed: _rotate90Right),
              ActionChip(label: const Text('Flip H', style: TextStyle(fontSize: 11)), onPressed: _toggleFlipHorizontal),
              ActionChip(label: const Text('Flip V', style: TextStyle(fontSize: 11)), onPressed: _toggleFlipVertical),
              ActionChip(
                label: const Text('Reset', style: TextStyle(fontSize: 11)),
                onPressed: () => setState(() {
                  _cropZoomScale = 1.0;
                  _quarterTurns = 0;
                  _flipHorizontal = false;
                  _flipVertical = false;
                }),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Zoom', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Expanded(
                child: Slider(
                  value: _cropZoomScale.clamp(0.7, 2.0),
                  min: 0.7,
                  max: 2.0,
                  activeColor: Colors.cyanAccent,
                  onChanged: (v) => setState(() => _cropZoomScale = v),
                ),
              ),
            ],
          ),
        ],
      );
    } else if (_activeTool == 'Duplicate' || _activeTool == 'Freeze' || _activeTool == 'Capture') {
      content = Row(
        children: [
          ActionChip(
            avatar: const Icon(Icons.copy_all, size: 15, color: Colors.lightBlueAccent),
            label: const Text('Duplicate', style: TextStyle(fontSize: 11)),
            onPressed: _duplicateCurrentClip,
          ),
          const SizedBox(width: 6),
          ActionChip(
            avatar: const Icon(Icons.ac_unit, size: 15, color: Colors.purpleAccent),
            label: const Text('Freeze 2s', style: TextStyle(fontSize: 11)),
            onPressed: _createFreezeAtCursor,
          ),
          const SizedBox(width: 6),
          ActionChip(
            avatar: const Icon(Icons.camera, size: 15, color: Colors.tealAccent),
            label: const Text('Capture', style: TextStyle(fontSize: 11)),
            onPressed: () => _captureCanvasFrame(saveToGallery: true),
          ),
          const Spacer(),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      );
    } else if (_activeTool == 'Thumbnail') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.add_photo_alternate, color: Colors.orangeAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Thumbnail Maker',
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _pickThumbnailPhotoFromGallery,
                child: const Text('Photo', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
              ),
              TextButton(
                onPressed: _saveThumbnailImage,
                child: const Text('Save', style: TextStyle(color: Colors.amber, fontSize: 11)),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showToolDrawer = false),
                icon: const Icon(Icons.close, color: Colors.white54, size: 16),
              ),
            ],
          ),
          TextField(
            controller: _thumbnailTitleController,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Thumbnail title...',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {
              _thumbnailModeActive = true;
              _showThumbnailBanner = true;
            }),
          ),
        ],
      );
    } else if (_activeTool == 'Magic Director') {
      final plan = _buildMagicDirectorPlan();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Magic Director',
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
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
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: plan.length,
              itemBuilder: (ctx, i) {
                final item = plan[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(item.icon, size: 15, color: item.color),
                    label: Text(item.title, style: const TextStyle(fontSize: 10.5)),
                    onPressed: () => _applyDirectorRecommendation(item),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Mistake Doctor') {
      final issues = _buildMistakeDoctorList();
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.healing, color: Colors.cyanAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Mistake Doctor',
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: issues.length,
              itemBuilder: (ctx, i) {
                final iss = issues[i];
                final fixed = _fixedIssueIds.contains(iss.id);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(fixed ? Icons.check_circle : iss.icon, size: 15, color: fixed ? Colors.greenAccent : iss.color),
                    label: Text(fixed ? '${iss.fixLabel} ✓' : iss.fixLabel, style: const TextStyle(fontSize: 10.5)),
                    onPressed: () => _fixMistakeWithOneTap(iss),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else if (_activeTool == 'Story Maker') {
      content = Row(
        children: [
          const Icon(Icons.auto_stories, color: Colors.greenAccent, size: 16),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Story Maker • Auto Story Order',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          ActionChip(
            label: const Text('Arrange Clips', style: TextStyle(fontSize: 11)),
            onPressed: _arrangeStoryClipsInOrder,
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _showToolDrawer = false),
            icon: const Icon(Icons.close, color: Colors.white54, size: 16),
          ),
        ],
      );
    } else if (_activeTool == 'Emotion Sound') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mood, color: Colors.pinkAccent, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Emotion Sound FX',
                  style: TextStyle(color: Colors.pinkAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
          SizedBox(
            height: 42,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _emotionSoundOptions.length,
              itemBuilder: (ctx, i) {
                final opt = _emotionSoundOptions[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(opt.icon, size: 15, color: opt.color),
                    label: Text(opt.emotionLabel, style: const TextStyle(fontSize: 10.5)),
                    onPressed: () => _applyEmotionSoundOption(opt),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF14161D),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: content,
    );
  }

  Widget _buildTimelineStrip() {
    final totalMs = _totalTimelineMs;
    final clampedCursor = _cursorMs.clamp(0.0, totalMs > 0 ? totalMs : 0.0).toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF101218),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                '${_formatClock(clampedCursor)} / ${_formatClock(totalMs)}',
                style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (_selectedAudioLabel != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '♪ $_selectedAudioLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.cyanAccent, fontSize: 10.5),
                  ),
                ),
              InkWell(
                onTap: _addVideoClip,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 14, color: Colors.black),
                      SizedBox(width: 2),
                      Text('Clip', style: TextStyle(color: Colors.black, fontSize: 10.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_segments.isNotEmpty) ...[
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _segments.length,
                itemBuilder: (ctx, i) {
                  final seg = _segments[i];
                  final sel = i == _selectedSegmentIndex;
                  return GestureDetector(
                    onTap: () => _selectSegmentAtIndex(i),
                    child: Container(
                      width: (seg.durationMs / 1000.0 * 24.0).clamp(64.0, 180.0),
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: sel ? Colors.amber.withValues(alpha: 0.22) : const Color(0xFF1C202B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? Colors.amber : Colors.white12,
                          width: sel ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            seg.isFreeze ? 'Freeze ${i + 1}' : 'Clip ${i + 1}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _formatSec(seg.durationMs),
                            style: const TextStyle(color: Colors.white54, fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Slider(
              value: clampedCursor,
              min: 0.0,
              max: totalMs > 0 ? totalMs : 1.0,
              activeColor: Colors.amber,
              inactiveColor: Colors.white24,
              onChangeStart: (_) => _isDraggingTimeline = true,
              onChanged: (v) => _previewCursorDuringDrag(v),
              onChangeEnd: (v) async {
                _isDraggingTimeline = false;
                await _commitSeekToCursor(v, selectSegment: true);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomToolsBar() {
    return Container(
      height: 62,
      decoration: const BoxDecoration(
        color: Color(0xFF0E1015),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        itemCount: _bottomTools.length,
        itemBuilder: (ctx, i) {
          final tool = _bottomTools[i];
          final active = _showToolDrawer && _activeTool == tool.id;
          final color = tool.accentColor ?? Colors.white70;
          return GestureDetector(
            onTap: () => setState(() {
              if (_activeTool == tool.id && _showToolDrawer) {
                _showToolDrawer = false;
              } else {
                _activeTool = tool.id;
                _showToolDrawer = true;
              }
            }),
            child: Container(
              width: 64,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
              decoration: BoxDecoration(
                color: active ? color.withValues(alpha: 0.18) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: active ? Border.all(color: color, width: 1.2) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(tool.icon, size: 20, color: active ? color : Colors.white70),
                  const SizedBox(height: 3),
                  Text(
                    tool.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: active ? Colors.white : Colors.white60,
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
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

  Widget _buildVideoEditorView() {
    final isPlaying = _controller?.value.isPlaying ?? false;
    final activeEff = _effectsList.firstWhere(
      (e) => e.id == _selectedEffectId,
      orElse: () => _effectsList.first,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: const Text(
          'ZapCut Studio',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          DropdownButton<String>(
            value: _selectedExportRes,
            dropdownColor: const Color(0xFF1C202B),
            underline: const SizedBox.shrink(),
            style: const TextStyle(color: Colors.amber, fontSize: 11.5, fontWeight: FontWeight.bold),
            items: const [
              DropdownMenuItem(value: '720p', child: Text('720p')),
              DropdownMenuItem(value: '1080p', child: Text('1080p')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedExportRes = v);
            },
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: _isSaving ? null : _exportVideo,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber),
                  )
                : const Text(
                    'Export',
                    style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isSaving && _exportStatusText.isNotEmpty)
            Container(
              width: double.infinity,
              color: Colors.amber.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                '$_exportStatusText • Est: ${_estimateExportSizeMb()}',
                style: const TextStyle(color: Colors.amber, fontSize: 11),
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: _buildPreviewCanvas(),
                ),
                Positioned(
                  top: 16,
                  left: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Effects: ${activeEff.name} • ${_formatSec(_cursorMs)}',
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                if (_lastCapturedBytes != null)
                  Positioned(
                    top: 16,
                    right: 18,
                    child: GestureDetector(
                      onTap: () => setState(() => _lastCapturedBytes = null),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber, width: 1.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(_lastCapturedBytes!, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 14,
                  right: 18,
                  child: FloatingActionButton.small(
                    backgroundColor: Colors.amber,
                    onPressed: () async {
                      if (_controller == null || !_controller!.value.isInitialized) {
                        await _addVideoClip();
                        return;
                      }
                      if (_controller!.value.isPlaying) {
                        await _controller!.pause();
                        await _audioPlayer.pause();
                      } else {
                        await _applyAudioSettingsToPlayer();
                        await _controller!.play();
                        if (_attachedAudioFile != null && _attachedAudioFile!.existsSync()) {
                          await _audioPlayer.resume();
                        }
                      }
                      setState(() {});
                    },
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildToolDrawer(),
          _buildTimelineStrip(),
          _buildBottomToolsBar(),
        ],
      ),
    );
  }

  Widget _buildPhotoEditorView() {
    final ratioOpt = _allRatios[_photoRatioIndex.clamp(0, _allRatios.length - 1)];
    final filterPreset = _filters[_photoFilterIndex.clamp(0, _filters.length - 1)];
    final blendPreset = _blendModesList[_photoBlendIndex.clamp(0, _blendModesList.length - 1)];

    Widget img = _photoFile != null && _photoFile!.existsSync()
        ? Image.file(_photoFile!, fit: BoxFit.contain)
        : const Center(child: Text('No photo selected', style: TextStyle(color: Colors.white54)));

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

    if (filterPreset.matrix != null) {
      img = ColorFiltered(
        colorFilter: ColorFilter.matrix(filterPreset.matrix!),
        child: img,
      );
    }

    img = Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(_photoFlipH ? -1.0 : 1.0, 1.0),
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
        title: const Text('Photo Editor', style: TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _isSavingPhoto ? null : _saveEditedPhoto,
            child: _isSavingPhoto
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber))
                : const Text('Save', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: ratioOpt.ratio,
                child: RepaintBoundary(
                  key: _photoBoundaryKey,
                  child: Container(
                    padding: EdgeInsets.all(_photoFrameBorder),
                    color: Colors.black,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        img,
                        if (blendPreset.tint != Colors.transparent)
                          IgnorePointer(child: Container(color: blendPreset.tint)),
                        if (_photoShowText)
                          Positioned(
                            left: 80 + _photoTextOffset.dx,
                            top: 80 + _photoTextOffset.dy,
                            child: GestureDetector(
                              onPanUpdate: (d) => setState(() => _photoTextOffset += d.delta),
                              child: Text(
                                _textInputController.text,
                                style: TextStyle(
                                  color: _photoTextColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFF14161D),
            child: Column(
              children: [
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(_filters[i].name, style: const TextStyle(fontSize: 11)),
                        selected: _photoFilterIndex == i,
                        selectedColor: Colors.amber,
                        onSelected: (_) => setState(() => _photoFilterIndex = i),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Text('Bright', style: TextStyle(color: Colors.white70, fontSize: 11)),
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
                      icon: const Icon(Icons.rotate_90_degrees_cw, color: Colors.white70),
                      onPressed: () => setState(() => _photoQuarterTurns = (_photoQuarterTurns + 1) % 4),
                    ),
                    IconButton(
                      icon: const Icon(Icons.flip, color: Colors.white70),
                      onPressed: () => setState(() => _photoFlipH = !_photoFlipH),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollageView() {
    final ratioOpt = _allRatios[_collageRatioIndex.clamp(0, _allRatios.length - 1)];
    final bgPreset = _backgrounds[_collageBgIndex.clamp(0, _backgrounds.length - 1)];
    final blendPreset = _blendModesList[_collageBlendIndex.clamp(0, _blendModesList.length - 1)];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => setState(() => _mode = _StudioMode.hub),
        ),
        title: Text('Collage (${_collageFiles.length})', style: const TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _isSavingCollage ? null : _saveCollageImage,
            child: _isSavingCollage
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber))
                : const Text('Save', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: ratioOpt.ratio,
                child: RepaintBoundary(
                  key: _collageBoundaryKey,
                  child: Container(
                    padding: EdgeInsets.all(_collageGap),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: bgPreset.colors),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _collageFiles.length <= 1 ? 1 : 2,
                            crossAxisSpacing: _collageGap,
                            mainAxisSpacing: _collageGap,
                          ),
                          itemCount: _collageFiles.length,
                          itemBuilder: (ctx, i) {
                            final sel = i == _selectedCollageSlot;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedCollageSlot = i),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(_collageRadius),
                                  border: Border.all(
                                    color: sel ? Colors.amber : Colors.white24,
                                    width: sel ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(_collageRadius),
                                  child: Image.file(
                                    _collageFiles[i],
                                    fit: _collageSmartFit ? BoxFit.cover : BoxFit.contain,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        if (blendPreset.tint != Colors.transparent)
                          IgnorePointer(child: Container(color: blendPreset.tint)),
                      ],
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
                const SizedBox(width: 8),
                const Text('Gap', style: TextStyle(color: Colors.white70, fontSize: 11)),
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
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.movie_filter, color: Colors.amber),
            SizedBox(width: 8),
            Text(
              'ZapCut',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kya banana chahte hain?',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _HubCard(
              title: 'Video Edit',
              subtitle: 'Cut, Trim, Split, InShot Effects, Audio, Stickers & Export',
              icon: Icons.video_call,
              color: Colors.amber,
              onTap: _addVideoClip,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Photo Edit',
              subtitle: 'Filters, Brightness, Rotate, Flip & Text',
              icon: Icons.photo_library,
              color: Colors.cyanAccent,
              onTap: _pickPhotoForEditor,
            ),
            const SizedBox(height: 12),
            _HubCard(
              title: 'Collage',
              subtitle: 'Multi-photo Grid, Spacing & Backgrounds',
              icon: Icons.grid_view,
              color: Colors.pinkAccent,
              onTap: _pickPhotosForCollage,
            ),
            if (_segments.isNotEmpty) ...[
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => setState(() => _mode = _StudioMode.video),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  'Resume Current Video (${_segments.length} clips)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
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
          color: const Color(0xFF14161D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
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
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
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
