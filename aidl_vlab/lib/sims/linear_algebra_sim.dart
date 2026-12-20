import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'math_kit.dart';
import 'sim_kit.dart';

class LinearAlgebraSim extends StatefulWidget {
  const LinearAlgebraSim({super.key});
  @override
  State<LinearAlgebraSim> createState() => _LinearAlgebraSimState();
}

const _e1Color = Color(0xFFFFC145);
const _e2Color = Color(0xFF3DD6D0);
const _gridColor = Color(0xFF8B7CFF);

class _LinearAlgebraSimState extends State<LinearAlgebraSim>
    with TickerProviderStateMixin, SimLoop {
  static const _worked = Mat2(2, 1, 0, 1);
  Mat2 A = _worked;
  String? preset = 'Worked example';
  bool compose = false;
  String bName = 'Rotate 90Â°';
  bool bFirst = true;
  double t = 1;
  int? _drag;

  static final _presets = <String, Mat2>{
    'Identity': Mat2.identity,
    'Worked example': _worked,
    'Scale': const Mat2(1.5, 0, 0, 0.5),
    'Rotate 30Â°': Mat2.rotation(30),
    'Shear': const Mat2(1, 1, 0, 1),
    'Reflect': const Mat2(1, 0, 0, -1),
    'Singular': const Mat2(1, 2, 0.5, 1),
  };

  static final _bChoices = <String, Mat2>{
    'Rotate 90Â°': const Mat2(0, -1, 1, 0),
    'Shear': const Mat2(1, 1, 0, 1),
    'Scale': const Mat2(1.5, 0, 0, 0.5),
    'Reflect': const Mat2(1, 0, 0, -1),
  };

  Mat2 get B => _bChoices[bName]!;
  Mat2 get first => compose ? (bFirst ? B : A) : A;
  Mat2? get second => compose ? (bFirst ? A : B) : null;
  Mat2 get finalM => second == null ? first : second! * first;

  Mat2 get shown {
    if (!compose) return Mat2.lerp(Mat2.identity, A, t);
    final u = t * 2;
    if (u <= 1) return Mat2.lerp(Mat2.identity, first, u);
    return Mat2.lerp(Mat2.identity, second!, u - 1) * first;
  }

  @override
  void tick(double dt) {
    setState(() {
      t += dt * (compose ? 0.45 : 0.7);
      if (t >= 1) {
        t = 1;
        running = false;
      }
    });
  }

  void _setA(Mat2 m, {String? name}) => setState(() {
    A = m;
    preset = name;
    t = 1;
    running = false;
  });

  double _snap(double v) => ((v * 10).round() / 10).clamp(-3.0, 3.0);

  void _onDown(Offset p, Size size) {
    if (compose) return;
    final v = WorldView.square(size, 3.4);
    final d1 = (v.toPx(A.col1) - p).distance;
    final d2 = (v.toPx(A.col2) - p).distance;
    if (math.min(d1, d2) < 30) _drag = d1 <= d2 ? 1 : 2;
  }

  void _onMove(Offset p, Size size) {
    if (_drag == null) return;
    final w = WorldView.square(size, 3.4).toWorld(p);
    final x = _snap(w.dx), y = _snap(w.dy);
    _setA(_drag == 1 ? Mat2(x, A.b, y, A.d) : Mat2(A.a, x, A.c, y));
  }

  @override
  Widget build(BuildContext context) {
    final m = finalM;
    final det = m.det;
    final collapsed = det.abs() < 1e-6;
    final orient = collapsed
        ? 'collapsed'
        : det > 0
        ? 'kept'
        : 'flipped';
    final inv = A.inverse;
    final ab = A * B, ba = B * A;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimPanel(
          aspectRatio: 1,
          caption: compose
              ? 'Compose: ${bFirst ? 'B first, then A (AB)' : 'A first, then B (BA)'}'
              : 'Drag the arrow tips',
          child: LayoutBuilder(
            builder: (context, c) {
              final size = c.biggest;
              return SimTouch(
                onDown: (p) => _onDown(p, size),
                onMove: (p) => _onMove(p, size),
                onUp: () => _drag = null,
                child: CustomPaint(
                  size: size,
                  painter: _PlanePainter(shown, _drag),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SimControls(
          running: running,
          playLabel: 'Animate',
          onPlay: () => setState(() {
            if (running) {
              running = false;
            } else {
              if (t >= 1) t = 0;
              running = true;
            }
          }),
          onReset: () => setState(() {
            A = _worked;
            preset = 'Worked example';
            compose = false;
            t = 1;
            running = false;
          }),
        ),
        const SimLabel('Presets for A'),
        PresetChips([
          for (final e in _presets.entries)
            (e.key, () => _setA(e.value, name: e.key)),
        ], selected: preset),
        const SimLabel('Matrix A = [a b; c d]'),
        for (final (label, value, set) in [
          ('a  (Aeâ‚ x)', A.a, (double v) => Mat2(v, A.b, A.c, A.d)),
          ('c  (Aeâ‚ y)', A.c, (double v) => Mat2(A.a, A.b, v, A.d)),
          ('b  (Aeâ‚‚ x)', A.b, (double v) => Mat2(A.a, v, A.c, A.d)),
          ('d  (Aeâ‚‚ y)', A.d, (double v) => Mat2(A.a, A.b, A.c, v)),
        ])
          SimSlider(
            label: label,
            value: value,
            min: -3,
            max: 3,
            divisions: 60,
            format: (v) => fmtNum(v),
            onChanged: (v) => _setA(set(_snap(v))),
          ),
        const SizedBox(height: 4),
        SimSwitch(
          label: 'Compose with a second matrix B',
          value: compose,
          onChanged: (v) => setState(() {
            compose = v;
            t = 1;
            running = false;
          }),
        ),
        if (compose) ...[
          SegmentPicker<String>(
            items: [for (final k in _bChoices.keys) (k, 'B = $k', null)],
            value: bName,
            onChanged: (v) => setState(() {
              bName = v;
              t = 1;
            }),
          ),
          const SizedBox(height: 8),
          SegmentPicker<bool>(
            items: const [
              (true, 'AB: B first, then A', _e2Color),
              (false, 'BA: A first, then B', _e1Color),
            ],
            value: bFirst,
            onChanged: (v) => setState(() {
              bFirst = v;
              t = 1;
            }),
          ),
        ],
        const SizedBox(height: 10),
        MetricRow([
          Metric(
            'det ${compose ? (bFirst ? '(AB)' : '(BA)') : 'A'}',
            fmtNum(det),
            color: collapsed ? AppColors.wrong : AppColors.maroon,
          ),
          Metric(
            'tr ${compose ? (bFirst ? '(AB)' : '(BA)') : 'A'}',
            fmtNum(m.trace),
            color: AppColors.ink,
          ),
          Metric(
            'Orientation',
            orient,
            color: collapsed
                ? AppColors.wrong
                : det > 0
                ? AppColors.right
                : AppColors.gold,
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            MathChip('A =', A.toString()),
            if (!compose)
              MathChip(
                'Aâ»Â¹ =',
                inv == null ? 'No inverse (det = 0)' : inv.toString(),
                color: inv == null ? AppColors.wrong : AppColors.ink,
              ),
            MathChip(
              'Aeâ‚ =',
              '(${fmtNum(A.a)}, ${fmtNum(A.c)})',
              color: const Color(0xFFB7791F),
            ),
            MathChip(
              'Aeâ‚‚ =',
              '(${fmtNum(A.b)}, ${fmtNum(A.d)})',
              color: const Color(0xFF138A85),
            ),
            if (compose) ...[
              MathChip('B =', B.toString()),
              MathChip(
                'AB =',
                ab.toString(),
                color: bFirst ? AppColors.maroon : AppColors.ink,
              ),
              MathChip(
                'BA =',
                ba.toString(),
                color: bFirst ? AppColors.ink : AppColors.maroon,
              ),
              MathChip(
                'AB = BA?',
                ab.closeTo(ba) ? 'yes' : 'no',
                color: ab.closeTo(ba) ? AppColors.right : AppColors.wrong,
              ),
              MathChip('det(A)Â·det(B) =', fmtNum(A.det * B.det)),
            ],
          ],
        ),
        const SizedBox(height: 10),
        HintBanner(
          collapsed
              ? 'det = 0: the plane collapses onto a line (or a point), so this matrix has no inverse.'
              : 'The unit square (filled) now has area |det| = ${fmtNum(det.abs())}. ${det < 0 ? 'The negative sign means it was flipped.' : ''}',
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }
}

class _PlanePainter extends CustomPainter {
  final Mat2 m;
  final int? drag;
  _PlanePainter(this.m, this.drag);

  @override
  void paint(Canvas canvas, Size size) {
    final v = WorldView.square(size, 3.4);
    paintWorldGrid(canvas, v);
    paintAxisTicks(canvas, v);

    final gp = Paint()
      ..color = _gridColor.withValues(alpha: 0.38)
      ..strokeWidth = 1.2;
    const n = 10;
    for (var i = -n; i <= n; i++) {
      final ax = i == 0
          ? (Paint()
              ..color = _gridColor.withValues(alpha: 0.85)
              ..strokeWidth = 1.8)
          : gp;
      canvas.drawLine(
        v.toPx(m.apply(Offset(i.toDouble(), -n.toDouble()))),
        v.toPx(m.apply(Offset(i.toDouble(), n.toDouble()))),
        ax,
      );
      canvas.drawLine(
        v.toPx(m.apply(Offset(-n.toDouble(), i.toDouble()))),
        v.toPx(m.apply(Offset(n.toDouble(), i.toDouble()))),
        ax,
      );
    }

    final sq = Path()
      ..addPolygon([
        for (final p in const [
          Offset(0, 0),
          Offset(1, 0),
          Offset(1, 1),
          Offset(0, 1),
        ])
          v.toPx(p),
      ], true);
    canvas.drawPath(
      sq,
      Paint()
        ..color = Colors.white30
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final det = m.det;
    final fill = det.abs() < 1e-6
        ? AppColors.wrong
        : det > 0
        ? const Color(0xFF6BD968)
        : const Color(0xFFFF5D73);
    final para = Path()
      ..addPolygon([
        for (final p in const [
          Offset(0, 0),
          Offset(1, 0),
          Offset(1, 1),
          Offset(0, 1),
        ])
          v.toPx(m.apply(p)),
      ], true);
    canvas.drawPath(para, Paint()..color = fill.withValues(alpha: 0.28));
    canvas.drawPath(
      para,
      Paint()
        ..color = fill.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final centre = v.toPx(m.apply(const Offset(0.5, 0.5)));
    paintTag(canvas, 'area ${fmtNum(det.abs())}', centre, fill, center: true);

    if (det.abs() < 1e-6) {
      final dir = m.col1.distance > 1e-6 ? m.col1 : m.col2;
      if (dir.distance > 1e-6) {
        final u = dir / dir.distance * 20;
        canvas.drawLine(
          v.toPx(-u),
          v.toPx(u),
          Paint()
            ..color = AppColors.wrong.withValues(alpha: 0.7)
            ..strokeWidth = 3,
        );
      }
      paintTag(
        canvas,
        'det = 0 Â· plane collapsed onto a line',
        const Offset(12, 36),
        AppColors.wrong,
      );
    }

    final o = v.toPx(Offset.zero);
    final t1 = v.toPx(m.col1), t2 = v.toPx(m.col2);
    paintArrow(canvas, o, t1, _e1Color, width: drag == 1 ? 4 : 3);
    paintArrow(canvas, o, t2, _e2Color, width: drag == 2 ? 4 : 3);
    canvas.drawCircle(
      t1,
      drag == 1 ? 10 : 7,
      Paint()..color = _e1Color.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      t2,
      drag == 2 ? 10 : 7,
      Paint()..color = _e2Color.withValues(alpha: 0.35),
    );
    paintTag(
      canvas,
      'Aeâ‚ (${fmtNum(m.a)}, ${fmtNum(m.c)})',
      t1 + const Offset(8, -22),
      _e1Color,
    );
    paintTag(
      canvas,
      'Aeâ‚‚ (${fmtNum(m.b)}, ${fmtNum(m.d)})',
      t2 + const Offset(8, 4),
      _e2Color,
    );
  }

  @override
  bool shouldRepaint(_PlanePainter o) => true;
}
