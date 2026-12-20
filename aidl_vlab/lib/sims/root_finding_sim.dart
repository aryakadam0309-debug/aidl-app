import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'math_kit.dart';
import 'sim_kit.dart';

class RootFindingSim extends StatefulWidget {
  const RootFindingSim({super.key});
  @override
  State<RootFindingSim> createState() => _RootFindingSimState();
}

class _Fn {
  final String label;
  final double Function(double) f, df;
  final List<double> roots;
  final double xMin, xMax, x0, a, b;
  const _Fn(
    this.label,
    this.f,
    this.df,
    this.roots,
    this.xMin,
    this.xMax,
    this.x0,
    this.a,
    this.b,
  );
}

final _fns = <_Fn>[
  _Fn(
    'xÂ² âˆ’ 2',
    (x) => x * x - 2,
    (x) => 2 * x,
    [math.sqrt2, -math.sqrt2],
    -2,
    2.5,
    1,
    1,
    2,
  ),
  _Fn(
    'xÂ³ âˆ’ 2x + 2',
    (x) => x * x * x - 2 * x + 2,
    (x) => 3 * x * x - 2,
    [-1.7692923542386314],
    -2.5,
    2,
    0,
    -2,
    0,
  ),
  _Fn(
    'cos x âˆ’ x',
    (x) => math.cos(x) - x,
    (x) => -math.sin(x) - 1,
    [0.7390851332151607],
    -1,
    2.5,
    1,
    0,
    1.5,
  ),
  _Fn(
    'xÂ³ âˆ’ x âˆ’ 1',
    (x) => x * x * x - x - 1,
    (x) => 3 * x * x - 1,
    [1.324717957244746],
    -1,
    2.5,
    1.5,
    1,
    2,
  ),
];

enum _NStatus { running, converged, zeroDerivative, cycling, diverged, maxIter }

class _Newton {
  final List<double> xs;
  final _NStatus status;
  _Newton(this.xs, this.status);
}

class _BisStep {
  final double a, b, c, fc;
  final bool keepLeft;
  const _BisStep(this.a, this.b, this.c, this.fc, this.keepLeft);
  double get na => keepLeft ? a : c;
  double get nb => keepLeft ? c : b;
}

class _RootFindingSimState extends State<RootFindingSim>
    with TickerProviderStateMixin, SimLoop {
  int fi = 0;
  late double x0, a, b;
  int tolExp = 6;
  bool showNewton = true;
  int shown = 0;
  double _acc = 0;

  late _Newton newton;
  late List<_BisStep> bis;
  bool bracketOk = true;

  _Fn get fn => _fns[fi];
  double get tol => math.pow(10, -tolExp).toDouble();

  @override
  void initState() {
    super.initState();
    _loadFn(0);
  }

  void _loadFn(int i) {
    fi = i;
    x0 = fn.x0;
    a = fn.a;
    b = fn.b;
    _recompute();
  }

  void _recompute() {
    shown = 0;
    running = false;
    newton = _runNewton();
    bis = _runBisection();
  }

  _Newton _runNewton() {
    final xs = [x0];
    var x = x0;
    for (var k = 0; k < 60; k++) {
      final fx = fn.f(x), d = fn.df(x);
      if (fx.abs() < tol && k > 0) return _Newton(xs, _NStatus.converged);
      if (d.abs() < 1e-12) return _Newton(xs, _NStatus.zeroDerivative);
      final nx = x - fx / d;
      xs.add(nx);
      if (!nx.isFinite || nx.abs() > 1e8) return _Newton(xs, _NStatus.diverged);
      if ((nx - x).abs() < tol) return _Newton(xs, _NStatus.converged);
      if (xs.length >= 7 &&
          (xs[xs.length - 1] - xs[xs.length - 3]).abs() < 1e-9) {
        return _Newton(xs, _NStatus.cycling);
      }
      x = nx;
    }
    return _Newton(xs, _NStatus.maxIter);
  }

  List<_BisStep> _runBisection() {
    var lo = math.min(a, b), hi = math.max(a, b);
    final flo = fn.f(lo), fhi = fn.f(hi);
    bracketOk = hi > lo && flo * fhi < 0;
    if (!bracketOk) return [];
    final out = <_BisStep>[];
    var fa = flo;
    for (var k = 0; k < 80; k++) {
      final c = (lo + hi) / 2, fc = fn.f(c);
      final left = fa * fc < 0;
      out.add(_BisStep(lo, hi, c, fc, left));
      if (left) {
        hi = c;
      } else {
        lo = c;
        fa = fc;
      }
      if (fc == 0 || (hi - lo) < tol) break;
    }
    return out;
  }

  int get newtonSteps => newton.xs.length - 1;
  int get maxSteps => math.max(newtonSteps, bis.length);
  int get nShown => math.min(shown, newtonSteps);
  int get bShown => math.min(shown, bis.length);

  double _err(double x) => fn.roots.map((r) => (x - r).abs()).reduce(math.min);

  @override
  void tick(double dt) {
    _acc += dt;
    if (_acc < 0.45) return;
    _acc = 0;
    setState(() {
      if (shown < maxSteps) {
        shown++;
      } else {
        running = false;
      }
    });
  }

  String get _newtonMsg => switch (newton.status) {
    _NStatus.converged => 'converged in $newtonSteps steps',
    _NStatus.zeroDerivative =>
      "fâ€²(x) = 0 at x = ${fixed(newton.xs.last, 4)}: tangent is horizontal, update divides by zero",
    _NStatus.cycling =>
      'cycling: iterates repeat ${fixed(newton.xs[newton.xs.length - 2], 3)}, ${fixed(newton.xs.last, 3)}, â€¦ and never converge',
    _NStatus.diverged => 'diverged: iterates run away',
    _NStatus.maxIter => 'no convergence after $newtonSteps steps',
    _NStatus.running => '',
  };

  @override
  Widget build(BuildContext context) {
    final nDone = nShown >= newtonSteps;
    final bDone = bShown >= bis.length;
    final nX = newton.xs[nShown];
    final predicted = bracketOk
        ? (math.log((b - a).abs() / tol) / math.ln2).ceil()
        : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimPanel(
          aspectRatio: 1.15,
          caption: showNewton
              ? 'Newton-Raphson Â· tangent at xâ‚™'
              : 'Bisection Â· keep the half with a sign change',
          child: LayoutBuilder(
            builder: (context, c) => CustomPaint(
              size: c.biggest,
              painter: _CurvePainter(
                fn: fn,
                newton: showNewton ? newton.xs.sublist(0, nShown + 1) : null,
                bis: showNewton ? null : bis.sublist(0, bShown),
                a: a,
                b: b,
                bracketOk: bracketOk,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SimControls(
          running: running,
          playLabel: 'Run',
          onPlay: () => setState(() {
            if (!running && shown >= maxSteps) shown = 0;
            running = !running;
          }),
          onStep: () => setState(() {
            if (shown < maxSteps) shown++;
          }),
          onReset: () => setState(() {
            shown = 0;
            running = false;
          }),
        ),
        const SimLabel('Function f(x)'),
        SegmentPicker<int>(
          items: [
            for (var i = 0; i < _fns.length; i++) (i, _fns[i].label, null),
          ],
          value: fi,
          onChanged: (v) => setState(() => _loadFn(v)),
        ),
        const SimLabel('Show on the plot'),
        SegmentPicker<bool>(
          items: const [
            (true, 'Newton-Raphson', Color(0xFFFFC145)),
            (false, 'Bisection', Color(0xFF3DD6D0)),
          ],
          value: showNewton,
          onChanged: (v) => setState(() => showNewton = v),
        ),
        const SizedBox(height: 6),
        SimSlider(
          label: 'Start xâ‚€',
          value: x0,
          min: fn.xMin,
          max: fn.xMax,
          divisions: ((fn.xMax - fn.xMin) / 0.05).round(),
          format: (v) => fmtNum(v),
          onChanged: (v) => setState(() {
            x0 = (v * 20).round() / 20;
            _recompute();
          }),
        ),
        SimSlider(
          label: 'Bracket a',
          value: a,
          min: fn.xMin,
          max: fn.xMax,
          divisions: ((fn.xMax - fn.xMin) / 0.05).round(),
          format: (v) => fmtNum(v),
          onChanged: (v) => setState(() {
            a = (v * 20).round() / 20;
            _recompute();
          }),
        ),
        SimSlider(
          label: 'Bracket b',
          value: b,
          min: fn.xMin,
          max: fn.xMax,
          divisions: ((fn.xMax - fn.xMin) / 0.05).round(),
          format: (v) => fmtNum(v),
          onChanged: (v) => setState(() {
            b = (v * 20).round() / 20;
            _recompute();
          }),
        ),
        SimSlider(
          label: 'Tolerance',
          value: tolExp.toDouble(),
          min: 1,
          max: 15,
          divisions: 14,
          format: (v) => '1eâˆ’${v.round()}',
          onChanged: (v) => setState(() {
            tolExp = v.round();
            _recompute();
          }),
        ),
        const SizedBox(height: 6),
        MetricRow([
          Metric('Step n', '$shown / $maxSteps', color: AppColors.ink),
          Metric('Newton xâ‚™', fixed(nX, 6), color: const Color(0xFFB7791F)),
          Metric(
            'Bisection c',
            bShown == 0 ? 'â€”' : fixed(bis[bShown - 1].c, 6),
            color: const Color(0xFF138A85),
          ),
        ]),
        const SizedBox(height: 8),
        if (newton.status != _NStatus.converged && nDone)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatusBanner(
              'Newton-Raphson: $_newtonMsg.',
              color: AppColors.wrong,
              icon: Icons.warning_amber_rounded,
            ),
          )
        else if (nDone && newton.status == _NStatus.converged)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatusBanner(
              'Newton-Raphson: $_newtonMsg.',
              color: AppColors.right,
              icon: Icons.check_circle_rounded,
            ),
          ),
        if (!bracketOk)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: StatusBanner(
              'Bisection: f(a) and f(b) have the same sign, so there is no guaranteed root in [a, b]. Move a or b.',
              color: AppColors.gold,
              icon: Icons.block_rounded,
            ),
          )
        else if (bDone)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatusBanner(
              'Bisection: converged in ${bis.length} steps (theory: n â‰¥ logâ‚‚((b âˆ’ a)/Îµ) â‰ˆ $predicted).',
              color: AppColors.right,
              icon: Icons.check_circle_rounded,
            ),
          ),
        SizedBox(
          height: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomPaint(
              painter: _ErrorPainter(
                newton: [
                  for (final x in newton.xs.sublist(0, nShown + 1)) _err(x),
                ],
                bis: [for (final s in bis.sublist(0, bShown)) _err(s.c)],
                total: math.max(maxSteps, 4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _IterTable(
          newton: newton.xs,
          bis: bis,
          shown: shown,
          nShown: nShown,
          bShown: bShown,
        ),
      ],
    );
  }
}

class _IterTable extends StatelessWidget {
  final List<double> newton;
  final List<_BisStep> bis;
  final int shown, nShown, bShown;
  const _IterTable({
    required this.newton,
    required this.bis,
    required this.shown,
    required this.nShown,
    required this.bShown,
  });

  @override
  Widget build(BuildContext context) {
    const head = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 12,
      color: AppColors.maroon,
    );
    const cell = TextStyle(
      fontSize: 12,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: shown == 0
          ? const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Press Step to fill in the iteration table.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(30),
                  1: FlexColumnWidth(1),
                  2: FlexColumnWidth(1.6),
                },
                children: [
                  const TableRow(
                    children: [
                      Text('n', style: head),
                      Text('Newton xâ‚™', style: head),
                      Text('Bisection: midpoint â†’ kept', style: head),
                    ],
                  ),
                  for (var k = 1; k <= shown; k++)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('$k', style: cell),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            k <= nShown ? fixed(newton[k], 6) : '',
                            style: cell,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            k <= bShown
                                ? '${fixed(bis[k - 1].c, 6)}, f ${bis[k - 1].fc > 0 ? '>' : '<'} 0 â†’ [${fmtNum(bis[k - 1].na, 6)}, ${fmtNum(bis[k - 1].nb, 6)}]'
                                : '',
                            style: cell,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final _Fn fn;
  final List<double>? newton;
  final List<_BisStep>? bis;
  final double a, b;
  final bool bracketOk;
  _CurvePainter({
    required this.fn,
    this.newton,
    this.bis,
    required this.a,
    required this.b,
    required this.bracketOk,
  });

  @override
  void paint(Canvas canvas, Size size) {
    var lo = double.infinity, hi = -double.infinity;
    for (var i = 0; i <= 200; i++) {
      final y = fn.f(fn.xMin + (fn.xMax - fn.xMin) * i / 200);
      lo = math.min(lo, y);
      hi = math.max(hi, y);
    }
    lo = math.min(lo, -0.5);
    hi = math.max(hi, 0.5);
    final pad = (hi - lo) * 0.08;
    final v = WorldView(size, fn.xMin, fn.xMax, lo - pad, hi + pad);
    paintWorldGrid(canvas, v, step: (hi - lo) > 12 ? 2 : 1);
    paintAxisTicks(canvas, v, step: (hi - lo) > 12 ? 2 : 1);

    if (bis != null) {
      final b0 = math.min(a, b), b1 = math.max(a, b);
      final col = bracketOk ? const Color(0xFF3DD6D0) : AppColors.wrong;
      final cur = bis!.isEmpty ? (b0, b1) : (bis!.last.na, bis!.last.nb);
      final r = Rect.fromPoints(
        v.toPx(Offset(cur.$1, v.y1)),
        v.toPx(Offset(cur.$2, v.y0)),
      );
      canvas.drawRect(r, Paint()..color = col.withValues(alpha: 0.13));
      for (final x in [cur.$1, cur.$2]) {
        canvas.drawLine(
          v.toPx(Offset(x, v.y0)),
          v.toPx(Offset(x, v.y1)),
          Paint()
            ..color = col.withValues(alpha: 0.8)
            ..strokeWidth = 1.5,
        );
      }
      for (var k = 0; k <= bis!.length && k < 14; k++) {
        final lo = k == 0 ? b0 : bis![k - 1].na,
            hi = k == 0 ? b1 : bis![k - 1].nb;
        final y = size.height - 10 - k * 6.0;
        canvas.drawLine(
          Offset(v.toPx(Offset(lo, 0)).dx, y),
          Offset(
            math.max(v.toPx(Offset(hi, 0)).dx, v.toPx(Offset(lo, 0)).dx + 1.5),
            y,
          ),
          Paint()
            ..color = col.withValues(
              alpha: 0.35 + 0.65 * (k / math.max(1, bis!.length)),
            )
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
      }
      if (bis!.isNotEmpty) {
        final s = bis!.last;
        paintGlowDot(
          canvas,
          v.toPx(Offset(s.c, 0)),
          const Color(0xFF3DD6D0),
          r: 5,
        );
        paintTag(
          canvas,
          'c = ${fixed(s.c, 6)}',
          v.toPx(Offset(s.c, 0)) + const Offset(6, -26),
          const Color(0xFF3DD6D0),
        );
      }
      paintTag(
        canvas,
        bracketOk
            ? 'width ${fmtNum((cur.$2 - cur.$1).abs(), 6)}'
            : 'no sign change in [a, b]',
        const Offset(12, 36),
        col,
      );
    }

    final path = Path();
    var started = false;
    for (var i = 0; i <= 300; i++) {
      final x = fn.xMin + (fn.xMax - fn.xMin) * i / 300;
      final p = v.toPx(Offset(x, fn.f(x)));
      if (!started) {
        path.moveTo(p.dx, p.dy);
        started = true;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    for (final r in fn.roots) {
      if (r >= fn.xMin && r <= fn.xMax) {
        canvas.drawCircle(
          v.toPx(Offset(r, 0)),
          4,
          Paint()..color = Colors.white38,
        );
      }
    }

    if (newton != null) {
      const amber = Color(0xFFFFC145);
      final xs = newton!;
      for (var k = 0; k < xs.length - 1; k++) {
        final x = xs[k], nx = xs[k + 1];
        final last = k == xs.length - 2;
        final p0 = v.toPx(Offset(x, 0)),
            p1 = v.toPx(Offset(x, fn.f(x))),
            p2 = v.toPx(Offset(nx, 0));
        paintDashedLine(
          canvas,
          p0,
          p1,
          Paint()
            ..color = amber.withValues(alpha: last ? 0.9 : 0.35)
            ..strokeWidth = 1.4,
        );
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = amber.withValues(alpha: last ? 1 : 0.35)
            ..strokeWidth = last ? 2.4 : 1.4,
        );
      }
      for (var k = 0; k < xs.length; k++) {
        final x = xs[k];
        if (x < v.x0 || x > v.x1) continue;
        paintGlowDot(
          canvas,
          v.toPx(Offset(x, 0)),
          amber,
          r: k == xs.length - 1 ? 5.5 : 3.5,
        );
      }
      final cur = xs.last;
      final label = 'x${_sub(xs.length - 1)} = ${fixed(cur, 6)}';
      final at = cur >= v.x0 && cur <= v.x1
          ? v.toPx(Offset(cur, 0)) + const Offset(6, 8)
          : const Offset(12, 36);
      paintTag(canvas, label, at, amber);
    }
  }

  static String _sub(int n) => n
      .toString()
      .split('')
      .map((c) => 'â‚€â‚â‚‚â‚ƒâ‚„â‚…â‚†â‚‡â‚ˆâ‚‰'[int.parse(c)])
      .join();

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class _ErrorPainter extends CustomPainter {
  final List<double> newton, bis;
  final int total;
  _ErrorPainter({required this.newton, required this.bis, required this.total});

  static const _top = 1.0, _bottom = -17.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.simBg);
    const left = 34.0, right = 10.0, top = 24.0, bottom = 18.0;
    final w = size.width - left - right, h = size.height - top - bottom;
    double y(double e) =>
        top +
        (_top -
                (math.log(math.max(e, 1e-17)) / math.ln10).clamp(
                  _bottom,
                  _top,
                )) /
            (_top - _bottom) *
            h;
    double x(int k) => left + k / total * w;
    for (final e in [0, -4, -8, -12, -16]) {
      final yy = y(math.pow(10, e).toDouble());
      canvas.drawLine(
        Offset(left, yy),
        Offset(size.width - right, yy),
        Paint()..color = AppColors.simGrid,
      );
      paintLabel(
        canvas,
        '1e${e == 0 ? '0' : 'âˆ’${-e}'}',
        Offset(2, yy - 7),
        color: Colors.white38,
        size: 9,
      );
    }
    paintLabel(
      canvas,
      'Error |xâ‚™ âˆ’ r| (log scale) vs iteration',
      const Offset(8, 5),
      color: Colors.white70,
      size: 10.5,
      weight: FontWeight.w700,
    );
    paintLabel(
      canvas,
      'n',
      Offset(size.width - 16, size.height - 15),
      color: Colors.white38,
      size: 10,
    );
    void series(List<double> errs, int start, Color c) {
      if (errs.isEmpty) return;
      final p = Path();
      for (var i = 0; i < errs.length; i++) {
        final o = Offset(x(i + start), y(errs[i]));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      for (var i = 0; i < errs.length; i++) {
        canvas.drawCircle(
          Offset(x(i + start), y(errs[i])),
          2.6,
          Paint()..color = c,
        );
      }
    }

    series(bis, 1, const Color(0xFF3DD6D0));
    series(newton, 0, const Color(0xFFFFC145));
    paintLabel(
      canvas,
      'â— Newton',
      Offset(size.width - 132, 5),
      color: const Color(0xFFFFC145),
      size: 10,
      weight: FontWeight.w700,
    );
    paintLabel(
      canvas,
      'â— Bisection',
      Offset(size.width - 76, 5),
      color: const Color(0xFF3DD6D0),
      size: 10,
      weight: FontWeight.w700,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
