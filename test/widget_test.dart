import 'package:flutter_test/flutter_test.dart';
import 'package:wa5tk/models/alarm_item.dart';

void main() {
  test('one-time alarm fires in the future', () {
    final a = AlarmItem(id: 1, hour: 6, minute: 30, label: 'x', days: {}, enabled: true, sound: appSounds.first);
    expect(a.nextFire().isAfter(DateTime.now()), isTrue);
  });
}
