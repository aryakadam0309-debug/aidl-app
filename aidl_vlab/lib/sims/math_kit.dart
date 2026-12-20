import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'sim_kit.dart';

class Mat2 {
  final double a, b, c, d;
  const Mat2(this.a, this.b, this.c, this.d);
  static const identity = Mat2(1, 0, 0, 1);

  factory Mat2.rotation(double deg) {
    final r = deg * math.pi / 180;
    return Mat2(math.cos(r), -math.sin(r), math.sin(r), math.cos(r));
  }

  double get det => a * d - b * c;
  double get trace => a + d;
  Offset get col1 => Offset(a, c);
  Offset get col2 => Offset(b, d);

  Offset apply(Offset v) => Offset(a * v.dx + b * v.dy, c * v.dx + d * v.dy);

  Mat2 operator *(Mat2 o) => Mat2(
    a * o.a + b * o.c,
    a * o.b + b * o.d,
    c * o.a + d * o.c,
    c * o.b + d * o.d,
  );

  Mat2? get inverse {
    final dt = det;
    if (dt.abs() < 1e-9) return null;
    return Mat2(d / dt, -b / dt, -c / dt, a / dt);
  }

  static Mat2 lerp(Mat2 p, Mat2 q, double t) => Mat2(
    p.a + (q.a - p.a) * t,
    p.b + (q.b - p.b) * t,
    p.c + (q.c - p.c) * t,
    p.d + (q.d - p.d) * t,
  );

  bool closeTo(Mat2 o, [double eps = 1e-6]) =>
      (a - o.a).abs() < eps &&
      (b - o.b).abs() < eps &&
      (c - o.c).abs() < eps &&
      (d - o.d).abs() < eps;

  @override
  String toString() => '[${fmtNum(a)} ${fmtNum(b)}; ${fmtNum(c)} ${fmtNum(d)}]';
}

String fmtNum(double v, [int digits = 2]) {
  if (v.isNaN) return 'â€”';
  if (v.isInfinite) return v > 0 ? 'âˆž' : 'âˆ’âˆž';
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  if (s == '-0') s = '0';
  return s.replaceFirst('-', 'âˆ’');
}

String fixed(double v, int digits) {
  if (v.isNaN) return 'â€”';
  if (v.isInfinite) return v > 0 ? 'âˆž' : 'âˆ’âˆž';
  final s = v.toStringAsFixed(digits);
  return (s.startsWith('-') && double.parse(s) == 0 ? s.substring(1) : s)
      .replaceFirst('-', 'âˆ’');
}

class WorldView {
  final double x0, x1, y0, y1;
  final Size size;
  const WorldView(this.size, this.x0, this.x1, this.y0, this.y1);

  factory WorldView.square(Size size, double r) {
    final aspect = size.height / size.width;
    return WorldView(size, -r, r, -r * aspect, r * aspect);
  }

  Offset toPx(Offset w) => Offset(
    (w.dx - x0) / (x1 - x0) * size.width,
    (1 - (w.dy - y0) / (y1 - y0)) * size.height,
  );
  Offset toWorld(Offset p) => Offset(
    x0 + p.dx / size.width * (x1 - x0),
    y0 + (1 - p.dy / size.height) * (y1 - y0),
  );
  double get pxPerUnit => size.width / (x1 - x0);
}

void paintWorldGrid(
  Canvas canvas,
  WorldView v, {
  double step = 1,
  bool axes = true,
}) {
  final p = Paint()
    ..color = AppColors.simGrid
    ..strokeWidth = 1;
  for (var x = (v.x0 / step).ceil() * step; x <= v.x1; x += step) {
    canvas.drawLine(v.toPx(Offset(x, v.y0)), v.toPx(Offset(x, v.y1)), p);
  }
  for (var y = (v.y0 / step).ceil() * step; y <= v.y1; y += step) {
    canvas.drawLine(v.toPx(Offset(v.x0, y)), v.toPx(Offset(v.x1, y)), p);
  }
  if (axes) {
    final ax = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.4;
    if (v.y0 <= 0 && v.y1 >= 0)
      canvas.drawLine(v.toPx(Offset(v.x0, 0)), v.toPx(Offset(v.x1, 0)), ax);
    if (v.x0 <= 0 && v.x1 >= 0)
      canvas.drawLine(v.toPx(Offset(0, v.y0)), v.toPx(Offset(0, v.y1)), ax);
  }
}

void paintAxisTicks(Canvas canvas, WorldView v, {double step = 1}) {
  final yLabel = (v.y0 <= 0 && v.y1 >= 0) ? 0.0 : v.y0;
  for (var x = (v.x0 / step).ceil() * step; x <= v.x1 - step * 0.5; x += step) {
    if (x.abs() < 1e-9) continue;
    paintLabel(
      canvas,
      fmtNum(x),
      v.toPx(Offset(x, yLabel)) + const Offset(2, 2),
      color: Colors.white30,
      size: 9.5,
    );
  }
  final xLabel = (v.x0 <= 0 && v.x1 >= 0) ? 0.0 : v.x0;
  for (var y = (v.y0 / step).ceil() * step; y <= v.y1 - step * 0.5; y += step) {
    if (y.abs() < 1e-9) continue;
    paintLabel(
      canvas,
      fmtNum(y),
      v.toPx(Offset(xLabel, y)) + const Offset(3, -12),
      color: Colors.white30,
      size: 9.5,
    );
  }
}

void paintArrow(
  Canvas canvas,
  Offset from,
  Offset to,
  Color color, {
  double width = 3,
  double head = 11,
  bool glow = true,
}) {
  final dir = to - from;
  final len = dir.distance;
  if (glow) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color.withValues(alpha: 0.22)
        ..strokeWidth = width * 3.2
        ..strokeCap = StrokeCap.round,
    );
  }
  if (len < 1) return;
  final u = dir / len;
  final h = math.min(head, len * 0.6);
  final base = to - u * h;
  canvas.drawLine(
    from,
    base,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round,
  );
  final n = Offset(-u.dy, u.dx);
  final tri = Path()
    ..moveTo(to.dx, to.dy)
    ..lineTo(base.dx + n.dx * h * 0.55, base.dy + n.dy * h * 0.55)
    ..lineTo(base.dx - n.dx * h * 0.55, base.dy - n.dy * h * 0.55)
    ..close();
  canvas.drawPath(tri, Paint()..color = color);
}

void paintDashedLine(
  Canvas canvas,
  Offset a,
  Offset b,
  Paint paint, {
  double dash = 6,
  double gap = 5,
}) {
  final d = b - a;
  final len = d.distance;
  if (len < 1e-6) return;
  final u = d / len;
  for (var s = 0.0; s < len; s += dash + gap) {
    canvas.drawLine(a + u * s, a + u * math.min(s + dash, len), paint);
  }
}

void paintTag(
  Canvas canvas,
  String text,
  Offset at,
  Color color, {
  bool center = false,
}) => paintLabel(
  canvas,
  text,
  at,
  color: color,
  size: 11,
  weight: FontWeight.w800,
  bg: Colors.black54,
  center: center,
);

class MathChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const MathChip(
    this.label,
    this.value, {
    super.key,
    this.color = AppColors.ink,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label  ',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SimSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SimSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.maroon,
        ),
      ],
    );
  }
}

class PresetChips extends StatelessWidget {
  final List<(String, VoidCallback)> presets;
  final String? selected;
  const PresetChips(this.presets, {super.key, this.selected});
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, onTap) in presets)
          ActionChip(
            label: Text(label),
            onPressed: onTap,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: label == selected ? AppColors.maroon : AppColors.ink,
            ),
            backgroundColor: label == selected ? AppColors.blush : Colors.white,
            side: BorderSide(
              color: label == selected ? AppColors.maroon : AppColors.line,
            ),
          ),
      ],
    );
  }
}

class SimLabel extends StatelessWidget {
  final String text;
  const SimLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 6),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11.5,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w800,
        color: AppColors.muted,
      ),
    ),
  );
}

class StatusBanner extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const StatusBanner(
    this.text, {
    super.key,
    required this.color,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Color.lerp(color, Colors.black, 0.35),
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
