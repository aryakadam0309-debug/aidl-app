import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'math_kit.dart';
import 'sim_kit.dart';

class EigenSim extends StatefulWidget {
  const EigenSim({super.key});
  @override
  State<EigenSim> createState() => _EigenSimState();
}

const _vColor = Colors.white;
const _avColor = Color(0xFFFFC145);
const _eigColor = Color(0xFF6BD968);

class _Eigen {
  final double tr, det, disc;
  _Eigen(Mat2 m)
    : tr = m.trace,
      det = m.det,
      disc = m.trace * m.trace - 4 * m.det;
  bool get real => disc >= -1e-9;
  double get l1 => (tr + math.sqrt(math.max(0, disc))) / 2;
  double get l2 => (tr - math.sqrt(math.max(0, disc))) / 2;
  double get re => tr / 2;
  double get im => math.sqrt(math.max(0, -disc)) / 2;
}

Offset? _eigvec(Mat2 m, double l) {
  Offset v;
  if (m.b.abs() > 1e-9) {
    v = Offset(m.b, l - m.a);
  } else if (m.c.abs() > 1e-9) {
    v = Offset(l - m.d, m.c);
  } else {
    if ((m.a - l).abs() < 1e-9) return const Offset(1, 0);
    if ((m.d - l).abs() < 1e-9) return const Offset(0, 1);
    return null;
  }
  final n = v.distance;
  return n < 1e-12 ? null : v / n;
}

class _EigenSimState extends State<EigenSim>
    with TickerProviderStateMixin, SimLoop {
  static const _default = Mat2(2, 1, 1, 2);
  Mat2 A = _default;
  String? preset = 'Symmetric [2 1; 1 2]';
  double theta = 20;
  bool symmetric = false;
  bool reveal = false;

  static final _presets = <String, Mat2>{
    'Symmetric [2 1; 1 2]': _default,
    'Flip [1 2; 2 1]': const Mat2(1, 2, 2, 1),
    'Diagonal': const Mat2(2, 0, 0, 0.5),
    'Non-symmetric': const Mat2(3, 1, 0, 2),
    'Shear': const Mat2(1, 1, 0, 1),
    'Rotate 90Â°': const Mat2(0, -1, 1, 0),
  };

  Offset get v =>
      Offset(math.cos(theta * math.pi / 180), math.sin(theta * math.pi / 180));

  @override
  void tick(double dt) => setState(() => theta = (theta + dt * 30) % 360);

  void _setA(Mat2 m, {String? name}) => setState(() {
    A = m;
    preset = name;
    if (symmetric && (m.b - m.c).abs() > 1e-9) symmetric = false;
  });

  double _snap(double x) => ((x * 10).round() / 10).clamp(-3.0, 3.0);

  void _setTheta(Offset p, Size size) {
    final w = WorldView.square(size, 3.6).toWorld(p);
    if (w.distance < 0.15) return;
    setState(() {
      theta = (math.atan2(w.dy, w.dx) * 180 / math.pi).roundToDouble() % 360;
      running = false;
    });
  }

  void _powerStep() {
    final av = A.apply(v);
    if (av.distance < 1e-9) return;
    setState(() {
      theta = (math.atan2(av.dy, av.dx) * 180 / math.pi) % 360;
      running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final av = A.apply(v);
    final cross = v.dx * av.dy - v.dy * av.dx;
    final dot = v.dx * av.dx + v.dy * av.dy;
    final len = av.distance;
    final aligned = len < 1e-6 || (cross.abs() / len) < 0.01;
    final ratio = dot >= 0 ? len : -len;
    final e = _Eigen(A);
    final vecs = e.real ? [_eigvec(A, e.l1), _eigvec(A, e.l2)] : <Offset?>[];
    final perp = vecs.length == 2 && vecs[0] != null && vecs[1] != null
        ? (vecs[0]!.dx * vecs[1]!.dx + vecs[0]!.dy * vecs[1]!.dy).abs() < 1e-6
        : false;
    final repeated = e.real && e.disc.abs() < 1e-9;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimPanel(
          aspectRatio: 1,
          caption: 'Drag to turn the test vector v',
          child: LayoutBuilder(
            builder: (context, c) {
              final size = c.biggest;
              return SimTouch(
                onDown: (p) => _setTheta(p, size),
                onMove: (p) => _setTheta(p, size),
                child: CustomPaint(
                  size: size,
                  painter: _EigenPainter(
                    A,
                    v,
                    aligned,
                    reveal && e.real ? vecs : const [],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SimControls(
          running: running,
          playLabel: 'Sweep',
          onPlay: toggleRun,
          onReset: () => setState(() {
            A = _default;
            preset = 'Symmetric [2 1; 1 2]';
            theta = 20;
            symmetric = false;
            reveal = false;
            running = false;
          }),
          extra: [
            SimButton(
              icon: Icons.bolt_rounded,
              label: 'Power step',
              onTap: _powerStep,
            ),
          ],
        ),
        const SizedBox(height: 8),
        SimSlider(
          label: 'Angle of v',
          value: theta,
          min: 0,
          max: 360,
          divisions: 360,
          format: (x) => '${x.round()}Â°',
          onChanged: (x) => setState(() {
            theta = x.roundToDouble();
            running = false;
          }),
        ),
        const SizedBox(height: 4),
        StatusBanner(
          aligned
              ? 'Aligned: Av is parallel to v, so v is an eigenvector with Î» = ${fixed(ratio, 2)}.'
              : 'Not aligned: A turns v by ${fixed(math.atan2(cross, dot) * 180 / math.pi, 1)}Â°. Keep turning v.',
          color: aligned ? AppColors.right : AppColors.muted,
          icon: aligned
              ? Icons.check_circle_rounded
              : Icons.rotate_right_rounded,
        ),
        const SizedBox(height: 8),
        MetricRow([
          Metric(
            'v',
            '(${fixed(v.dx, 2)}, ${fixed(v.dy, 2)})',
            color: AppColors.ink,
          ),
          Metric(
            'Av',
            '(${fixed(av.dx, 2)}, ${fixed(av.dy, 2)})',
            color: const Color(0xFFB7791F),
          ),
          Metric(
            'Â±|Av|/|v|',
            fixed(ratio, 2),
            color: aligned ? AppColors.right : AppColors.maroon,
          ),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomPaint(painter: _TurnPainter(A, theta)),
          ),
        ),
        const SimLabel('Matrix A'),
        PresetChips([
          for (final p in _presets.entries)
            (p.key, () => _setA(p.value, name: p.key)),
        ], selected: preset),
        const SizedBox(height: 6),
        SimSwitch(
          label: 'Symmetric mode (c follows b)',
          value: symmetric,
          onChanged: (on) => setState(() {
            symmetric = on;
            if (on) {
              A = Mat2(A.a, A.b, A.b, A.d);
              preset = null;
            }
          }),
        ),
        SimSwitch(
          label: 'Reveal eigenvector directions',
          value: reveal,
          onChanged: (on) => setState(() => reveal = on),
        ),
        SimSlider(
          label: 'a',
          value: A.a,
          min: -3,
          max: 3,
          divisions: 60,
          format: fmtNum,
          onChanged: (x) => _setA(Mat2(_snap(x), A.b, A.c, A.d)),
        ),
        SimSlider(
          label: 'b',
          value: A.b,
          min: -3,
          max: 3,
          divisions: 60,
          format: fmtNum,
          onChanged: (x) =>
              _setA(Mat2(A.a, _snap(x), symmetric ? _snap(x) : A.c, A.d)),
        ),
        if (!symmetric)
          SimSlider(
            label: 'c',
            value: A.c,
            min: -3,
            max: 3,
            divisions: 60,
            format: fmtNum,
            onChanged: (x) => _setA(Mat2(A.a, A.b, _snap(x), A.d)),
          ),
        SimSlider(
          label: 'd',
          value: A.d,
          min: -3,
          max: 3,
          divisions: 60,
          format: fmtNum,
          onChanged: (x) => _setA(Mat2(A.a, A.b, A.c, _snap(x))),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            MathChip('A =', A.toString()),
            MathChip('tr A =', fmtNum(e.tr)),
            MathChip('det A =', fmtNum(e.det)),
            if (e.real) ...[
              MathChip(
                repeated ? 'Î» (repeated) =' : 'Î»â‚, Î»â‚‚ =',
                repeated ? fmtNum(e.l1) : '${fmtNum(e.l1)}, ${fmtNum(e.l2)}',
                color: AppColors.right,
              ),
              MathChip('Î»â‚ + Î»â‚‚ =', fmtNum(e.l1 + e.l2)),
              MathChip('Î»â‚ Â· Î»â‚‚ =', fmtNum(e.l1 * e.l2)),
              if (!repeated && vecs.every((x) => x != null))
                MathChip(
                  'eigenvectors âŸ‚ ?',
                  perp ? 'yes' : 'no',
                  color: perp ? AppColors.right : AppColors.ink,
                ),
              if (repeated && A.b.abs() + A.c.abs() > 1e-9)
                const MathChip('directions', 'only one', color: AppColors.gold),
              if ((A.b - A.c).abs() < 1e-9 && e.l1 > 0 && e.l2 > 0 && !repeated)
                MathChip(
                  'PC1 share Î»â‚/(Î»â‚+Î»â‚‚) =',
                  '${(e.l1 / (e.l1 + e.l2) * 100).toStringAsFixed(0)}%',
                  color: AppColors.tip,
                ),
            ] else
              MathChip(
                'Î» = ',
                '${fmtNum(e.re)} Â± ${fmtNum(e.im)}i (complex, no real eigenvector)',
                color: AppColors.wrong,
              ),
          ],
        ),
      ],
    );
  }
}

class _EigenPainter extends CustomPainter {
  final Mat2 m;
  final Offset v;
  final bool aligned;
  final List<Offset?> eig;
  _EigenPainter(this.m, this.v, this.aligned, this.eig);

  @override
  void paint(Canvas canvas, Size size) {
    final w = WorldView.square(size, 3.6);
    paintWorldGrid(canvas, w);
    paintAxisTicks(canvas, w);
    final o = w.toPx(Offset.zero);

    canvas.drawCircle(
      o,
      w.pxPerUnit,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final ell = Path();
    for (var i = 0; i <= 120; i++) {
      final t = i / 120 * 2 * math.pi;
      final p = w.toPx(m.apply(Offset(math.cos(t), math.sin(t))));
      i == 0 ? ell.moveTo(p.dx, p.dy) : ell.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(ell, Paint()..color = _avColor.withValues(alpha: 0.08));
    canvas.drawPath(
      ell,
      Paint()
        ..color = _avColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    for (final e in eig) {
      if (e == null) continue;
      paintDashedLine(
        canvas,
        w.toPx(-e * 6),
        w.toPx(e * 6),
        Paint()
          ..color = _eigColor.withValues(alpha: 0.7)
          ..strokeWidth = 1.6,
      );
    }

    paintDashedLine(
      canvas,
      w.toPx(-v * 6),
      w.toPx(v * 6),
      Paint()
        ..color = (aligned ? _eigColor : Colors.white).withValues(
          alpha: aligned ? 0.8 : 0.18,
        )
        ..strokeWidth = aligned ? 2 : 1,
    );

    final av = m.apply(v);
    paintArrow(
      canvas,
      o,
      w.toPx(av),
      aligned ? _eigColor : _avColor,
      width: 3.4,
    );
    paintArrow(canvas, o, w.toPx(v), _vColor, width: 2.6);
    canvas.drawCircle(
      w.toPx(v),
      8,
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    paintTag(canvas, 'v', w.toPx(v) + const Offset(6, -20), _vColor);
    paintTag(
      canvas,
      'Av',
      w.toPx(av) + const Offset(6, 4),
      aligned ? _eigColor : _avColor,
    );
    if (aligned) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = _eigColor.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class _TurnPainter extends CustomPainter {
  final Mat2 m;
  final double theta;
  _TurnPainter(this.m, this.theta);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.simBg);
    const left = 34.0, top = 22.0, bottom = 16.0, right = 8.0;
    final w = size.width - left - right, h = size.height - top - bottom;
    double px(double deg) => left + deg / 360 * w;
    double py(double turn) => top + (1 - (turn + 180) / 360) * h;
    for (final t in [-180.0, -90.0, 0.0, 90.0, 180.0]) {
      canvas.drawLine(
        Offset(left, py(t)),
        Offset(size.width - right, py(t)),
        Paint()..color = t == 0 ? Colors.white24 : AppColors.simGrid,
      );
      if (t % 180 == 0)
        paintLabel(
          canvas,
          '${t.round()}Â°',
          Offset(2, py(t) - 7),
          color: Colors.white38,
          size: 9,
        );
    }
    paintLabel(
      canvas,
      'Turn angle of Av vs v, for every angle of v',
      const Offset(8, 4),
      color: Colors.white70,
      size: 10.5,
      weight: FontWeight.w700,
    );
    Offset? prev;
    for (var i = 0; i <= 360; i++) {
      final a = i * math.pi / 180;
      final v = Offset(math.cos(a), math.sin(a));
      final av = m.apply(v);
      final turn =
          math.atan2(v.dx * av.dy - v.dy * av.dx, v.dx * av.dx + v.dy * av.dy) *
          180 /
          math.pi;
      final p = Offset(px(i.toDouble()), py(turn));
      if (prev != null && (p.dy - prev.dy).abs() < h * 0.5) {
        canvas.drawLine(
          prev,
          p,
          Paint()
            ..color = _avColor
            ..strokeWidth = 2,
        );
      }
      prev = p;
    }
    final x = px(theta);
    canvas.drawLine(
      Offset(x, top),
      Offset(x, top + h),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.4,
    );
    paintLabel(
      canvas,
      'angle of v â†’',
      Offset(size.width - 72, size.height - 15),
      color: Colors.white38,
      size: 9.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
