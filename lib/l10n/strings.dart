/// نصوص التطبيق بالعربي والإنكليزي
class S {
  final String lang;
  const S(this.lang);
  bool get ar => lang == 'ar';

  String _t(String a, String e) => ar ? a : e;

  String get appName => _t('وقتك', 'Wa5tk');
  String get goodMorning => _t('صباح الخير', 'Good morning');
  String get goodEvening => _t('مساء الخير', 'Good evening');
  String get alarms => _t('المنبهات', 'Alarms');
  String get edit => _t('تعديل', 'Edit');
  String get done => _t('تم', 'Done');
  String get tabAlarm => _t('المنبه', 'Alarm');
  String get tabTimer => _t('المؤقت', 'Timer');
  String get tabStopwatch => _t('الإيقاف', 'Stopwatch');
  String get tabWorld => _t('العالم', 'World');
  String get am => _t('ص', 'AM');
  String get pm => _t('م', 'PM');
  String get noAlarms => _t('ماكو منبهات بعد. دوس + حتى تضيف واحد.', 'No alarms yet. Tap + to add one.');
  String get noUpcoming => _t('ماكو منبه شغّال', 'No alarm on');
  String nextIn(int h, int m) => ar ? 'المنبه الجاي بعد $h س و$m د' : 'Next alarm in ${h}h ${m}m';
  String get newAlarm => _t('منبه جديد', 'New alarm');
  String get editAlarm => _t('تعديل المنبه', 'Edit alarm');
  String get cancel => _t('إلغاء', 'Cancel');
  String get save => _t('حفظ', 'Save');
  String get repeat => _t('التكرار', 'Repeat');
  String get name => _t('الاسم', 'Label');
  String get alarmDefaultName => _t('منبه', 'Alarm');
  String get sound => _t('النغمة', 'Sound');
  String get snooze => _t('الغفوة', 'Snooze');
  String minutes(int m) => ar ? '$m دقائق' : '$m min';
  String get vibrate => _t('اهتزاز', 'Vibrate');
  String get soundHint => _t('النغمة من أصوات التطبيق، أو نغمات التلفون، أو أي أغنية بجهازك.',
      'Use an app sound, a phone ringtone, or any song on your device.');
  String get challenge => _t('تحدي الإطفاء', 'Dismiss challenge');
  String get chNone => _t('بدون', 'None');
  String get chMath => _t('مسألة حساب', 'Math');
  String get chShake => _t('هزّ التلفون', 'Shake');
  String get deleteAlarm => _t('حذف المنبه', 'Delete alarm');
  String get once => _t('مرة وحدة', 'Once');
  String get everyday => _t('كل يوم', 'Every day');
  String get weekdays => _t('أحد – خميس', 'Sun – Thu');
  List<String> get dayLetters => ar ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'] : ['S', 'S', 'M', 'T', 'W', 'T', 'F'];
  List<String> get dayShort => ar
      ? ['سبت', 'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة']
      : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  List<String> get weekdayNames => ar
      ? ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد']
      : ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  List<String> get monthNames => ar
      ? ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول']
      : ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  // المنبه يرن
  String get dismiss => _t('إطفاء', 'Dismiss');
  String snoozeFor(int m) => ar ? 'غفوة $m دقائق' : 'Snooze $m min';
  String get solveToStop => _t('حل المسألة حتى يطفى المنبه', 'Solve it to stop the alarm');
  String get correct => _t('صح، صباح الخير', 'Correct — good morning!');
  String get wrong => _t('غلط، جرّب مرة ثانية', 'Wrong, try again');
  String get shakeToStop => _t('هزّ التلفون حتى يطفى المنبه', 'Shake your phone to stop the alarm');
  String get back => _t('رجوع', 'Back');

  // المؤقت
  String get timer => _t('المؤقت', 'Timer');
  String get stopwatch => _t('ساعة الإيقاف', 'Stopwatch');
  String ofMinutes(int m) => ar ? 'من $m دقيقة' : 'of $m min';
  String get start => _t('ابدأ', 'Start');
  String get pause => _t('إيقاف مؤقت', 'Pause');
  String get resume => _t('كمّل', 'Resume');
  String get reset => _t('تصفير', 'Reset');
  String get lap => _t('لفّة', 'Lap');
  String lapN(int n) => ar ? 'لفّة $n' : 'Lap $n';
  String presetMin(int m) => ar ? '$m د' : '$m min';
  String get timerDone => _t('خلص المؤقت', 'Timer done');
  String get setTime => _t('اختار الوقت', 'Set time');

  // العالم
  String get worldClock => _t('الساعة العالمية', 'World clock');
  String get yourCity => _t('مدينتك', 'Your city');
  String get addCity => _t('إضافة مدينة', 'Add city');
  String get today => _t('اليوم', 'Today');
  String get yesterday => _t('البارحة', 'Yesterday');
  String get tomorrow => _t('باچر', 'Tomorrow');
  String hoursDiff(int h) {
    if (h == 0) return _t('نفس الوقت', 'Same time');
    final sign = h > 0 ? '+' : '−';
    final a = h.abs();
    return ar ? '$sign$a ${a == 1 ? 'ساعة' : 'ساعات'}' : '$sign$a ${a == 1 ? 'hr' : 'hrs'}';
  }

  // الإعدادات
  String get settings => _t('الإعدادات', 'Settings');
  String get themePreview => _t('معاينة الثيم', 'Theme preview');
  String get appColor => _t('لون التطبيق', 'App colour');
  String get general => _t('عام', 'General');
  String get darkMode => _t('الوضع الليلي', 'Dark mode');
  String get language => _t('اللغة', 'Language');
  String get timeFormat => _t('صيغة الوقت', 'Time format');
  String get h12 => _t('١٢ ساعة', '12-hour');
  String get h24 => _t('٢٤ ساعة', '24-hour');
  String get weekStarts => _t('الأسبوع يبدأ من', 'Week starts on');
  String get sounds => _t('الأصوات', 'Sounds');
  String get defaultSound => _t('النغمة الافتراضية', 'Default sound');
  String get fadeIn => _t('تعلية الصوت بالتدريج', 'Gradual volume');
  String seconds(int s) => s == 0 ? _t('بدون', 'Off') : (ar ? '$s ثانية' : '$s sec');

  // النغمات
  String get appSounds => _t('أصوات التطبيق', 'App sounds');
  String get phoneRingtones => _t('نغمات التلفون', 'Phone ringtones');
  String get fromDevice => _t('ملف أو أغنية من الجهاز', 'File or song from device');
  String get pickRingtone => _t('اختار نغمة من التلفون', 'Choose a phone ringtone');
  String get pickFile => _t('اختار ملف صوتي أو أغنية', 'Choose an audio file or song');
  String get custom => _t('مختارة', 'Selected');
  String get permissionsTitle => _t('حتى يرن المنبه بوقته', 'So alarms ring on time');
  String get permissionsBody => _t('اسمح للإشعارات والمنبهات الدقيقة من إعدادات التلفون.',
      'Allow notifications and exact alarms in your phone settings.');
  String get allow => _t('سماح', 'Allow');
}
