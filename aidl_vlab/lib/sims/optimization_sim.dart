import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'field.dart';
import 'math_kit.dart';
import 'sim_kit.dart';

class OptimizationSim extends StatefulWidget {
  const OptimizationSim({super.key});
  @override
  State<OptimizationSim> createState() => _OptimizationSimState();
}

typedef _F2 = double Function(double x, double y);
typedef _G2 = Offset Function(double x, double y);

class _Surface {
  final String name;
  final _F2 f;
  final _G2 grad;
  final double x0, x1, y0, y1;
  final double eta, alpha;
  final List<Offset> starts;
  final int maxSteps;
  final bool logScale;
  final String info;
  final Offset? minimum;
  const _Surface({
    required this.name,
    required this.f,
    required this.grad,
    required this.x0,
    required this.x1,
    required this.y0,
    required this.y1,
    required this.eta,
    required this.alpha,
    required this.starts,
    required this.maxSteps,
    required this.logScale,
    required this.info,
    this.minimum,
  });
}

const _tau = 2 * math.pi;

final _surfaces = <_Surface>[
  _Surface(
    name: 'Bowl',
    f: (x, y) => x * x + y * y,
    grad: (x, y) => Offset(2 * x, 2 * y),
    x0: -2,
    x1: 2,
    y0: -2,
    y1: 2,
    eta: 0.1,
    alpha: 0.1,
    starts: const [Offset(-1.6, 1.2)],
    maxSteps: 150,
    logScale: true,
    info: 'f = xÂ² + yÂ² is convex. H = diag(2, 2): both eigenvalues positive, so the origin is the single (global) minimum.',
    minimum: Offset.zero,
  ),
  _Surface(
    name: 'Saddle',
    f: (x, y) => x * x - y * y,
    grad: (x, y) => Offset(2 * x, -2 * y),
    x0: -2,
    x1: 2,
    y0: -2,
    y1: 2,
    eta: 0.05,
    alpha: 0.05,
    starts: const [Offset(-1.8, 0.02)],
    maxSteps: 150,
    logScale: false,
    info: 'f = xÂ² âˆ’ yÂ². H = diag(2, âˆ’2) has mixed signs, so the origin is a saddle, not a minimum. f is unbounded below along y.',
  ),
  _Surface(
    name: 'Rosenbrock',
    f: (x, y) => (1 - x) * (1 - x) + 100 * (y - x * x) * (y - x * x),
    grad: (x, y) =>
        Offset(-2 * (1 - x) - 400 * x * (y - x * x), 200 * (y - x * x)),
    x0: -2,
    x1: 2,
    y0: -1,
    y1: 3,
    eta: 0.0015,
    alpha: 0.05,
    starts: const [Offset(-1.5, 2)],
    maxSteps: 3000,
    logScale: true,
    info: 'Minimum at (1, 1) in a narrow curved valley. H(1, 1) has eigenvalues â‰ˆ 1001.6 and 0.40, so Îº â‰ˆ 2500 (badly conditioned).',
    minimum: Offset(1, 1),
  ),
  _Surface(
    name: 'Many minima',
    f: (x, y) =>
        20 + x * x - 10 * math.cos(_tau * x) + y * y - 10 * math.cos(_tau * y),
    grad: (x, y) => Offset(
      2 * x + 10 * _tau * math.sin(_tau * x),
      2 * y + 10 * _tau * math.sin(_tau * y),
    ),
    x0: -2.5,
    x1: 2.5,
    y0: -2.5,
    y1: 2.5,
    eta: 0.002,
    alpha: 0.05,
    starts: const [Offset(2.2, -1.8)],
    maxSteps: 600,
    logScale: true,
    info: 'Rastrigin function: a grid of local minima; the global minimum is at (0, 0). Non-convex, so no optimizer is guaranteed to find it.',
    minimum: Offset.zero,
  ),
];

enum _Opt { gd, momentum, adam }

extension on _Opt {
  String get label =>
      const ['Gradient descent', 'Momentum (Î² = 0.9)', 'Adam'][index];
  String get short => const ['GD', 'Momentum', 'Adam'][index];
  Color get color =>
      const [Color(0xFFFFC145), Color(0xFF3DD6D0), Color(0xFFFF5D73)][index];
}

class _Run {
  final _Opt opt;
  Offset p;
  Offset v = Offset.zero, m = Offset.zero, s = Offset.zero;
  int t = 0;
  bool escaped = false;
  final List<Offset> path;
  final List<double> loss;
  _Run(this.opt, this.p, double f0) : path = [p], loss = [f0];
}

class _OptimizationSimState extends State<OptimizationSim>
    with TickerProviderStateMixin, SimLoop {
  int si = 0;
  late double eta, alpha;
  List<Offset> starts = [];
  List<List<_Run>> runs = [];
  final Set<_Opt> visible = {..._Opt.values};
  int step = 0;
  double _acc = 0;
  final _rng = math.Random();

  _Surface get s => _surfaces[si];

  @override
  void initState() {
    super.initState();
    _load(0);
  }

  void _load(int i) {
    si = i;
    eta = s.eta;
    alpha = s.alpha;
    starts = [...s.starts];
    _resetRuns();
  }

  void _resetRuns() {
    running = false;
    step = 0;
    runs = [
      for (final p in starts)
        [for (final o in _Opt.values) _Run(o, p, s.f(p.dx, p.dy))],
    ];
  }

  void _stepAll() {
    if (step >= s.maxSteps) return;
    step++;
    for (final group in runs) {
      for (final r in group) {
        if (r.escaped) continue;
        final g = s.grad(r.p.dx, r.p.dy);
        r.t++;
        switch (r.opt) {
          case _Opt.gd:
            r.p -= g * eta;
          case _Opt.momentum:
            r.v = r.v * 0.9 - g * eta;
            r.p += r.v;
          case _Opt.adam:
            const b1 = 0.9, b2 = 0.999, eps = 1e-8;
            r.m = r.m * b1 + g * (1 - b1);
            r.s = r.s * b2 + Offset(g.dx * g.dx, g.dy * g.dy) * (1 - b2);
            final c1 = 1 - math.pow(b1, r.t), c2 = 1 - math.pow(b2, r.t);
            final mh = r.m / c1.toDouble();
            final sh = r.s / c2.toDouble();
            r.p -=
                Offset(
                  mh.dx / (math.sqrt(sh.dx) + eps),
                  mh.dy / (math.sqrt(sh.dy) + eps),
                ) *
                alpha;
        }
        final w = s.x1 - s.x0, h = s.y1 - s.y0;
        if (!r.p.dx.isFinite ||
            !r.p.dy.isFinite ||
            r.p.dx < s.x0 - w * 0.25 ||
            r.p.dx > s.x1 + w * 0.25 ||
            r.p.dy < s.y0 - h * 0.25 ||
            r.p.dy > s.y1 + h * 0.25) {
          r.escaped = true;
          continue;
        }
        r.path.add(r.p);
        r.loss.add(s.f(r.p.dx, r.p.dy));
      }
    }
  }

  bool get _allDone =>
      step >= s.maxSteps || runs.every((g) => g.every((r) => r.escaped));

  @override
  void tick(double dt) {
    _acc += dt * s.maxSteps / 4;
    setState(() {
      while (_acc >= 1) {
        _acc -= 1;
        _stepAll();
      }
      if (_allDone) running = false;
    });
  }

  void _addStart(Offset local, Size size) {
    final w = WorldView(size, s.x0, s.x1, s.y0, s.y1).toWorld(local);
    setState(() {
      if (step > 0 || starts.length >= 5) {
        if (starts.length >= 5) starts = [];
      }
      starts = [...starts, w];
      _resetRuns();
    });
  }

  void _randomStarts() => setState(() {
    starts = [
      for (var i = 0; i < 5; i++)
        Offset(
          s.x0 + (0.08 + 0.84 * _rng.nextDouble()) * (s.x1 - s.x0),
          s.y0 + (0.08 + 0.84 * _rng.nextDouble()) * (s.y1 - s.y0),
        ),
    ];
    _resetRuns();
  });

  String _status(_Run r) {
    if (r.escaped) return 'escaped';
    final g = s.grad(r.p.dx, r.p.dy).distance;
    if (g < 1e-3) {
      final m = s.minimum;
      if (m != null && (r.p - m).distance < 0.02) return 'global min';
      if (s.name == 'Saddle') return 'at saddle';
      return 'local min';
    }
    return step >= s.maxSteps ? 'still moving' : 'moving';
  }

  @override
  Widget build(BuildContext context) {
    final first = runs.isEmpty ? <_Run>[] : runs.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimPanel(
          aspectRatio: 1,
          caption: '${s.name} Â· tap to add start points (max 5)',
          child: LayoutBuilder(
            builder: (context, c) {
              final size = c.biggest;
              return SimTouch(
                onDown: (p) => _addStart(p, size),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: _FieldPainter(si)),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PathsPainter(s, runs, visible),
                      ),
                    ),
                  ],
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
            if (!running && _allDone) _resetRuns();
            running = !running;
          }),
          onStep: () => setState(_stepAll),
          onReset: () => setState(_resetRuns),
          extra: [
            SimButton(
              icon: Icons.casino_rounded,
              label: '5 random starts',
              onTap: _randomStarts,
            ),
            SimButton(
              icon: Icons.restart_alt_rounded,
              label: 'Default start',
              onTap: () => setState(() {
                starts = [...s.starts];
                _resetRuns();
              }),
            ),
          ],
        ),
        const SimLabel('Surface'),
        SegmentPicker<int>(
          items: [
            for (var i = 0; i < _surfaces.length; i++)
              (i, _surfaces[i].name, null),
          ],
          value: si,
          onChanged: (v) => setState(() => _load(v)),
        ),
        const SizedBox(height: 8),
        HintBanner(s.info, icon: Icons.info_outline_rounded),
        const SimLabel('Optimizers shown'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in _Opt.values)
              FilterChip(
                selected: visible.contains(o),
                onSelected: (on) =>
                    setState(() => on ? visible.add(o) : visible.remove(o)),
                showCheckmark: false,
                avatar: CircleAvatar(backgroundColor: o.color, radius: 6),
                label: Text(o.label),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                selectedColor: AppColors.blush,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: visible.contains(o)
                      ? AppColors.maroon
                      : AppColors.line,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SimSlider(
          label: 'Î· (GD, mom.)',
          value: math.log(eta) / math.ln10,
          min: -4,
          max: -0.5,
          divisions: 70,
          format: (v) => _fmtRate(math.pow(10, v).toDouble()),
          onChanged: (v) => setState(() {
            eta = math.pow(10, v).toDouble();
            _resetRuns();
          }),
        ),
        SimSlider(
          label: 'Î± (Adam)',
          value: math.log(alpha) / math.ln10,
          min: -3,
          max: -0.5,
          divisions: 50,
          format: (v) => _fmtRate(math.pow(10, v).toDouble()),
          onChanged: (v) => setState(() {
            alpha = math.pow(10, v).toDouble();
            _resetRuns();
          }),
        ),
        const SizedBox(height: 6),
        MetricRow([
          Metric('Step', '$step / ${s.maxSteps}', color: AppColors.ink),
          Metric('Start points', '${starts.length}', color: AppColors.ink),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomPaint(painter: _LossPainter(s, first, visible)),
          ),
        ),
        const SizedBox(height: 10),
        if (first.isNotEmpty)
          _ResultTable(runs: first, status: _status, visible: visible, f: s.f),
      ],
    );
  }

  static String _fmtRate(double v) =>
      v >= 0.01 ? v.toStringAsFixed(2) : v.toStringAsFixed(4);
}

class _ResultTable extends StatelessWidget {
  final List<_Run> runs;
  final String Function(_Run) status;
  final Set<_Opt> visible;
  final _F2 f;
  const _ResultTable({
    required this.runs,
    required this.status,
    required this.visible,
    required this.f,
  });
  @override
  Widget build(BuildContext context) {
    const head = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 12,
      color: AppColors.maroon,
    );
    const cell = TextStyle(
      fontSize: 12.5,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.3),
          1: FlexColumnWidth(1.6),
          2: FlexColumnWidth(1.2),
          3: FlexColumnWidth(1.2),
        },
        children: [
          const TableRow(
            children: [
              Text('First start', style: head),
              Text('(x, y)', style: head),
              Text('f(x, y)', style: head),
              Text('Status', style: head),
            ],
          ),
          for (final r in runs)
            if (visible.contains(r.opt))
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        CircleAvatar(backgroundColor: r.opt.color, radius: 5),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            r.opt.short,
                            style: cell.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      r.escaped
                          ? 'left the plot'
                          : '(${fixed(r.p.dx, 3)}, ${fixed(r.p.dy, 3)})',
                      style: cell,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      r.escaped ? 'â€”' : _fmtF(f(r.p.dx, r.p.dy)),
                      style: cell,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      status(r),
                      style: cell.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  static String _fmtF(double v) => v.abs() >= 0.001 || v == 0
      ? fixed(v, 4)
      : v.toStringAsExponential(1).replaceFirst('-', 'âˆ’');
}

class _FieldPainter extends CustomPainter {
  final int si;
  _FieldPainter(this.si);

  @override
  void paint(Canvas canvas, Size size) {
    final s = _surfaces[si];
    const n = 64;
    double val(double x, double y) {
      final f = s.f(s.x0 + x * (s.x1 - s.x0), s.y0 + y * (s.y1 - s.y0));
      return s.logScale ? math.log(f + 1e-2) : f;
    }

    var lo = double.infinity, hi = -double.infinity;
    for (var j = 0; j <= n; j++) {
      for (var i = 0; i <= n; i++) {
        final v = val(i / n, j / n);
        lo = math.min(lo, v);
        hi = math.max(hi, v);
      }
    }
    paintField(canvas, size, n, (x, y) {
      final t = ((val(x, y) - lo) / (hi - lo)).clamp(0.0, 1.0);
      final band = ((t * 14) % 1) < 0.07 ? 0.1 : 0.0;
      return magma(0.08 + t * 0.82 + band);
    });
    final v = WorldView(size, s.x0, s.x1, s.y0, s.y1);
    final ax = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(v.toPx(Offset(s.x0, 0)), v.toPx(Offset(s.x1, 0)), ax);
    canvas.drawLine(v.toPx(Offset(0, s.y0)), v.toPx(Offset(0, s.y1)), ax);
    if (s.minimum != null)
      paintStar(canvas, v.toPx(s.minimum!), 6, Colors.white);
    paintLabel(
      canvas,
      'x â†’',
      Offset(size.width - 28, v.toPx(Offset(0, 0)).dy + 4),
      color: Colors.white38,
      size: 10,
    );
    paintLabel(
      canvas,
      'y',
      Offset(v.toPx(Offset.zero).dx + 6, 30),
      color: Colors.white38,
      size: 10,
    );
  }

  @override
  bool shouldRepaint(_FieldPainter o) => o.si != si;
}

class _PathsPainter extends CustomPainter {
  final _Surface s;
  final List<List<_Run>> runs;
  final Set<_Opt> visible;
  _PathsPainter(this.s, this.runs, this.visible);

  @override
  void paint(Canvas canvas, Size size) {
    final v = WorldView(size, s.x0, s.x1, s.y0, s.y1);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final group in runs) {
      for (final r in group) {
        if (!visible.contains(r.opt) || r.path.length < 2) continue;
        final p = Path();
        final stride = math.max(1, r.path.length ~/ 1500);
        final first = v.toPx(r.path.first);
        p.moveTo(first.dx, first.dy);
        for (var i = stride; i < r.path.length; i += stride) {
          final q = v.toPx(r.path[i]);
          p.lineTo(q.dx, q.dy);
        }
        final last = v.toPx(r.path.last);
        p.lineTo(last.dx, last.dy);
        canvas.drawPath(
          p,
          Paint()
            ..color = r.opt.color.withValues(alpha: 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeJoin = StrokeJoin.round,
        );
        if (!r.escaped) paintGlowDot(canvas, last, r.opt.color, r: 4.5);
      }
    }
    for (final (i, group) in runs.indexed) {
      if (group.isEmpty) continue;
      final p = v.toPx(group.first.path.first);
      canvas.drawCircle(p, 6, Paint()..color = Colors.black54);
      canvas.drawCircle(
        p,
        6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      paintLabel(
        canvas,
        '${i + 1}',
        p + const Offset(8, -16),
        color: Colors.white,
        size: 11,
        weight: FontWeight.w800,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class _LossPainter extends CustomPainter {
  final _Surface s;
  final List<_Run> runs;
  final Set<_Opt> visible;
  _LossPainter(this.s, this.runs, this.visible);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.simBg);
    const left = 40.0, right = 10.0, top = 24.0, bottom = 16.0;
    final w = size.width - left - right, h = size.height - top - bottom;
    double tr(double f) =>
        s.logScale ? math.log(math.max(f, 1e-10)) / math.ln10 : f;
    var lo = double.infinity, hi = -double.infinity;
    for (final r in runs) {
      if (!visible.contains(r.opt)) continue;
      for (final l in r.loss) {
        final v = tr(l);
        lo = math.min(lo, v);
        hi = math.max(hi, v);
      }
    }
    paintLabel(
      canvas,
      s.logScale ? 'f vs iteration (log scale)' : 'f vs iteration',
      const Offset(8, 5),
      color: Colors.white70,
      size: 10.5,
      weight: FontWeight.w700,
    );
    if (!lo.isFinite || !hi.isFinite) return;
    if (hi - lo < 1e-6) {
      hi += 0.5;
      lo -= 0.5;
    }
    double py(double v) => top + (1 - (tr(v) - lo) / (hi - lo)) * h;
    double px(int k) => left + k / s.maxSteps * w;
    for (var i = 0; i <= 2; i++) {
      final yy = top + h * i / 2;
      canvas.drawLine(
        Offset(left, yy),
        Offset(size.width - right, yy),
        Paint()..color = AppColors.simGrid,
      );
      final val = hi - (hi - lo) * i / 2;
      paintLabel(
        canvas,
        s.logScale
            ? '1e${val.round()}'.replaceFirst('-', 'âˆ’')
            : fmtNum(val, 1),
        Offset(2, yy - 7),
        color: Colors.white38,
        size: 9,
      );
    }
    for (final r in runs) {
      if (!visible.contains(r.opt) || r.loss.length < 2) continue;
      final p = Path()..moveTo(px(0), py(r.loss.first));
      final stride = math.max(1, r.loss.length ~/ 600);
      for (var k = stride; k < r.loss.length; k += stride) {
        p.lineTo(px(k), py(r.loss[k]));
      }
      p.lineTo(px(r.loss.length - 1), py(r.loss.last));
      canvas.drawPath(
        p,
        Paint()
          ..color = r.opt.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
