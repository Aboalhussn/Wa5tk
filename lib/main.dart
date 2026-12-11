import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'screens/home_shell.dart';
import 'screens/ringing_screen.dart';
import 'state/app_state.dart';
import 'state/clock_controllers.dart';
import 'theme/app_theme.dart';

final navKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Alarm.init();
  tzdata.initializeTimeZones();
  final state = AppState();
  await state.load();
  runApp(Wa5tkApp(state: state));
}

class Wa5tkApp extends StatefulWidget {
  final AppState state;
  const Wa5tkApp({super.key, required this.state});
  @override
  State<Wa5tkApp> createState() => _Wa5tkAppState();
}

class _Wa5tkAppState extends State<Wa5tkApp> {
  StreamSubscription<AlarmSettings>? _sub;
  final timers = ClockControllers();
  final Set<int> _open = {};

  @override
  void initState() {
    super.initState();
    _sub = Alarm.ringStream.stream.listen(_onRing);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _askPermissions();
      await _checkRinging();
    });
  }

  Future<void> _askPermissions() async {
    if (await Permission.notification.isDenied) await Permission.notification.request();
    if (await Permission.scheduleExactAlarm.isDenied) await Permission.scheduleExactAlarm.request();
  }

  Future<void> _checkRinging() async {
    final dynamic list = await Future<dynamic>.value(Alarm.getAlarms());
    for (final a in (list as List).cast<AlarmSettings>()) {
      if (await Alarm.isRinging(a.id)) {
        _onRing(a);
        break;
      }
    }
  }

  void _onRing(AlarmSettings s) {
    if (_open.contains(s.id)) return;
    _open.add(s.id);
    if (s.id == 99999) timers.timer.markRinging();
    navKey.currentState
        ?.push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => RingingScreen(settings: s)))
        .then((_) => _open.remove(s.id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    timers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: ClockScope(
        controllers: timers,
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final st = widget.state;
            final p = st.palette;
            SystemChrome.setSystemUIOverlayStyle(p.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark);
            return MaterialApp(
              navigatorKey: navKey,
              debugShowCheckedModeBanner: false,
              title: st.s.appName,
              theme: buildTheme(p),
              locale: Locale(st.lang),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const HomeShell(),
            );
          },
        ),
      ),
    );
  }
}
