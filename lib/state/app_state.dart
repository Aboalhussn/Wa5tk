import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../models/alarm_item.dart';
import '../models/cities.dart';
import '../services/alarm_service.dart';
import '../theme/app_theme.dart';

class AppState extends ChangeNotifier {
  late SharedPreferences _p;

  int themeIndex = 0;
  bool dark = false;
  String lang = 'ar';
  bool use24h = false;
  int weekStart = DateTime.saturday; // 6 = السبت
  SoundRef defaultSound = appSounds.first;
  int fadeSeconds = 30;
  List<AlarmItem> alarms = [];
  List<String> cities = ['Dubai', 'London', 'New York', 'Tokyo'];
  String homeCity = 'Baghdad';

  Palette get palette => Palette(themeColors[themeIndex].color, dark);
  S get s => S(lang);
  bool get ar => lang == 'ar';

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    themeIndex = (_p.getInt('theme') ?? 0).clamp(0, themeColors.length - 1);
    dark = _p.getBool('dark') ?? false;
    lang = _p.getString('lang') ?? 'ar';
    use24h = _p.getBool('24h') ?? false;
    weekStart = _p.getInt('weekStart') ?? DateTime.saturday;
    fadeSeconds = _p.getInt('fade') ?? 30;
    homeCity = _p.getString('home') ?? 'Baghdad';
    final ds = _p.getString('defaultSound');
    if (ds != null) defaultSound = SoundRef.fromJson(jsonDecode(ds) as Map<String, dynamic>);
    final c = _p.getStringList('cities');
    if (c != null) cities = c;
    final raw = _p.getString('alarms');
    if (raw != null) {
      alarms = (jsonDecode(raw) as List).map((e) => AlarmItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } else {
      // منبهات البداية مثل التصميم
      alarms = [
        AlarmItem(id: 1, hour: 6, minute: 30, label: 'الدوام', days: {7, 1, 2, 3, 4}, enabled: true, sound: defaultSound),
        AlarmItem(id: 2, hour: 7, minute: 15, label: 'رياضة', days: {6, 2}, enabled: false, sound: defaultSound),
        AlarmItem(id: 3, hour: 15, minute: 0, label: 'قيلولة', days: {5}, enabled: true, sound: defaultSound, challenge: Challenge.none),
      ];
      await _saveAlarms();
      for (final a in alarms) {
        await _schedule(a);
      }
    }
  }

  // ---------- الإعدادات ----------
  void setTheme(int i) {
    themeIndex = i;
    _p.setInt('theme', i);
    notifyListeners();
  }

  void setDark(bool v) {
    dark = v;
    _p.setBool('dark', v);
    notifyListeners();
  }

  void setLang(String v) {
    lang = v;
    _p.setString('lang', v);
    notifyListeners();
  }

  void set24h(bool v) {
    use24h = v;
    _p.setBool('24h', v);
    notifyListeners();
  }

  void setWeekStart(int d) {
    weekStart = d;
    _p.setInt('weekStart', d);
    notifyListeners();
  }

  void setDefaultSound(SoundRef s) {
    defaultSound = s;
    _p.setString('defaultSound', jsonEncode(s.toJson()));
    notifyListeners();
  }

  Future<void> setFade(int sec) async {
    fadeSeconds = sec;
    await _p.setInt('fade', sec);
    for (final a in alarms) {
      await _schedule(a);
    }
    notifyListeners();
  }

  void setCities(List<String> c) {
    cities = c;
    _p.setStringList('cities', c);
    notifyListeners();
  }

  // ---------- المنبهات ----------
  int nextId() => alarms.isEmpty ? 1 : alarms.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;

  AlarmItem? byId(int id) {
    final base = id >= AlarmService.snoozeOffset && id != AlarmService.timerId ? id - AlarmService.snoozeOffset : id;
    for (final a in alarms) {
      if (a.id == base) return a;
    }
    return null;
  }

  Future<void> upsert(AlarmItem a) async {
    final i = alarms.indexWhere((x) => x.id == a.id);
    if (i >= 0) {
      alarms[i] = a;
    } else {
      alarms.add(a);
    }
    alarms.sort((x, y) => (x.hour * 60 + x.minute).compareTo(y.hour * 60 + y.minute));
    await _saveAlarms();
    await _schedule(a);
    notifyListeners();
  }

  Future<void> toggle(AlarmItem a, bool on) async {
    a.enabled = on;
    await _saveAlarms();
    await _schedule(a);
    notifyListeners();
  }

  Future<void> remove(AlarmItem a) async {
    alarms.removeWhere((x) => x.id == a.id);
    await AlarmService.stop(a.id);
    await AlarmService.stop(a.id + AlarmService.snoozeOffset);
    await _saveAlarms();
    notifyListeners();
  }

  /// بعد ما ينطفى المنبه: إذا يتكرر نحجز الجاي، وإذا مرة وحدة نطفيه
  Future<void> afterRing(int ringingId) async {
    await AlarmService.stop(ringingId);
    final a = byId(ringingId);
    if (a == null) return;
    if (a.days.isEmpty) {
      a.enabled = false;
      await _saveAlarms();
    }
    await _schedule(a);
    notifyListeners();
  }

  Future<void> snooze(int ringingId) async {
    await AlarmService.stop(ringingId);
    final a = byId(ringingId);
    if (a == null) return;
    await AlarmService.snooze(a, fadeSeconds: fadeSeconds.toDouble(), stopLabel: s.dismiss);
    if (a.days.isNotEmpty) await _schedule(a);
  }

  AlarmItem? get nextAlarm {
    AlarmItem? best;
    DateTime? bt;
    for (final a in alarms.where((a) => a.enabled)) {
      final t = a.nextFire();
      if (bt == null || t.isBefore(bt)) {
        bt = t;
        best = a;
      }
    }
    return best;
  }

  Future<void> _schedule(AlarmItem a) =>
      AlarmService.schedule(a, fadeSeconds: fadeSeconds.toDouble(), stopLabel: s.dismiss);

  Future<void> _saveAlarms() => _p.setString('alarms', jsonEncode(alarms.map((a) => a.toJson()).toList()));

  // ---------- تنسيق ----------
  String two(int n) => n.toString().padLeft(2, '0');

  /// يرجع (الوقت، ص/م) حسب صيغة الوقت
  (String, String) fmt(int h, int m) {
    if (use24h) return ('${two(h)}:${two(m)}', '');
    final hh = h % 12 == 0 ? 12 : h % 12;
    return ('${two(hh)}:${two(m)}', h < 12 ? s.am : s.pm);
  }

  String daysLabel(Set<int> days) {
    if (days.isEmpty) return s.once;
    if (days.length == 7) return s.everyday;
    if (days.length == 5 && days.containsAll({7, 1, 2, 3, 4})) return s.weekdays;
    // ترتيب الأيام حسب بداية الأسبوع
    final order = List.generate(7, (i) => ((weekStart - 1 + i) % 7) + 1);
    return order.where(days.contains).map((d) => s.dayShort[(d % 7 + 1) % 7]).join(s.ar ? '، ' : ', ');
  }

  String dateLabel(DateTime d) => '${s.weekdayNames[d.weekday - 1]}، ${d.day} ${s.monthNames[d.month - 1]}';
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
