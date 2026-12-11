import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../state/clock_controllers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class TimerScreen extends StatelessWidget {
  final bool stopwatch;
  final ValueChanged<bool> onMode;
  const TimerScreen({super.key, required this.stopwatch, required this.onMode});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final c = ClockScope.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: kTabBarSpace),
      children: [
        LargeTitle(title: stopwatch ? s.stopwatch : s.timer, p: p),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: Segmented<bool>(
              p: p,
              value: stopwatch,
              items: {false: s.timer, true: s.stopwatch},
              onChanged: onMode,
            ),
          ),
        ),
        const SizedBox(height: 34),
        if (stopwatch) _StopwatchView(c: c.stopwatch) else _TimerView(c: c.timer),
      ],
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

class _TimerView extends StatelessWidget {
  final TimerController c;
  const _TimerView({required this.c});

  Future<void> _pickTime(BuildContext context) async {
    final st = AppScope.read(context);
    var picked = c.total;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 300,
        color: st.palette.card,
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CupertinoButton(
              onPressed: () {
                c.setTotal(picked);
                Navigator.pop(ctx);
              },
              child: Text(st.s.done, style: TextStyle(fontFamily: kUiFont, fontWeight: FontWeight.w700, color: st.palette.accentText)),
            ),
          ),
          Expanded(
            child: CupertinoTimerPicker(
              mode: CupertinoTimerPickerMode.hms,
              initialTimerDuration: c.total,
              onTimerDurationChanged: (d) => picked = d,
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final left = c.left;
        final h = left.inHours;
        final text = h > 0
            ? '$h:${_two(left.inMinutes % 60)}:${_two(left.inSeconds % 60)}'
            : '${_two(left.inMinutes)}:${_two(left.inSeconds % 60)}';
        final presets = [1, 5, 10, 25];
        return Column(children: [
          GestureDetector(
            onTap: c.running ? null : () => _pickTime(context),
            child: SizedBox(
              width: 284,
              height: 284,
              child: Stack(alignment: Alignment.center, children: [
                CustomPaint(size: const Size(284, 284), painter: _Ring(progress: c.started ? c.progress : 1, track: p.tint, color: p.accent)),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text(text, style: clockStyle(h > 0 ? 54 : 68, p.ink))),
                  Text(c.started ? s.ofMinutes(c.total.inMinutes) : s.setTime,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.sub)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 30),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final m in presets)
              GestureDetector(
                onTap: () => c.setTotal(Duration(minutes: m)),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.total == Duration(minutes: m) ? p.accent : p.tint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(s.presetMin(m),
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: c.total == Duration(minutes: m) ? p.onAccent : p.accentText)),
                ),
              ),
          ]),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              SizedBox(
                width: 110,
                child: PrimaryButton(
                  text: c.running ? '+١' : (c.started ? s.reset : s.cancel),
                  bg: p.fill,
                  fg: p.ink,
                  onTap: c.running ? c.addMinute : () => c.reset(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  text: c.running ? s.pause : (c.started ? s.resume : s.start),
                  bg: p.accent,
                  fg: p.onAccent,
                  onTap: () => c.running ? c.pause() : c.start(title: s.timerDone, stopLabel: s.dismiss),
                ),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

class _StopwatchView extends StatelessWidget {
  final StopwatchController c;
  const _StopwatchView({required this.c});

  String _fmt(Duration d) => '${_two(d.inMinutes)}:${_two(d.inSeconds % 60)}.${_two((d.inMilliseconds % 1000) ~/ 10)}';

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final secFrac = (c.elapsed.inMilliseconds % 60000) / 60000;
        return Column(children: [
          SizedBox(
            width: 284,
            height: 284,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(size: const Size(284, 284), painter: _Ring(progress: secFrac, track: p.tint, color: p.accent)),
              Directionality(textDirection: TextDirection.ltr, child: Text(_fmt(c.elapsed), style: clockStyle(46, p.ink))),
            ]),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              SizedBox(
                width: 110,
                child: PrimaryButton(
                  text: c.running ? s.lap : s.reset,
                  bg: p.fill,
                  fg: p.ink,
                  onTap: c.running ? c.lap : c.reset,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  text: c.running ? s.pause : (c.elapsed == Duration.zero ? s.start : s.resume),
                  bg: p.accent,
                  fg: p.onAccent,
                  onTap: c.running ? c.pause : c.start,
                ),
              ),
            ]),
          ),
          if (c.laps.isNotEmpty) ...[
            const SizedBox(height: 18),
            GroupCard(p: p, shadow: true, radius: 22, children: [
              for (var i = 0; i < c.laps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text(s.lapN(c.laps.length - i), style: TextStyle(fontSize: 16, color: p.sub))),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _fmt(i == c.laps.length - 1 ? c.laps[i] : c.laps[i] - c.laps[i + 1]),
                        style: clockStyle(22, p.ink),
                      ),
                    ),
                  ]),
                ),
            ]),
          ],
        ]);
      },
    );
  }
}

class _Ring extends CustomPainter {
  final double progress;
  final Color track, color;
  _Ring({required this.progress, required this.track, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 12;
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawCircle(c, r, base);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -pi / 2, 2 * pi * progress.clamp(0, 1), false, arc);
  }

  @override
  bool shouldRepaint(_Ring o) => o.progress != progress || o.color != color || o.track != track;
}
