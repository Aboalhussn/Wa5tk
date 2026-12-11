import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum MascotMode { idle, ring }

/// شخصية الساعة: صور متتالية مرسومة من المجسّم الـ 3D، بلون الثيم
class MascotView extends StatefulWidget {
  final double size;
  final MascotMode mode;
  final int themeIndex;
  const MascotView({super.key, required this.size, required this.themeIndex, this.mode = MascotMode.idle});

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _duration)..repeat();
  bool _cached = false;

  Duration get _duration => widget.mode == MascotMode.idle ? const Duration(seconds: 2) : const Duration(milliseconds: 500);
  int get _frames => widget.mode == MascotMode.idle ? 24 : 12;
  String get _prefix => 'assets/mascot/${themeColors[widget.themeIndex].id}_${widget.mode.name}_';
  String _path(int i) => '$_prefix${i.toString().padLeft(2, '0')}.webp';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_cached) {
      _cached = true;
      _precache();
    }
  }

  void _precache() {
    for (var i = 0; i < _frames; i++) {
      precacheImage(AssetImage(_path(i)), context);
    }
  }

  @override
  void didUpdateWidget(MascotView old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode || old.themeIndex != widget.themeIndex) {
      _c.duration = _duration;
      _c
        ..reset()
        ..repeat();
      _precache();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final i = reduce ? 0 : (_c.value * _frames).floor().clamp(0, _frames - 1);
            return Image.asset(_path(i), width: widget.size, height: widget.size, gaplessPlayback: true, filterQuality: FilterQuality.medium);
          },
        ),
      ),
    );
  }
}
