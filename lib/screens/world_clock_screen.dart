import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/cities.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class WorldClockScreen extends StatefulWidget {
  const WorldClockScreen({super.key});
  @override
  State<WorldClockScreen> createState() => _WorldClockScreenState();
}

class _WorldClockScreenState extends State<WorldClockScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 15), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _add() async {
    final st = AppScope.read(context);
    final p = st.palette;
    final choice = await showModalBottomSheet<City>(
      context: context,
      backgroundColor: p.grouped,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => Directionality(
        textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
        child: SizedBox(
          height: MediaQuery.of(c).size.height * 0.75,
          child: ListView(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(st.s.addCity, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.ink)),
            ),
            GroupCard(p: p, children: [
              for (final city in allCities.where((x) => !st.cities.contains(x.en) && x.en != st.homeCity))
                GroupRow(p: p, title: city.name(st.ar), chevron: false, onTap: () => Navigator.pop(c, city)),
            ]),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
    if (choice != null) st.setCities([...st.cities, choice.en]);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final now = DateTime.now();
    final (lt, lampm) = st.fmt(now.hour, now.minute);
    final localOffset = now.timeZoneOffset;

    return ListView(
      padding: const EdgeInsets.only(bottom: kTabBarSpace),
      children: [
        LargeTitle(
          title: s.worldClock,
          p: p,
          actions: [SoftIconButton(icon: CupertinoIcons.add, p: p, label: s.addCity, onTap: _add)],
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(color: p.tint, borderRadius: BorderRadius.circular(24)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.yourCity, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.accentText)),
                Text(cityByName(st.homeCity).name(st.ar), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.3, color: p.ink)),
              ]),
            ),
            Directionality(textDirection: TextDirection.ltr, child: Text(lt, style: clockStyle(54, p.ink))),
            if (lampm.isNotEmpty) ...[const SizedBox(width: 4), Text(lampm, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink))],
          ]),
        ),
        const SizedBox(height: 18),
        GroupCard(
          p: p,
          radius: 22,
          shadow: true,
          children: [
            for (final name in st.cities) _cityRow(st, p, cityByName(name), now, localOffset),
          ],
        ),
      ],
    );
  }

  Widget _cityRow(AppState st, Palette p, City city, DateTime now, Duration localOffset) {
    final s = st.s;
    final t = tz.TZDateTime.now(tz.getLocation(city.tz));
    final diffH = ((t.timeZoneOffset - localOffset).inMinutes / 60).round();
    final dayDiff = DateTime(t.year, t.month, t.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final dayText = dayDiff == 0 ? s.today : (dayDiff < 0 ? s.yesterday : s.tomorrow);
    final day = t.hour >= 6 && t.hour < 18;
    final (time, ampm) = st.fmt(t.hour, t.minute);
    return Dismissible(
      key: ValueKey(city.en),
      direction: DismissDirection.endToStart,
      background: Container(color: const Color(0xFFFF3B30)),
      onDismissed: (_) => st.setCities(st.cities.where((c) => c != city.en).toList()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: day ? const Color(0xFFFFF4D6) : const Color(0xFFE8E8F0), shape: BoxShape.circle),
            child: Icon(day ? CupertinoIcons.sun_max : CupertinoIcons.moon,
                size: 20, color: day ? const Color(0xFFB76E00) : const Color(0xFF3A3A5C)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(city.name(st.ar), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.3, color: p.ink)),
              Text('$dayText${st.ar ? '، ' : ', '}${s.hoursDiff(diffH)}', style: TextStyle(fontSize: 13, color: p.sub)),
            ]),
          ),
          Directionality(textDirection: TextDirection.ltr, child: Text(time, style: clockStyle(34, p.ink).copyWith(height: 1.1))),
          if (ampm.isNotEmpty) ...[const SizedBox(width: 4), Text(ampm, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink))],
        ]),
      ),
    );
  }
}
