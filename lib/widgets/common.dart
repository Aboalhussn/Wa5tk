import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// زر مدوّر صغير بخلفية فاتحة من لون الثيم (+، الإعدادات)
class SoftIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Palette p;
  final String label;
  const SoftIconButton({super.key, required this.icon, required this.onTap, required this.p, required this.label});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: p.soft, shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: p.accentText),
          ),
        ),
      );
}

/// كارت أبيض بزوايا مدوّرة وظل خفيف
class GroupCard extends StatelessWidget {
  final Palette p;
  final List<Widget> children;
  final double radius;
  final bool shadow;
  final EdgeInsetsGeometry margin;
  const GroupCard({
    super.key,
    required this.p,
    required this.children,
    this.radius = 16,
    this.shadow = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Divider(height: 0.5, thickness: 0.5, color: p.sep, indent: 16, endIndent: 16));
      rows.add(children[i]);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? Palette.cardShadow(p.dark) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}

/// سطر بقائمة: عنوان + قيمة + سهم
class GroupRow extends StatelessWidget {
  final Palette p;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  const GroupRow({super.key, required this.p, required this.title, this.value, this.trailing, this.onTap, this.chevron = true});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Expanded(child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink))),
              if (value != null)
                Flexible(
                  child: Text(value!,
                      overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, color: p.sub)),
                ),
              if (trailing != null) trailing!,
              if (chevron && onTap != null) ...[
                const SizedBox(width: 6),
                Icon(Directionality.of(context) == TextDirection.rtl ? CupertinoIcons.chevron_left : CupertinoIcons.chevron_right,
                    size: 16, color: const Color(0xFFC4C4C7)),
              ],
            ]),
          ),
        ),
      );
}

/// عنوان صغير رمادي فوك القوائم
class SectionLabel extends StatelessWidget {
  final String text;
  final Palette p;
  const SectionLabel(this.text, this.p, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 18, 32, 6),
        child: Text(text, style: TextStyle(fontSize: 13, color: p.sub)),
      );
}

/// مفتاح تشغيل بنفس شكل آيفون
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Palette p;
  const AppSwitch({super.key, required this.value, required this.onChanged, required this.p});
  @override
  Widget build(BuildContext context) => CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: p.accent,
        inactiveTrackColor: p.switchOff,
      );
}

/// شريط اختيار مقسّم بنفس شكل آبل
class Segmented<T extends Object> extends StatelessWidget {
  final Map<T, String> items;
  final T value;
  final ValueChanged<T> onChanged;
  final Palette p;
  const Segmented({super.key, required this.items, required this.value, required this.onChanged, required this.p});

  @override
  Widget build(BuildContext context) => CupertinoSlidingSegmentedControl<T>(
        groupValue: value,
        backgroundColor: p.segTrack,
        thumbColor: p.segThumb,
        padding: const EdgeInsets.all(2),
        onValueChanged: (v) {
          if (v != null) onChanged(v);
        },
        children: {
          for (final e in items.entries)
            e.key: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
              child: Text(e.value,
                  style: TextStyle(
                      fontFamily: kUiFont,
                      fontSize: 14,
                      fontWeight: e.key == value ? FontWeight.w700 : FontWeight.w500,
                      color: p.ink)),
            ),
        },
      );
}

/// زر كبير مليان بلون الثيم
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  final double height;
  const PrimaryButton({super.key, required this.text, required this.onTap, required this.bg, required this.fg, this.height = 54});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontFamily: kUiFont, fontSize: 17, fontWeight: FontWeight.w700),
          ),
          child: Text(text),
        ),
      );
}

/// مكان الشخصية لحد ما نختارها
class MascotSlot extends StatelessWidget {
  final double size;
  final Palette p;
  final String label;
  final Color? color;
  const MascotSlot({super.key, required this.size, required this.p, this.label = 'الشخصية', this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? p.accentText;
    return CustomPaint(
      painter: _DashedCircle(c),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(label, style: TextStyle(fontSize: size > 120 ? 16 : 12, fontWeight: FontWeight.w600, color: c)),
        ),
      ),
    );
  }
}

class _DashedCircle extends CustomPainter {
  final Color color;
  _DashedCircle(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final r = size.width / 2 - 1;
    final c = Offset(size.width / 2, size.height / 2);
    const n = 36;
    for (var i = 0; i < n; i++) {
      final a0 = i * 2 * 3.1415926 / n;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a0, 3.1415926 / n, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCircle old) => old.color != color;
}
