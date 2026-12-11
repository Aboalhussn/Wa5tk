import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../models/alarm_item.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class SoundPickerScreen extends StatefulWidget {
  final SoundRef current;
  const SoundPickerScreen({super.key, required this.current});
  @override
  State<SoundPickerScreen> createState() => _SoundPickerScreenState();
}

class _SoundPickerScreenState extends State<SoundPickerScreen> {
  static const _channel = MethodChannel('wa5tk/ringtone');
  final _player = AudioPlayer();
  late SoundRef sel = widget.current;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _preview(SoundRef s) async {
    await _player.stop();
    if (s.kind == 'asset') {
      await _player.play(AssetSource(s.path.replaceFirst('assets/', '')));
    } else {
      await _player.play(DeviceFileSource(s.path));
    }
  }

  void _choose(SoundRef s) {
    setState(() => sel = s);
    _preview(s);
  }

  Future<void> _pickRingtone() async {
    try {
      final r = await _channel.invokeMapMethod<String, String>('pickRingtone');
      if (r == null || r['path'] == null) return;
      final title = r['title'] ?? 'Ringtone';
      _choose(SoundRef('file', r['path']!, title, title));
    } on PlatformException catch (_) {}
  }

  Future<void> _pickFile() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = res?.files.single.path;
    if (path == null) return;
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/sounds');
    if (!await dir.exists()) await dir.create(recursive: true);
    final name = path.split(Platform.pathSeparator).last;
    final dest = await File(path).copy('${dir.path}/$name');
    final title = name.contains('.') ? name.substring(0, name.lastIndexOf('.')) : name;
    _choose(SoundRef('file', dest.path, title, title));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.palette;
    final s = st.s;
    final custom = sel.kind == 'file';
    Widget check(bool on) => on ? Icon(CupertinoIcons.checkmark_alt, color: p.accentText, size: 22) : const SizedBox(width: 22);

    return Directionality(
      textDirection: st.ar ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.of(context).pop(sel);
        },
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
                      onTap: () => Navigator.of(context).pop(sel),
                      child: Text('‹ ${s.back}', style: TextStyle(fontSize: 17, color: p.accentText)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(s.sound, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: p.ink)),
                ),
                SectionLabel(s.appSounds, p),
                GroupCard(p: p, children: [
                  for (final a in appSounds)
                    GroupRow(p: p, title: a.name(st.ar), chevron: false, trailing: check(sel == a), onTap: () => _choose(a)),
                ]),
                SectionLabel(s.phoneRingtones, p),
                GroupCard(p: p, children: [
                  GroupRow(p: p, title: s.pickRingtone, onTap: _pickRingtone),
                ]),
                SectionLabel(s.fromDevice, p),
                GroupCard(p: p, children: [
                  GroupRow(p: p, title: s.pickFile, onTap: _pickFile),
                ]),
                if (custom) ...[
                  SectionLabel(s.custom, p),
                  GroupCard(p: p, children: [
                    GroupRow(p: p, title: sel.name(st.ar), chevron: false, trailing: check(true), onTap: () => _preview(sel)),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
