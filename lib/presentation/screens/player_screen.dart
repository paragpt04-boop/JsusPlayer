import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/theme/app_theme.dart';

class PlayerScreen extends StatefulWidget {
  final String streamUrl;
  final String title;
  final String type;
  final Duration? position;

  const PlayerScreen({super.key, required this.streamUrl,
    required this.title, this.type = 'live', this.position});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final Player _player;
  late final VideoController _controller;

  bool _showControls = true;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isBuffering = false;
  double _speed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  // Gesture
  bool _isDragging = false;
  String _dragType = '';
  double _dragValue = 0;
  double _startX = 0, _startY = 0;
  Duration _seekTarget = Duration.zero;
  Timer? _hideTimer;

  final _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _enterFullscreen();
    WakelockPlus.enable();
  }

  void _initPlayer() {
    _player = Player();
    _controller = VideoController(_player);

    _player.stream.buffering.listen((v) { if (mounted) setState(() => _isBuffering = v); });
    _player.stream.position.listen((p) {
      if (mounted) setState(() {
        _position = p;
        if (p > Duration.zero) { _isLoading = false; _hasError = false; }
      });
    });
    _player.stream.duration.listen((d) { if (mounted) setState(() => _duration = d); });
    _player.stream.error.listen((e) {
      if (e.isEmpty || !mounted) return;
      Future.delayed(const Duration(seconds: 6), () {
        if (mounted && _position == Duration.zero) setState(() => _hasError = true);
      });
    });
    _player.stream.completed.listen((done) { if (done && mounted) context.pop(); });

    _player.open(Media(widget.streamUrl));
    if (widget.position != null) _player.seek(widget.position!);
    _startHideTimer();
  }

  void _enterFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  }

  void _exitFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  void _onPanStart(DragStartDetails d) {
    _isDragging = true;
    _startX = d.globalPosition.dx;
    _startY = d.globalPosition.dy;
    _seekTarget = _position;
    final w = MediaQuery.of(context).size.width;
    _dragType = d.globalPosition.dx < w / 2 ? 'brightness' : 'volume';
    _dragValue = 0.5;
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (!_isDragging) return;
    final dx = d.globalPosition.dx - _startX;
    final dy = d.globalPosition.dy - _startY;
    if (dx.abs() > dy.abs() * 1.5) {
      _dragType = 'seek';
      final secs = (dx / 8).clamp(-300.0, 300.0);
      final np = _position + Duration(seconds: secs.toInt());
      _seekTarget = np < Duration.zero ? Duration.zero : (np > _duration ? _duration : np);
      setState(() {});
    } else {
      final delta = -dy / 300;
      setState(() => _dragValue = (_dragValue + delta).clamp(0.0, 1.0));
    }
  }

  void _onPanEnd(DragEndDetails _) {
    if (_dragType == 'seek') _player.seek(_seekTarget);
    _isDragging = false;
    _dragType = '';
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) return '${h.toString().padLeft(2,'0')}:${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}';
    return '${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        onDoubleTapDown: (d) {
          final w = MediaQuery.of(context).size.width;
          if (d.globalPosition.dx < w / 2) _player.seek(_position - const Duration(seconds: 10));
          else _player.seek(_position + const Duration(seconds: 10));
        },
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Stack(children: [
          Center(child: Video(controller: _controller, fill: Colors.black)),

          if (_isLoading || _isBuffering)
            const Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),

          if (_hasError)
            Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text('Error al reproducir', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () { setState(() { _hasError = false; _isLoading = true; }); _player.open(Media(widget.streamUrl)); },
                child: const Text('Reintentar'),
              ),
            ])),

          if (_isDragging)
            Center(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(12)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_dragType == 'seek' ? (_seekTarget > _position ? '⏩' : '⏪') : _dragType == 'volume' ? '🔊' : '☀️',
                  style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 4),
                Text(_dragType == 'seek' ? '${(_seekTarget - _position).inSeconds.abs()}s' : '${(_dragValue * 100).toInt()}%',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              ]),
            )),

          AnimatedOpacity(
            opacity: _showControls ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 250),
            child: Container(
              decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent, Colors.transparent, Colors.black.withOpacity(0.85)],
                stops: const [0, 0.2, 0.7, 1],
              )),
              child: SafeArea(child: Column(children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () { _exitFullscreen(); context.pop(); },
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.title,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis)),
                    PopupMenuButton<double>(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(border: Border.all(color: Colors.white38), borderRadius: BorderRadius.circular(6)),
                        child: Text('${_speed}x', style: const TextStyle(color: Colors.white, fontSize: 13)),
                      ),
                      color: AppColors.bg2,
                      itemBuilder: (_) => _speeds.map((s) => PopupMenuItem(
                        value: s,
                        child: Text('${s}x', style: TextStyle(
                          color: s == _speed ? AppColors.accent : AppColors.textPrimary,
                          fontWeight: s == _speed ? FontWeight.bold : FontWeight.normal,
                        )),
                      )).toList(),
                      onSelected: (s) { setState(() => _speed = s); _player.setRate(s); },
                    ),
                  ]),
                ),
                const Spacer(),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (widget.type != 'live') ...[
                    IconButton(iconSize: 40, icon: const Icon(Icons.replay_10, color: Colors.white),
                      onPressed: () => _player.seek(_position - const Duration(seconds: 10))),
                    const SizedBox(width: 16),
                  ],
                  StreamBuilder(
                    stream: _player.stream.playing,
                    builder: (_, snap) => IconButton(
                      iconSize: 56,
                      icon: Icon(snap.data == true ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.white),
                      onPressed: _player.playOrPause,
                    ),
                  ),
                  if (widget.type != 'live') ...[
                    const SizedBox(width: 16),
                    IconButton(iconSize: 40, icon: const Icon(Icons.forward_10, color: Colors.white),
                      onPressed: () => _player.seek(_position + const Duration(seconds: 10))),
                  ],
                ]),
                const Spacer(),
                if (widget.type != 'live')
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      Text(_fmt(_position), style: const TextStyle(color: Colors.white, fontSize: 12)),
                      Expanded(child: SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          activeTrackColor: AppColors.accent,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.white,
                        ),
                        child: Slider(
                          value: _duration.inSeconds > 0 ? (_position.inSeconds / _duration.inSeconds).clamp(0, 1) : 0,
                          onChanged: (v) => _player.seek(Duration(seconds: (v * _duration.inSeconds).toInt())),
                        ),
                      )),
                      Text(_fmt(_duration), style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ]),
                  ),
                if (widget.type == 'live')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16, right: 16),
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                        child: const Text('● EN VIVO', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ),
                const SizedBox(height: 8),
              ])),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _player.dispose();
    _exitFullscreen();
    WakelockPlus.disable();
    super.dispose();
  }
}
