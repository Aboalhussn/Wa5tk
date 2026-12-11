import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'alarms_screen.dart';
import 'timer_screen.dart';
import 'world_clock_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final Widget page = switch (tab) {
      0 => const AlarmsScreen(),
      1 || 2 => TimerScreen(stopwatch: tab == 2, onMode: (sw) => setState(() => tab = sw ? 2 : 1)),
      _ => const WorldClockScreen(),
    };
    final items = [
      (CupertinoIcons.alarm, s.tabAlarm),
      (CupertinoIcons.hourglass, s.tabTimer),
      (CupertinoIcons.stopwatch, s.tabStopwatch),
      (CupertinoIcons.globe, s.tabWorld),
    ];
    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        extendBody: true,
        body: SafeArea(bottom: false, child: page),
        bottomNavigationBar: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: p.dark ? const Color(0xE01C1C1E) : const Color(0xE0FFFFFF),
                border: Border(top: BorderSide(color: p.dark ? const Color(0x1FFFFFFF) : const Color(0x1F000000), width: 0.5)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: i == tab,
                            button: true,
                            label: items[i].$2,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => tab = i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(items[i].$1, size: 25, color: i == tab ? p.accentText : const Color(0xFF8E8E93)),
                                  const SizedBox(height: 2),
                                  ExcludeSemantics(
                                    child: Text(items[i].$2,
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: i == tab ? p.accentText : const Color(0xFF8E8E93))),
                                  ),
                                ],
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
      ),
    );
  }
}

/// مسافة تحت المحتوى حتى ما يختفي ورا الشريط السفلي
const double kTabBarSpace = 110;

/// عنوان كبير بأسلوب آبل
class LargeTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Palette p;
  const LargeTitle({super.key, required this.title, required this.p, this.subtitle, this.actions = const []});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.sub)),
                Text(title, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.15, color: p.ink)),
              ]),
            ),
            for (final a in actions) ...[const SizedBox(width: 10), a],
          ],
        ),
      );
}
