import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import 'edit_alarm_screen.dart';
import 'home_shell.dart';
import 'settings_screen.dart';

class AlarmsScreen extends StatefulWidget {
  const AlarmsScreen({super.key});
  @override
  State<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends State<AlarmsScreen> {
  Timer? _clock;
  DateTime now = DateTime.now();
  bool editing = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final n = DateTime.now();
      if (n.minute != now.minute) setState(() => now = n);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _openEdit(AlarmItem? a) {
    Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => EditAlarmScreen(alarm: a)));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final (time, ampm) = st.fmt(now.hour, now.minute);
    final next = st.nextAlarm;
    String nextText = s.noUpcoming;
    if (next != null) {
      final d = next.nextFire().difference(now);
      nextText = s.nextIn(d.inHours, d.inMinutes % 60);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: kTabBarSpace),
      children: [
        LargeTitle(
          p: p,
          title: s.appName,
          subtitle: now.hour < 12 ? s.goodMorning : s.goodEvening,
          actions: [
            SoftIconButton(icon: CupertinoIcons.add, p: p, label: s.newAlarm, onTap: () => _openEdit(null)),
            SoftIconButton(
                icon: CupertinoIcons.gear,
                p: p,
                label: s.settings,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
          ],
        ),
        // البطاقة الرئيسية: التاريخ والساعة والمنبه الجاي
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(28)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(st.dateLabel(now),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.dark ? p.sub : const Color(0xFF3A3A3C))),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Directionality(textDirection: TextDirection.ltr, child: Text(time, style: clockStyle(64, p.ink))),
                    if (ampm.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(ampm, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.ink)),
                    ],
                  ]),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(CupertinoIcons.bell, size: 15, color: p.accentText),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(nextText,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.accentText)),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            MascotView(size: 96, themeIndex: st.themeIndex),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Expanded(child: Text(s.alarms, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.ink))),
            GestureDetector(
              onTap: () => setState(() => editing = !editing),
              child: Text(editing ? s.done : s.edit,
                  style: TextStyle(fontSize: 17, fontWeight: editing ? FontWeight.w700 : FontWeight.w500, color: p.accentText)),
            ),
          ]),
        ),
        if (st.alarms.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(s.noAlarms, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: p.sub)),
          )
        else
          GroupCard(
            p: p,
            radius: 22,
            shadow: true,
            children: [for (final a in st.alarms) _AlarmRow(a: a, editing: editing, onOpen: () => _openEdit(a))],
          ),
      ],
    );
  }
}

class _AlarmRow extends StatelessWidget {
  final AlarmItem a;
  final bool editing;
  final VoidCallback onOpen;
  const _AlarmRow({required this.a, required this.editing, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final (time, ampm) = st.fmt(a.hour, a.minute);
    final ink = a.enabled ? p.ink : p.offInk;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(children: [
          if (editing) ...[
            GestureDetector(
              onTap: () => st.remove(a),
              child: Semantics(
                button: true,
                label: st.s.deleteAlarm,
                child: const Icon(CupertinoIcons.minus_circle_fill, color: Color(0xFFFF3B30), size: 24),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Directionality(textDirection: TextDirection.ltr, child: Text(time, style: clockStyle(38, ink).copyWith(height: 1.1))),
                if (ampm.isNotEmpty) ...[
                  const SizedBox(width: 5),
                  Text(ampm, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: ink)),
                ],
              ]),
              Text('${a.label} · ${st.daysLabel(a.days)}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.sub)),
            ]),
          ),
          if (editing)
            Icon(st.ar ? CupertinoIcons.chevron_left : CupertinoIcons.chevron_right, size: 16, color: const Color(0xFFC4C4C7))
          else
            AppSwitch(value: a.enabled, p: p, onChanged: (v) => st.toggle(a, v)),
        ]),
      ),
    );
  }
}
