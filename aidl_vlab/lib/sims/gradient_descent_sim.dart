import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'math_kit.dart';
import 'sim_kit.dart';

class GradientDescentSim extends StatefulWidget {
  const GradientDescentSim({super.key});
  @override
  State<GradientDescentSim> createState() => _GradientDescentSimState();
}

double _f(double x) => x * x * x * x / 4 - x * x + 0.3 * x;
double _df(double x) => x * x * x - 2 * x + 0.3;

const _globalMin = -1.4840;
const _hill = 0.1522;
const _localMin = 1.3318;

enum _Run {
  ready,
  running,
  global,
  local,
  oscillating,
  diverged,
  outOfSteps,
  other,
}

class _GradientDescentSimState extends State<GradientDescentSim>
    with TickerProviderStateMixin, SimLoop {
  double x0 = 1, eta = 0.1, beta = 0;
  int maxSteps = 150;
  final List<double> xs = [];
  double vel = 0;
  bool settled = false;
  double _acc = 0;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    xs
      ..clear()
      ..add(x0);
    vel = 0;
    settled = false;
    running = false;
  }

  int get k => xs.length - 1;
  double get x => xs.last;
  bool get diverged => !x.isFinite || x.abs() > 20;

  void _step() {
    if (settled || diverged || k >= maxSteps) return;
    vel = beta * vel - eta * _df(x);
    final nx = x + vel;
    xs.add(nx);
    if (nx.isFinite &&
        (nx - xs[xs.length - 2]).abs() < 1e-9 &&
        _df(nx).abs() < 1e-6)
      settled = true;
  }

  @override
  void tick(double dt) {
    _acc += dt;
    setState(() {
      while (_acc > 1 / 20) {
        _acc -= 1 / 20;
        _step();
      }
      if (settled || diverged || k >= maxSteps) running = false;
    });
  }

  _Run get status {
    if (k == 0) return _Run.ready;
    if (diverged) return _Run.diverged;
    final g = _df(x).abs();
    if (g < 1e-3 && (x - _globalMin).abs() < 0.01) return _Run.global;
    if (g < 1e-3 && (x - _localMin).abs() < 0.01) return _Run.local;
    if (k >= 6 &&
        (xs[k] - xs[k - 2]).abs() < 1e-3 &&
        (xs[k] - xs[k - 1]).abs() > 0.05)
      return _Run.oscillating;
    if (k >= maxSteps) return _Run.outOfSteps;
    return running ? _Run.running : _Run.other;
  }

  void _setStart(double v) => setState(() {
    x0 = (v * 20).round() / 20;
    _reset();
  });

  @override
  Widget build(BuildContext context) {
    final st = status;
    final (msg, color, icon) = switch (st) {
      _Run.ready => (
        'Press Step or Run. Tap the plot to choose a start point.',
        AppColors.tip,
        Icons.touch_app_rounded,
      ),
      _Run.running => (
        'Runningâ€¦',
        AppColors.tip,
        Icons.directions_run_rounded,
      ),
      _Run.global => (
        'Converged to the global minimum x â‰ˆ âˆ’1.484 (gradient â‰ˆ 0).',
        AppColors.right,
        Icons.check_circle_rounded,
      ),
      _Run.local => (
        'Stalled in the local minimum x â‰ˆ 1.332. The gradient is â‰ˆ 0 but this is not the global minimum.',
        AppColors.gold,
        Icons.warning_amber_rounded,
      ),
      _Run.oscillating => (
        'Oscillating: the iterates bounce between two points because Î· is above the 2/L stability limit.',
        AppColors.wrong,
        Icons.swap_horiz_rounded,
      ),
      _Run.diverged => (
        'Diverged: the iterates blew up. Î· is far too large for the curvature here.',
        AppColors.wrong,
        Icons.error_outline_rounded,
      ),
      _Run.outOfSteps => (
        'Out of steps and still moving. Allow more steps or raise Î·.',
        AppColors.muted,
        Icons.hourglass_bottom_rounded,
      ),
      _Run.other => (
        'Paused at step $k. Press Run to continue.',
        AppColors.muted,
        Icons.pause_circle_outline_rounded,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimPanel(
          aspectRatio: 1.15,
          caption: 'f(x) = xâ´/4 âˆ’ xÂ² + 0.3x Â· tap to set xâ‚€',
          child: LayoutBuilder(
            builder: (context, c) {
              final size = c.biggest;
              return SimTouch(
                onDown: (p) =>
                    _setStart(_view(size).toWorld(p).dx.clamp(-2.4, 2.4)),
                child: CustomPaint(
                  size: size,
                  painter: _GDPainter(xs, diverged),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SimControls(
          running: running,
          playLabel: 'Run',
          onPlay: () => setState(() {
            if (!running && (settled || diverged || k >= maxSteps)) _reset();
            running = !running;
          }),
          onStep: () => setState(_step),
          onReset: () => setState(_reset),
        ),
        const SizedBox(height: 8),
        SimSlider(
          label: 'Start xâ‚€',
          value: x0,
          min: -2.4,
          max: 2.4,
          divisions: 96,
          format: (v) => fmtNum(v),
          onChanged: _setStart,
        ),
        SimSlider(
          label: 'Learning rate Î·',
          value: eta,
          min: 0.01,
          max: 0.8,
          divisions: 79,
          format: (v) => v.toStringAsFixed(2),
          onChanged: (v) => setState(() {
            eta = (v * 100).round() / 100;
            _reset();
          }),
        ),
        SimSlider(
          label: 'Momentum Î²',
          value: beta,
          min: 0,
          max: 0.95,
          divisions: 19,
          format: (v) => v.toStringAsFixed(2),
          onChanged: (v) => setState(() {
            beta = (v * 20).round() / 20;
            _reset();
          }),
        ),
        SimSlider(
          label: 'Steps',
          value: maxSteps.toDouble(),
          min: 10,
          max: 300,
          divisions: 29,
          format: (v) => '${v.round()}',
          onChanged: (v) => setState(() => maxSteps = v.round()),
        ),
        const SizedBox(height: 6),
        MetricRow([
          Metric('Step k', '$k', color: AppColors.ink),
          Metric('xâ‚–', diverged ? 'Â±âˆž' : fixed(x, 4)),
          Metric(
            'f(xâ‚–)',
            diverged ? 'â€”' : fixed(_f(x), 3),
            color: AppColors.ink,
          ),
          Metric(
            "fâ€²(xâ‚–)",
            diverged ? 'â€”' : fixed(_df(x), 3),
            color: AppColors.tip,
          ),
        ]),
        const SizedBox(height: 8),
        StatusBanner(msg, color: color, icon: icon),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            MathChip(
              '2/L at global min',
              '0.43',
              color: eta < 0.434 ? AppColors.right : AppColors.wrong,
            ),
            MathChip(
              '2/L at local min',
              '0.60',
              color: eta < 0.602 ? AppColors.right : AppColors.wrong,
            ),
            if (k >= 1)
              MathChip(
                'xâ‚, xâ‚‚',
                '${fixed(xs[1], 4)}${k >= 2 ? ', ${fixed(xs[2], 4)}' : ''}',
              ),
          ],
        ),
        const SizedBox(height: 10),
        Sparkline(
          values: [
            for (final v in xs)
              if (v.isFinite && v.abs() < 20) _f(v),
          ],
          label: 'f(xâ‚–) vs iteration',
          height: 100,
        ),
      ],
    );
  }
}

WorldView _view(Size s) => WorldView(s, -2.6, 2.6, -1.9, 3.2);

class _GDPainter extends CustomPainter {
  final List<double> xs;
  final bool diverged;
  _GDPainter(this.xs, this.diverged);

  @override
  void paint(Canvas canvas, Size size) {
    final v = _view(size);
    paintWorldGrid(canvas, v);
    paintAxisTicks(canvas, v);

    final hx = v.toPx(const Offset(_hill, 0)).dx;
    canvas.drawRect(
      Rect.fromLTRB(0, 0, hx, size.height),
      Paint()..color = const Color(0xFF6BD968).withValues(alpha: 0.05),
    );
    canvas.drawRect(
      Rect.fromLTRB(hx, 0, size.width, size.height),
      Paint()..color = const Color(0xFFFFC145).withValues(alpha: 0.05),
    );

    final curve = Path();
    for (var i = 0; i <= 300; i++) {
      final x = v.x0 + (v.x1 - v.x0) * i / 300;
      final p = v.toPx(Offset(x, _f(x)));
      i == 0 ? curve.moveTo(p.dx, p.dy) : curve.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    for (final (cx, label, col) in [
      (_globalMin, 'global min', const Color(0xFF6BD968)),
      (_hill, 'hill', Colors.white54),
      (_localMin, 'local min', const Color(0xFFFFC145)),
    ]) {
      final p = v.toPx(Offset(cx, _f(cx)));
      canvas.drawCircle(p, 4, Paint()..color = col);
      paintLabel(
        canvas,
        label,
        p + Offset(-22, cx == _hill ? -22 : 10),
        color: col,
        size: 10.5,
        weight: FontWeight.w700,
      );
    }

    const ball = Color(0xFFFF5D73);
    final pts = [
      for (final x in xs)
        if (x.isFinite && x.abs() < 20) v.toPx(Offset(x, _f(x))),
    ];
    if (pts.length > 1) {
      final p = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final q in pts.skip(1)) {
        p.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = ball.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    for (var i = 0; i < pts.length - 1; i++) {
      canvas.drawCircle(
        pts[i],
        2.6,
        Paint()..color = ball.withValues(alpha: 0.7),
      );
    }
    if (xs.first.isFinite) {
      final s = v.toPx(Offset(xs.first, _f(xs.first)));
      canvas.drawCircle(
        s,
        7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      paintLabel(
        canvas,
        'xâ‚€',
        s + const Offset(8, -18),
        color: Colors.white70,
        size: 11,
        weight: FontWeight.w700,
      );
    }

    if (diverged) {
      paintTag(
        canvas,
        'diverged: |x| â†’ âˆž',
        const Offset(12, 36),
        AppColors.wrong,
      );
      return;
    }
    final x = xs.last;
    final slope = _df(x);
    final c = Offset(x, _f(x));
    final dx = 0.45 / math.sqrt(1 + slope * slope);
    canvas.drawLine(
      v.toPx(c - Offset(dx, slope * dx)),
      v.toPx(c + Offset(dx, slope * dx)),
      Paint()
        ..color = const Color(0xFF3DD6D0)
        ..strokeWidth = 2,
    );
    paintGlowDot(canvas, v.toPx(c), ball, r: 7.5);
    paintTag(
      canvas,
      'slope fâ€² = ${fixed(slope, 3)}',
      v.toPx(c) + const Offset(10, 10),
      const Color(0xFF3DD6D0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
