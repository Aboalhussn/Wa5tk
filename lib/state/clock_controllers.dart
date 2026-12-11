import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/alarm_service.dart';

/// المؤقت: يحجز منبه بوقت النهاية حتى يرن حتى لو التطبيق مسكّر
class TimerController extends ChangeNotifier {
  Duration total = const Duration(minutes: 25);
  Duration _left = const Duration(minutes: 25);
  DateTime? _endAt;
  bool running = false;
  bool started = false;
  Timer? _tick;

  Duration get left {
    if (running && _endAt != null) {
      final d = _endAt!.difference(DateTime.now());
      return d.isNegative ? Duration.zero : d;
    }
    return _left;
  }

  double get progress => total.inMilliseconds == 0 ? 0 : left.inMilliseconds / total.inMilliseconds;

  void setTotal(Duration d) {
    if (running) return;
    total = d;
    _left = d;
    started = false;
    notifyListeners();
  }

  Future<void> start({required String title, required String stopLabel}) async {
    if (left == Duration.zero) _left = total;
    _endAt = DateTime.now().add(_left);
    running = true;
    started = true;
    await AlarmService.scheduleTimer(_endAt!, title: title, stopLabel: stopLabel);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (left == Duration.zero) {
        _finish();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> pause() async {
    _left = left;
    running = false;
    _tick?.cancel();
    await AlarmService.stop(AlarmService.timerId);
    notifyListeners();
  }

  Future<void> reset() async {
    running = false;
    started = false;
    _tick?.cancel();
    _left = total;
    await AlarmService.stop(AlarmService.timerId);
    notifyListeners();
  }

  void addMinute() {
    if (running && _endAt != null) {
      _endAt = _endAt!.add(const Duration(minutes: 1));
      total += const Duration(minutes: 1);
    } else {
      _left += const Duration(minutes: 1);
      total += const Duration(minutes: 1);
    }
    notifyListeners();
  }

  void _finish() {
    running = false;
    _tick?.cancel();
    _left = Duration.zero;
  }

  /// لما يرن منبه المؤقت
  void markRinging() {
    _finish();
    started = false;
    _left = total;
    notifyListeners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }
}

/// ساعة الإيقاف
class StopwatchController extends ChangeNotifier {
  final _sw = Stopwatch();
  final List<Duration> laps = [];
  Timer? _tick;

  bool get running => _sw.isRunning;
  Duration get elapsed => _sw.elapsed;

  void start() {
    _sw.start();
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 30), (_) => notifyListeners());
    notifyListeners();
  }

  void pause() {
    _sw.stop();
    _tick?.cancel();
    notifyListeners();
  }

  void lap() {
    laps.insert(0, _sw.elapsed);
    notifyListeners();
  }

  void reset() {
    _sw
      ..stop()
      ..reset();
    laps.clear();
    _tick?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }
}

class ClockControllers {
  final timer = TimerController();
  final stopwatch = StopwatchController();
  void dispose() {
    timer.dispose();
    stopwatch.dispose();
  }
}

class ClockScope extends InheritedWidget {
  final ClockControllers controllers;
  const ClockScope({super.key, required this.controllers, required super.child});
  static ClockControllers of(BuildContext c) => c.getInheritedWidgetOfExactType<ClockScope>()!.controllers;
  @override
  bool updateShouldNotify(ClockScope old) => false;
}
