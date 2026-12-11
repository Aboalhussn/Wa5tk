/// مصدر النغمة: صوت من التطبيق، أو ملف على الجهاز (نغمة تلفون أو أغنية)
class SoundRef {
  final String kind; // 'asset' | 'file'
  final String path;
  final String nameAr;
  final String nameEn;
  const SoundRef(this.kind, this.path, this.nameAr, this.nameEn);

  String name(bool ar) => ar ? nameAr : nameEn;

  Map<String, dynamic> toJson() => {'kind': kind, 'path': path, 'ar': nameAr, 'en': nameEn};
  factory SoundRef.fromJson(Map<String, dynamic> j) =>
      SoundRef(j['kind'] as String, j['path'] as String, j['ar'] as String, j['en'] as String);

  @override
  bool operator ==(Object other) => other is SoundRef && other.kind == kind && other.path == path;
  @override
  int get hashCode => Object.hash(kind, path);
}

const appSounds = <SoundRef>[
  SoundRef('asset', 'assets/sounds/rooster.mp3', 'ديك الصباح', 'Morning rooster'),
  SoundRef('asset', 'assets/sounds/bells.mp3', 'جرس كارتوني', 'Cartoon bells'),
  SoundRef('asset', 'assets/sounds/xylophone.mp3', 'إكسيليفون الصباح', 'Morning xylophone'),
  SoundRef('asset', 'assets/sounds/bubbles.mp3', 'فقاعات', 'Bubbles'),
  SoundRef('asset', 'assets/sounds/chime.mp3', 'رنّة ناعمة', 'Soft chime'),
];

enum Challenge { none, math, shake }

class AlarmItem {
  final int id;
  int hour;
  int minute;
  String label;

  /// أيام التكرار بأرقام DateTime.weekday (1 = الاثنين … 7 = الأحد). فارغة = مرة وحدة
  Set<int> days;
  bool enabled;
  SoundRef sound;
  int snoozeMinutes;
  bool vibrate;
  Challenge challenge;

  AlarmItem({
    required this.id,
    required this.hour,
    required this.minute,
    required this.label,
    required this.days,
    required this.enabled,
    required this.sound,
    this.snoozeMinutes = 5,
    this.vibrate = true,
    this.challenge = Challenge.math,
  });

  AlarmItem copy() => AlarmItem(
        id: id,
        hour: hour,
        minute: minute,
        label: label,
        days: {...days},
        enabled: enabled,
        sound: sound,
        snoozeMinutes: snoozeMinutes,
        vibrate: vibrate,
        challenge: challenge,
      );

  /// أقرب وقت جاي يرن بيه المنبه
  DateTime nextFire([DateTime? from]) {
    final now = from ?? DateTime.now();
    var t = DateTime(now.year, now.month, now.day, hour, minute);
    if (days.isEmpty) {
      if (!t.isAfter(now)) t = t.add(const Duration(days: 1));
      return t;
    }
    for (var i = 0; i < 8; i++) {
      final c = DateTime(now.year, now.month, now.day + i, hour, minute);
      if (c.isAfter(now) && days.contains(c.weekday)) return c;
    }
    return t.add(const Duration(days: 1));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'h': hour,
        'm': minute,
        'label': label,
        'days': days.toList(),
        'on': enabled,
        'sound': sound.toJson(),
        'snooze': snoozeMinutes,
        'vib': vibrate,
        'ch': challenge.name,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> j) => AlarmItem(
        id: j['id'] as int,
        hour: j['h'] as int,
        minute: j['m'] as int,
        label: j['label'] as String,
        days: (j['days'] as List).map((e) => e as int).toSet(),
        enabled: j['on'] as bool,
        sound: SoundRef.fromJson(Map<String, dynamic>.from(j['sound'] as Map)),
        snoozeMinutes: (j['snooze'] as int?) ?? 5,
        vibrate: (j['vib'] as bool?) ?? true,
        challenge: Challenge.values.firstWhere((c) => c.name == j['ch'], orElse: () => Challenge.math),
      );
}
