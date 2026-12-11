import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'sound_picker_screen.dart';

class EditAlarmScreen extends StatefulWidget {
  final AlarmItem? alarm;
  const EditAlarmScreen({super.key, this.alarm});
  @override
  State<EditAlarmScreen> createState() => _EditAlarmScreenState();
}

class _EditAlarmScreenState extends State<EditAlarmScreen> {
  late AlarmItem a;
  late TextEditingController label;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final st = AppScope.read(context);
    final now = DateTime.now().add(const Duration(minutes: 1));
    a = widget.alarm?.copy() ??
        AlarmItem(
          id: st.nextId(),
          hour: now.hour,
          minute: now.minute,
          label: st.s.alarmDefaultName,
          days: {},
          enabled: true,
          sound: st.defaultSound,
        );
    label = TextEditingController(text: a.label);
  }

  @override
  void dispose() {
    label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final st = AppScope.read(context);
    a.label = label.text.trim().isEmpty ? st.s.alarmDefaultName : label.text.trim();
    a.enabled = true;
    await st.upsert(a);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickSnooze() async {
    final st = AppScope.read(context);
    final v = await showCupertinoModalPopup<int>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: Text(st.s.snooze, style: const TextStyle(fontFamily: kUiFont)),
        actions: [
          for (final m in [1, 5, 10, 15, 20])
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(c, m),
              child: Text(st.s.minutes(m), style: const TextStyle(fontFamily: kUiFont)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(c),
          child: Text(st.s.cancel, style: const TextStyle(fontFamily: kUiFont)),
        ),
      ),
    );
    if (v != null) setState(() => a.snoozeMinutes = v);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final order = List.generate(7, (i) => ((st.weekStart - 1 + i) % 7) + 1);

    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.grouped,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(children: [
                  SizedBox(
                    width: 64,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(s.cancel, style: TextStyle(fontSize: 17, color: p.accentText)),
                    ),
                  ),
                  Expanded(
                    child: Text(widget.alarm == null ? s.newAlarm : s.editAlarm,
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.ink)),
                  ),
                  SizedBox(
                    width: 64,
                    child: GestureDetector(
                      onTap: _save,
                      child: Text(s.save,
                          textAlign: TextAlign.end, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.accentText)),
                    ),
                  ),
                ]),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22)),
                child: _TimeWheel(
                  hour: a.hour,
                  minute: a.minute,
                  use24h: st.use24h,
                  p: p,
                  am: s.am,
                  pm: s.pm,
                  onChanged: (h, m) {
                    a.hour = h;
                    a.minute = m;
                  },
                ),
              ),
              SectionLabel(s.repeat, p),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (final d in order)
                    Semantics(
                      button: true,
                      selected: a.days.contains(d),
                      label: s.dayShort[(d % 7 + 1) % 7],
                      child: GestureDetector(
                        onTap: () => setState(() => a.days.contains(d) ? a.days.remove(d) : a.days.add(d)),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: a.days.contains(d) ? p.accent : p.fill, shape: BoxShape.circle),
                          child: ExcludeSemantics(
                            child: Text(s.dayLetters[(d % 7 + 1) % 7],
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: a.days.contains(d) ? p.onAccent : (p.dark ? Colors.white : const Color(0xFF3A3A3C)))),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 18),
              GroupCard(p: p, children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Text(s.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: label,
                        textAlign: TextAlign.end,
                        style: TextStyle(fontSize: 17, color: p.sub),
                        decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ),
                  ]),
                ),
                GroupRow(
                  p: p,
                  title: s.sound,
                  value: a.sound.name(st.ar),
                  onTap: () async {
                    final r = await Navigator.of(context)
                        .push<SoundRef>(MaterialPageRoute(builder: (_) => SoundPickerScreen(current: a.sound)));
                    if (r != null) setState(() => a.sound = r);
                  },
                ),
                GroupRow(p: p, title: s.snooze, value: s.minutes(a.snoozeMinutes), onTap: _pickSnooze),
                GroupRow(
                  p: p,
                  title: s.vibrate,
                  chevron: false,
                  trailing: AppSwitch(value: a.vibrate, p: p, onChanged: (v) => setState(() => a.vibrate = v)),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 6, 32, 0),
                child: Text(s.soundHint, style: TextStyle(fontSize: 13, height: 1.45, color: p.sub)),
              ),
              SectionLabel(s.challenge, p),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Segmented<Challenge>(
                    p: p,
                    value: a.challenge,
                    items: {Challenge.none: s.chNone, Challenge.math: s.chMath, Challenge.shake: s.chShake},
                    onChanged: (v) => setState(() => a.challenge = v),
                  ),
                ),
              ),
              if (widget.alarm != null) ...[
                const SizedBox(height: 28),
                GroupCard(p: p, children: [
                  InkWell(
                    onTap: () async {
                      await st.remove(widget.alarm!);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(s.deleteAlarm,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Color(0xFFFF3B30))),
                      ),
                    ),
                  ),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// عجلة اختيار الوقت بخط الساعة الكارتوني
class _TimeWheel extends StatefulWidget {
  final int hour, minute;
  final bool use24h;
  final Palette p;
  final String am, pm;
  final void Function(int h, int m) onChanged;
  const _TimeWheel({
    required this.hour,
    required this.minute,
    required this.use24h,
    required this.p,
    required this.am,
    required this.pm,
    required this.onChanged,
  });
  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late int h = widget.hour, m = widget.minute;

  void _emit() => widget.onChanged(h, m);

  Widget _col({required int count, required int initial, required String Function(int) text, required ValueChanged<int> onSel, double width = 76, bool loop = true, bool clock = true}) {
    final p = widget.p;
    return SizedBox(
      width: width,
      height: 168,
      child: CupertinoPicker(
        itemExtent: 56,
        looping: loop,
        scrollController: FixedExtentScrollController(initialItem: initial),
        selectionOverlay: const SizedBox.shrink(),
        onSelectedItemChanged: onSel,
        children: [
          for (var i = 0; i < count; i++)
            Center(
              child: Text(text(i),
                  style: clock
                      ? clockStyle(44, p.ink)
                      : TextStyle(fontFamily: kUiFont, fontSize: 22, fontWeight: FontWeight.w700, color: p.ink)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    String two(int n) => n.toString().padLeft(2, '0');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: p.fill, borderRadius: BorderRadius.circular(12)),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (widget.use24h)
            _col(count: 24, initial: h, text: two, onSel: (i) {
              h = i;
              _emit();
            })
          else
            _col(count: 12, initial: (h % 12 == 0 ? 12 : h % 12) - 1, text: (i) => two(i + 1), onSel: (i) {
              final pmNow = h >= 12;
              final hh = (i + 1) % 12;
              h = pmNow ? hh + 12 : hh;
              _emit();
            }),
          Text(':', style: clockStyle(40, p.ink)),
          _col(count: 60, initial: m, text: two, onSel: (i) {
            m = i;
            _emit();
          }),
          if (!widget.use24h)
            _col(
              count: 2,
              initial: h >= 12 ? 1 : 0,
              text: (i) => i == 0 ? widget.am : widget.pm,
              width: 64,
              loop: false,
              clock: false,
              onSel: (i) {
                if (i == 1 && h < 12) h += 12;
                if (i == 0 && h >= 12) h -= 12;
                _emit();
              },
            ),
        ]),
      ]),
    );
  }
}
