import 'dart:async';
import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../services/alarm_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';

enum _Stage { ringing, math, shake, done }

class RingingScreen extends StatefulWidget {
  final AlarmSettings settings;
  const RingingScreen({super.key, required this.settings});
  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen> {
  _Stage stage = _Stage.ringing;
  late final int x, y;
  String answer = '';
  bool wrong = false;
  int shakes = 0;
  static const shakesNeeded = 20;
  StreamSubscription<UserAccelerometerEvent>? _acc;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    final r = Random();
    x = 3 + r.nextInt(7);
    y = 3 + r.nextInt(7);
  }

  @override
  void dispose() {
    _acc?.cancel();
    super.dispose();
  }

  bool get isTimer => widget.settings.id == AlarmService.timerId;

  Future<void> _stop() async {
    final st = AppScope.read(context);
    setState(() => stage = _Stage.done);
    if (isTimer) {
      await AlarmService.stop(AlarmService.timerId);
    } else {
      await st.afterRing(widget.settings.id);
    }
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) Navigator.of(context).pop();
  }

  void _onDismiss(AlarmItem? a) {
    final ch = isTimer ? Challenge.none : (a?.challenge ?? Challenge.math);
    switch (ch) {
      case Challenge.none:
        _stop();
      case Challenge.math:
        setState(() => stage = _Stage.math);
      case Challenge.shake:
        setState(() => stage = _Stage.shake);
        _acc = userAccelerometerEventStream().listen((e) {
          final g = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
          final now = DateTime.now();
          if (g > 14 && now.difference(_lastShake).inMilliseconds > 250) {
            _lastShake = now;
            setState(() => shakes++);
            if (shakes >= shakesNeeded) {
              _acc?.cancel();
              _stop();
            }
          }
        });
    }
  }

  void _key(String k) {
    setState(() {
      wrong = false;
      if (k == '⌫') {
        if (answer.isNotEmpty) answer = answer.substring(0, answer.length - 1);
      } else if (k == '✓') {
        if (int.tryParse(answer) == x * y) {
          _stop();
        } else {
          wrong = true;
          answer = '';
        }
      } else if (answer.length < 3) {
        answer += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final a = isTimer ? null : st.byId(widget.settings.id);
    final now = DateTime.now();
    final (time, ampm) = st.fmt(widget.settings.dateTime.hour, widget.settings.dateTime.minute);
    final title = isTimer ? s.timerDone : (a?.label ?? widget.settings.notificationSettings.title);
    final fg = p.onAccent;

    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: stage == _Stage.done,
        child: Scaffold(
          backgroundColor: p.accent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(children: [
                // الساعة فوك
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(CupertinoIcons.bell_fill, size: 16, color: fg.withValues(alpha: 0.9)),
                  const SizedBox(width: 6),
                  Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: fg.withValues(alpha: 0.9))),
                ]),
                FittedBox(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(time, style: clockStyle(stage == _Stage.ringing ? 96 : 64, fg))),
                    if (ampm.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(ampm, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: fg)),
                    ],
                  ]),
                ),
                Text(st.dateLabel(now), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: fg.withValues(alpha: 0.85))),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: switch (stage) {
                      _Stage.ringing => _ringingBody(p, s, a, fg),
                      _Stage.math => _mathBody(p, s),
                      _Stage.shake => _shakeBody(p, s),
                      _Stage.done => Center(
                          key: const ValueKey('done'),
                          child: Icon(CupertinoIcons.checkmark_circle_fill, size: 96, color: fg),
                        ),
                    },
                  ),
                ),
                if (!isTimer && stage != _Stage.done)
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: s.snoozeFor(a?.snoozeMinutes ?? 5),
                      bg: Colors.white.withValues(alpha: 0.24),
                      fg: fg,
                      height: 56,
                      onTap: () async {
                        await st.snooze(widget.settings.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // الشخصية بالنص، وتحتها زر الإطفاء
  Widget _ringingBody(Palette p, S s, AlarmItem? a, Color fg) => Column(
        key: const ValueKey('ring'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MascotView(size: 240, themeIndex: AppScope.read(context).themeIndex, mode: MascotMode.ring),
          const SizedBox(height: 32),
          SizedBox(
            width: 220,
            child: PrimaryButton(
              text: s.dismiss,
              bg: Colors.white,
              fg: p.dark ? const Color(0xFF111111) : p.accentText,
              height: 60,
              onTap: () => _onDismiss(a),
            ),
          ),
        ],
      );

  Widget _mathBody(Palette p, S s) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0', '✓'];
    return Center(
      key: const ValueKey('math'),
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 40, offset: Offset(0, 20))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(wrong ? s.wrong : s.solveToStop,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: wrong ? const Color(0xFFFF3B30) : const Color(0xFF6C6C70))),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$x × $y =', style: clockStyle(40, const Color(0xFF111111))),
                const SizedBox(width: 12),
                Container(
                  constraints: const BoxConstraints(minWidth: 92),
                  height: 56,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(color: Color.lerp(p.accent, Colors.white, 0.9), borderRadius: BorderRadius.circular(14)),
                  child: Text(answer.isEmpty ? '؟' : answer, style: clockStyle(40, const Color(0xFF111111))),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.0,
                children: [
                  for (final k in keys)
                    TextButton(
                      onPressed: () => _key(k),
                      style: TextButton.styleFrom(
                        backgroundColor: k == '✓' ? p.accent : const Color(0xFFF2F2F7),
                        foregroundColor: k == '✓' ? p.onAccent : const Color(0xFF111111),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(fontFamily: kUiFont, fontSize: 24, fontWeight: FontWeight.w500),
                      ),
                      child: Text(k, semanticsLabel: k == '⌫' ? 'مسح' : (k == '✓' ? 'تأكيد' : k)),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _shakeBody(Palette p, S s) => Center(
        key: const ValueKey('shake'),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(CupertinoIcons.device_phone_portrait, size: 56, color: p.accentText),
            const SizedBox(height: 12),
            Text(s.shakeToStop,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF111111))),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: shakes / shakesNeeded,
                minHeight: 10,
                backgroundColor: const Color(0xFFF2F2F7),
                color: p.accent,
              ),
            ),
            const SizedBox(height: 8),
            Text('$shakes / $shakesNeeded', style: clockStyle(28, const Color(0xFF111111))),
          ]),
        ),
      );
}
