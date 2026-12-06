import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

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

class HomeScreen extends StatefulWidget {
  final String? videoPath;
  const HomeScreen({super.key, this.videoPath});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  late final AnimationController _demoTicker;
  Timer? _cursorTimer;

  // Tool drawer state
  String _activeTool = 'Effect';
  bool _showToolDrawer = true;

  // Timeline & playback state
  double _cursorMs = 2600.0;
  double _totalTimelineMs = 15000.0;

  // Animation states
  String _selectedInAnim = 'None';
  String _selectedOutAnim = 'None';
  String _selectedComboAnim = 'None';
  String _selectedLoopAnim = 'None';

  // InShot-style Effect states
  String _effectCategory = 'Basic';
  String _selectedEffectId = 'none';
  double _effectIntensity = 0.85;
  double _effectDurationSec = 2.0; // 1.0s, 2.0s, 3.0s, 99.0 (Full)
  double _effectStartMs = 0.0;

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

  @override
  void initState() {
    super.initState();
    _demoTicker = AnimationController(vsync: this, duration: const Duration(seconds: 12))
      ..repeat();
    _initVideo();
    _startCursorSync();
  }

  Future<void> _initVideo() async {
    if (widget.videoPath != null && widget.videoPath!.isNotEmpty) {
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.videoPath!));
      await ctrl.initialize();
      ctrl.setLooping(true);
      if (mounted) {
        setState(() {
          _controller = ctrl;
          final durMs = ctrl.value.duration.inMilliseconds.toDouble();
          if (durMs > 0) _totalTimelineMs = durMs;
          _cursorMs = ctrl.value.position.inMilliseconds.toDouble();
        });
      }
    }
  }

  void _startCursorSync() {
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      if (_controller != null && _controller!.value.isInitialized) {
        if (_controller!.value.isPlaying) {
          setState(() {
            _cursorMs = _controller!.value.position.inMilliseconds.toDouble();
          });
        }
      } else if (_demoTicker.isAnimating) {
        setState(() {
          _cursorMs = (_demoTicker.value * _totalTimelineMs).clamp(0.0, _totalTimelineMs);
        });
      }
    });
  }

  @override
  void dispose() {
    _cursorTimer?.cancel();
    _demoTicker.dispose();
    _controller?.dispose();
    super.dispose();
  }

  bool get _isPlayingNow {
    if (_controller != null && _controller!.value.isInitialized) {
      return _controller!.value.isPlaying;
    }
    return _demoTicker.isAnimating;
  }

  void _togglePlayPause() {
    if (_controller != null && _controller!.value.isInitialized) {
      setState(() {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      });
    } else {
      setState(() {
        if (_demoTicker.isAnimating) {
          _demoTicker.stop();
        } else {
          _demoTicker.repeat();
        }
      });
    }
  }

  bool get _isEffectActiveNow {
    if (_selectedEffectId == 'none') return false;
    if (_effectDurationSec >= 90.0) return true;
    final endMs = _effectStartMs + (_effectDurationSec * 1000.0);
    return _cursorMs >= _effectStartMs && _cursorMs <= endMs;
  }

  Widget _buildVideoBase() {
    if (_controller != null && _controller!.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller!.value.size.width,
          height: _controller!.value.size.height,
          child: VideoPlayer(_controller!),
        ),
      );
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F2430), Color(0xFF3A2E39), Color(0xFF12141A)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.play_circle_outline, size: 52, color: Colors.white70),
            SizedBox(height: 6),
            Text(
              'ZAPCUT PREVIEW',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            Text(
              'Tap any effect below to test live',
              style: TextStyle(color: Colors.white54, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _applyAnimationTransform(Widget child) {
    final bool isPlaying = _isPlayingNow;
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
    final bool isPlaying = _isPlayingNow;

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
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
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

  Widget _buildToolDrawer() {
    if (!_showToolDrawer) return const SizedBox.shrink();

    if (_activeTool == 'Effect') {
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

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: const BoxDecoration(
          color: Color(0xFF14161D),
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final activeEff = _effectsList.firstWhere(
      (e) => e.id == _selectedEffectId,
      orElse: () => _effectsList.first,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141A),
        elevation: 0,
        title: const Text(
          'Zapcut',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                _activeTool = 'Effect';
                _showToolDrawer = true;
              });
            },
            icon: const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 18),
            label: const Text('Effect', style: TextStyle(color: Colors.purpleAccent, fontSize: 12)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRect(
                    child: _applyAnimationTransform(
                      _applyColorAndAdjust(_buildVideoBase()),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Effects: ${activeEff.name} • ${(_cursorMs / 1000).toStringAsFixed(1)}s',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: FloatingActionButton.small(
                    backgroundColor: Colors.amber,
                    onPressed: _togglePlayPause,
                    child: Icon(
                      _isPlayingNow ? Icons.pause : Icons.play_arrow,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildToolDrawer(),
        ],
      ),
    );
  }
}
