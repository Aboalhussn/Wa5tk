import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'sound_picker_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<T?> _sheet<T>(BuildContext context, String title, List<(T, String)> options) {
    final st = AppScope.read(context);
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: Text(title, style: const TextStyle(fontFamily: kUiFont)),
        actions: [
          for (final o in options)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(c, o.$1),
              child: Text(o.$2, style: const TextStyle(fontFamily: kUiFont)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(c),
          child: Text(st.s.cancel, style: const TextStyle(fontFamily: kUiFont)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final cur = themeColors[st.themeIndex];
    final weekNames = {DateTime.saturday: s.dayShort[0], DateTime.sunday: s.dayShort[1], DateTime.monday: s.dayShort[2]};

    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.grouped,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text('‹ ${s.back}', style: TextStyle(fontSize: 17, color: p.accentText)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(s.settings, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.15, color: p.ink)),
              ),
              // معاينة الثيم
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.themePreview, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.onAccent.withValues(alpha: 0.85))),
                      Text(st.ar ? cur.nameAr : cur.nameEn,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3, color: p.onAccent)),
                    ]),
                  ),
                  Directionality(textDirection: TextDirection.ltr, child: Text(st.fmt(7, 45).$1, style: clockStyle(50, p.onAccent))),
                ]),
              ),
              SectionLabel(s.appColor, p),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < themeColors.length; i++)
                    Semantics(
                      button: true,
                      selected: i == st.themeIndex,
                      label: st.ar ? themeColors[i].nameAr : themeColors[i].nameEn,
                      child: GestureDetector(
                        onTap: () => st.setTheme(i),
                        child: Container(
                          width: 50,
                          height: 50,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: i == st.themeIndex ? themeColors[i].color : Colors.transparent, width: 3),
                          ),
                          child: DecoratedBox(decoration: BoxDecoration(color: themeColors[i].color, shape: BoxShape.circle)),
                        ),
                      ),
                    ),
                ]),
              ),
              SectionLabel(s.general, p),
              GroupCard(p: p, children: [
                GroupRow(p: p, title: s.darkMode, chevron: false, trailing: AppSwitch(value: st.dark, p: p, onChanged: st.setDark)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(children: [
                    Expanded(child: Text(s.language, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink))),
                    SizedBox(
                      width: 160,
                      child: Segmented<String>(p: p, value: st.lang, items: const {'ar': 'عربي', 'en': 'English'}, onChanged: st.setLang),
                    ),
                  ]),
                ),
                GroupRow(
                  p: p,
                  title: s.timeFormat,
                  value: st.use24h ? s.h24 : s.h12,
                  onTap: () async {
                    final v = await _sheet<bool>(context, s.timeFormat, [(false, s.h12), (true, s.h24)]);
                    if (v != null) st.set24h(v);
                  },
                ),
                GroupRow(
                  p: p,
                  title: s.weekStarts,
                  value: weekNames[st.weekStart],
                  onTap: () async {
                    final v = await _sheet<int>(context, s.weekStarts, [for (final e in weekNames.entries) (e.key, e.value)]);
                    if (v != null) st.setWeekStart(v);
                  },
                ),
              ]),
              SectionLabel(s.sounds, p),
              GroupCard(p: p, children: [
                GroupRow(
                  p: p,
                  title: s.defaultSound,
                  value: st.defaultSound.name(st.ar),
                  onTap: () async {
                    final r = await Navigator.of(context)
                        .push<SoundRef>(MaterialPageRoute(builder: (_) => SoundPickerScreen(current: st.defaultSound)));
                    if (r != null) st.setDefaultSound(r);
                  },
                ),
                GroupRow(
                  p: p,
                  title: s.fadeIn,
                  value: s.seconds(st.fadeSeconds),
                  onTap: () async {
                    final v = await _sheet<int>(context, s.fadeIn, [for (final x in [0, 10, 30, 60]) (x, s.seconds(x))]);
                    if (v != null) st.setFade(v);
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
