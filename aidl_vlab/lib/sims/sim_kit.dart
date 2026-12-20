import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';

/// Dark, rounded canvas panel that all simulations draw into.
class SimPanel extends StatelessWidget {
  final Widget child;
  final double aspectRatio;
  final String? caption;
  final List<Widget> overlay;
  const SimPanel({
    super.key,
    required this.child,
    this.aspectRatio = 1,
    this.caption,
    this.overlay = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF161C33), AppColors.simBg],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(child: child),
            if (caption != null)
              Positioned(
                left: 12,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    caption!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ...overlay,
          ],
        ),
      ),
    );
  }
}

/// Primary control row: play/pause, step, reset + optional extra widgets.
class SimControls extends StatelessWidget {
  final bool running;
  final VoidCallback? onPlay;
  final VoidCallback? onStep;
  final VoidCallback onReset;
  final String playLabel;
  final List<Widget> extra;
  const SimControls({
    super.key,
    required this.running,
    required this.onPlay,
    this.onStep,
    required this.onReset,
    this.playLabel = 'Train',
    this.extra = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (onPlay != null)
          FilledButton.icon(
            onPressed: onPlay,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(running),
              ),
            ),
            label: Text(running ? 'Pause' : playLabel),
          ),
        if (onStep != null)
          _RoundBtn(
            icon: Icons.skip_next_rounded,
            label: 'Step',
            onTap: onStep!,
          ),
        _RoundBtn(
          icon: Icons.restart_alt_rounded,
          label: 'Reset',
          onTap: onReset,
        ),
        ...extra,
      ],
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _RoundBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        side: const BorderSide(color: AppColors.line, width: 1.2),
        foregroundColor: AppColors.ink,
        backgroundColor: Colors.white,
      ),
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }
}

class SimButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const SimButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) =>
      _RoundBtn(icon: icon, label: label, onTap: onTap);
}

class SimSlider extends StatelessWidget {
  final String label;
  final double value, min, max;
  final int? divisions;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  const SimSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.format,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 104,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
        Container(
          width: 54,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.blush,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            format(value),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.maroon,
              fontSize: 13,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class SegmentPicker<T> extends StatelessWidget {
  final List<(T, String, Color?)> items;
  final T value;
  final ValueChanged<T> onChanged;
  const SegmentPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (v, label, color) in items)
          ChoiceChip(
            selected: v == value,
            onSelected: (_) => onChanged(v),
            showCheckmark: false,
            avatar: color == null
                ? null
                : CircleAvatar(backgroundColor: color, radius: 6),
            label: Text(label),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: v == value ? AppColors.maroon : AppColors.ink,
              fontSize: 13,
            ),
            selectedColor: AppColors.blush,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: v == value ? AppColors.maroon : AppColors.line,
            ),
          ),
      ],
    );
  }
}

class Metric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const Metric(
    this.label,
    this.value, {
    super.key,
    this.color = AppColors.maroon,
  });
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Text(
                value,
                key: ValueKey(value),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MetricRow extends StatelessWidget {
  final List<Metric> metrics;
  const MetricRow(this.metrics, {super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          metrics[i],
        ],
      ],
    );
  }
}

/// Small line chart for loss/metric history.
class Sparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final String label;
  final double height;
  const Sparkline({
    super.key,
    required this.values,
    this.color = AppColors.maroon,
    this.label = 'Loss',
    this.height = 86,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (values.isNotEmpty)
                Text(
                  values.last.toStringAsFixed(4),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _SparkPainter(values, color),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> v;
  final Color color;
  _SparkPainter(this.v, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (v.length < 2) return;
    final maxV = v.reduce(math.max);
    final minV = v.reduce(math.min);
    final range = (maxV - minV).abs() < 1e-9 ? 1.0 : maxV - minV;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height - (v[i] - minV) / range * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter o) => true;
}

class HintBanner extends StatelessWidget {
  final String text;
  final IconData icon;
  const HintBanner(this.text, {super.key, this.icon = Icons.touch_app_rounded});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.tipBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.tip, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF174EA6),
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

/// Mixin providing a frame loop with delta-time for animated simulations.
mixin SimLoop<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T> {
  Ticker? _ticker;
  Duration _last = Duration.zero;
  bool running = false;

  /// Called every frame while running, with seconds since last frame.
  void tick(double dt);

  /// Called every frame regardless of [running] â€” for ambient animation.
  bool get alwaysAnimate => false;

  void startLoop() {
    _ticker ??= createTicker((elapsed) {
      final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _last = elapsed;
      if (running || alwaysAnimate) {
        tick(dt);
      }
    })..start();
  }

  void toggleRun() => setState(() => running = !running);

  @override
  void initState() {
    super.initState();
    startLoop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}

// â”€â”€ Painting helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

void paintGrid(Canvas canvas, Size size, {int divisions = 10}) {
  final p = Paint()
    ..color = AppColors.simGrid
    ..strokeWidth = 1;
  for (var i = 1; i < divisions; i++) {
    final x = size.width * i / divisions;
    final y = size.height * i / divisions;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
}

void paintGlowDot(
  Canvas canvas,
  Offset c,
  Color color, {
  double r = 6,
  bool ring = false,
}) {
  canvas.drawCircle(c, r * 2.2, Paint()..color = color.withValues(alpha: 0.18));
  canvas.drawCircle(c, r, Paint()..color = color);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4,
  );
  if (ring) {
    canvas.drawCircle(
      c,
      r + 5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }
}

void paintLabel(
  Canvas canvas,
  String text,
  Offset at, {
  Color color = Colors.white70,
  double size = 11,
  FontWeight weight = FontWeight.w600,
  bool center = false,
  Color? bg,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: size, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final o = center ? at - Offset(tp.width / 2, tp.height / 2) : at;
  if (bg != null) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 4, o.dy - 2, tp.width + 8, tp.height + 4),
        const Radius.circular(5),
      ),
      Paint()..color = bg,
    );
  }
  tp.paint(canvas, o);
}

void paintStar(Canvas canvas, Offset c, double r, Color color) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final rr = i.isEven ? r : r * 0.45;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  path.close();
  canvas.drawCircle(c, r * 1.9, Paint()..color = color.withValues(alpha: 0.22));
  canvas.drawPath(path, Paint()..color = color);
  canvas.drawPath(
    path,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round,
  );
}

Color lerpClass(Color a, Color b, double t) => Color.lerp(a, b, t.clamp(0, 1))!;

double sigmoid(double z) => 1 / (1 + math.exp(-z));

/// Maps between normalised [0,1]Â² data space and canvas pixels.
class PlotSpace {
  final Size size;
  const PlotSpace(this.size);
  Offset toPx(Offset d) => Offset(d.dx * size.width, (1 - d.dy) * size.height);
  Offset toData(Offset px) => Offset(
    (px.dx / size.width).clamp(0.0, 1.0),
    (1 - px.dy / size.height).clamp(0.0, 1.0),
  );
}

/// Pan recogniser that claims the pointer immediately, so dragging on a
/// simulation canvas never scrolls the surrounding page.
class _ImmediatePan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class SimTouch extends StatelessWidget {
  final void Function(Offset local)? onDown;
  final void Function(Offset local)? onMove;
  final VoidCallback? onUp;
  final Widget child;
  const SimTouch({
    super.key,
    this.onDown,
    this.onMove,
    this.onUp,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        _ImmediatePan: GestureRecognizerFactoryWithHandlers<_ImmediatePan>(
          _ImmediatePan.new,
          (r) => r
            ..onDown = (d) {
              onDown?.call(d.localPosition);
            }
            ..onUpdate = (d) {
              onMove?.call(d.localPosition);
            }
            ..onEnd = (_) {
              onUp?.call();
            }
            ..onCancel = () {
              onUp?.call();
            },
        ),
      },
      child: child,
    );
  }
}
