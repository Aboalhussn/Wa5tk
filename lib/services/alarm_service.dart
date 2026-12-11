import 'package:alarm/alarm.dart';

import '../models/alarm_item.dart';

/// يربط منبهات التطبيق بمكتبة alarm اللي ترن حتى لو التطبيق مسكّر
class AlarmService {
  static const int snoozeOffset = 50000;
  static const int timerId = 99999;

  static AlarmSettings _settings({
    required int id,
    required DateTime at,
    required SoundRef sound,
    required bool vibrate,
    required double fadeSeconds,
    required String title,
    required String body,
    required String stopLabel,
  }) {
    return AlarmSettings(
      id: id,
      dateTime: at,
      assetAudioPath: sound.path,
      loopAudio: true,
      vibrate: vibrate,
      volume: null,
      fadeDuration: fadeSeconds,
      warningNotificationOnKill: false,
      androidFullScreenIntent: true,
      notificationSettings: NotificationSettings(
        title: title,
        body: body,
        stopButton: stopLabel,
      ),
    );
  }

  static Future<void> schedule(AlarmItem a, {required double fadeSeconds, required String stopLabel}) async {
    if (!a.enabled) {
      await Alarm.stop(a.id);
      return;
    }
    await Alarm.set(
      alarmSettings: _settings(
        id: a.id,
        at: a.nextFire(),
        sound: a.sound,
        vibrate: a.vibrate,
        fadeSeconds: fadeSeconds,
        title: a.label,
        body: _hhmm(a.hour, a.minute),
        stopLabel: stopLabel,
      ),
    );
  }

  static Future<void> snooze(AlarmItem a, {required double fadeSeconds, required String stopLabel}) async {
    final at = DateTime.now().add(Duration(minutes: a.snoozeMinutes));
    await Alarm.set(
      alarmSettings: _settings(
        id: a.id + snoozeOffset,
        at: at,
        sound: a.sound,
        vibrate: a.vibrate,
        fadeSeconds: fadeSeconds,
        title: a.label,
        body: _hhmm(at.hour, at.minute),
        stopLabel: stopLabel,
      ),
    );
  }

  static Future<void> scheduleTimer(DateTime at, {required String title, required String stopLabel}) async {
    await Alarm.set(
      alarmSettings: _settings(
        id: timerId,
        at: at,
        sound: appSounds.last,
        vibrate: true,
        fadeSeconds: 0,
        title: title,
        body: title,
        stopLabel: stopLabel,
      ),
    );
  }

  static Future<void> stop(int id) => Alarm.stop(id);

  static String _hhmm(int h, int m) => '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}
