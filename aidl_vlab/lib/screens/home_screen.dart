import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/experiments.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';
import 'path_screen.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cont = state.continueExperiment;
    final byte = dailyBytes[DateTime.now().day % dailyBytes.length];
    final ts = MediaQuery.textScalerOf(context);
    final pathRowHeight = 110 + ts.scale(80);
    final unitRowHeight = 116 + ts.scale(96);
    final hour = DateTime.now().hour;
    final greet = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$greet,', style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                      Text('Hi there 👋', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
                const _Avatar(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Continue card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FadeSlideIn(
              child: cont != null
                  ? _ContinueCard(exp: cont, progress: state.of(cont.slug))
                  : _StartCard(exp: experiments.first, onTap: () => openExperiment(context, experiments.first)),
            ),
          ),
          // Quick stats
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                _Stat('${experiments.length}', 'Experiments', Icons.science_rounded, AppColors.maroon),
                const SizedBox(width: 10),
                _Stat(
                  '${experiments.fold<int>(0, (n, e) => n + e.preTest.length + e.postTest.length)}',
                  'Questions',
                  Icons.quiz_rounded,
                  AppColors.tip,
                ),
                const SizedBox(width: 10),
                _Stat('Free', 'No login needed', Icons.lock_open_rounded, AppColors.right),
              ],
            ),
          ),
          SectionHeader('Learning paths', action: 'All labs', onAction: () => AppShell.switchTab(context, 1)),
          SizedBox(
            height: pathRowHeight,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: learningPaths.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => FadeSlideIn(
                index: i,
                child: _PathCard(path: learningPaths[i]),
              ),
            ),
          ),
          const SectionHeader('Daily AI byte'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _ByteCard(title: byte.$1, body: byte.$2),
          ),
          const SectionHeader('How every lab works'),
          const _SevenSteps(),
          SectionHeader(
            learningPaths.first.name,
            action: 'View path',
            onAction: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PathScreen(path: learningPaths.first))),
          ),
          SizedBox(
            height: unitRowHeight,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: learningPaths.first.slugs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _PopularCard(exp: experimentBySlug[learningPaths.first.slugs[i]]!),
            ),
          ),
          const SizedBox(height: 24),
          const _Footer(),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [AppColors.maroonLight, AppColors.maroon]),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.person_rounded, color: Colors.white),
        ),
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cream, width: 2.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContinueCard extends StatefulWidget {
  final Experiment exp;
  final LabProgress progress;
  const _ContinueCard({required this.exp, required this.progress});
  @override
  State<_ContinueCard> createState() => _ContinueCardState();
}

class _ContinueCardState extends State<_ContinueCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    return Pressable(
      onTap: () => openExperiment(context, widget.exp, step: p.lastStep),
      child: Container(
        height: 172,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFB71C1C), AppColors.maroon, AppColors.maroonDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: AppColors.maroon.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => CustomPaint(painter: _NeuralBgPainter(_c.value)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                    child: const Text(
                      'CONTINUE',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${widget.exp.shortTitle} · ${p.lastStep.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Step ${p.lastStep.index + 1} of 7 · ${widget.exp.label}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedBar(value: p.fraction, color: AppColors.gold, track: Colors.white24, height: 9),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${(p.fraction * 100).round()}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded, color: AppColors.maroon, size: 26),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NeuralBgPainter extends CustomPainter {
  final double t;
  _NeuralBgPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(8);
    final nodes = List.generate(14, (i) {
      final bx = size.width * (0.45 + r.nextDouble() * 0.6);
      final by = size.height * r.nextDouble();
      final ph = r.nextDouble() * math.pi * 2;
      return Offset(bx + math.cos(t * math.pi * 2 + ph) * 8, by + math.sin(t * math.pi * 2 + ph) * 8);
    });
    final lp = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..strokeWidth = 1;
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        if ((nodes[i] - nodes[j]).distance < size.width * 0.22) canvas.drawLine(nodes[i], nodes[j], lp);
      }
    }
    for (final n in nodes) {
      canvas.drawCircle(n, 3, Paint()..color = Colors.white.withValues(alpha: 0.18));
    }
  }

  @override
  bool shouldRepaint(_NeuralBgPainter o) => o.t != t;
}

class _StartCard extends StatelessWidget {
  final Experiment exp;
  final VoidCallback onTap;
  const _StartCard({required this.exp, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: AppColors.maroon,
      border: Border.all(color: AppColors.maroon),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start your first experiment',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text('${exp.label} · ${exp.shortTitle}', style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _Stat(this.value, this.label, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  final LearningPath path;
  const _PathCard({required this.path});
  @override
  Widget build(BuildContext context) {
    final prog = AppScope.of(context).pathProgress(path);
    return Pressable(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PathScreen(path: path))),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: path.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Icon(path.icon, color: path.color),
                ),
                const Spacer(),
                ProgressRing(
                  value: prog,
                  size: 40,
                  stroke: 4.5,
                  color: path.color,
                  child: Text('${(prog * 100).round()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              path.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: Text(
                path.blurb,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.3),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < path.slugs.length; i++) ...[
                  if (i > 0) Expanded(child: Container(height: 2, color: AppColors.line)),
                  _Dot(done: AppScope.of(context).of(path.slugs[i]).completed, color: path.color),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${path.slugs.length} labs · ${path.level}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool done;
  final Color color;
  const _Dot({required this.done, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: done ? color : Colors.white,
      border: Border.all(color: done ? color : AppColors.line, width: 2),
    ),
  );
}

class _ByteCard extends StatelessWidget {
  final String title, body;
  const _ByteCard({required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFE8F0FE), Color(0xFFF3E8FD)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.lightbulb_rounded, color: AppColors.tip),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF174EA6)),
                ),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SevenSteps extends StatelessWidget {
  const _SevenSteps();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: LabStep.values.length,
        separatorBuilder: (_, _) => const Center(child: Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 18)),
        itemBuilder: (context, i) {
          final s = LabStep.values[i];
          final hl = s == LabStep.simulation;
          return Container(
            width: 96,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: hl ? AppColors.maroon : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: hl ? AppColors.maroon : AppColors.blush, width: 1.4),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: hl ? Colors.white : AppColors.blush,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.maroon),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.label,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: hl ? Colors.white : AppColors.maroon),
                  ),
                  Text(s.hint, maxLines: 1, style: TextStyle(fontSize: 10, color: hl ? Colors.white70 : AppColors.muted)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PopularCard extends StatelessWidget {
  final Experiment exp;
  const _PopularCard({required this.exp});
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openExperiment(context, exp),
      child: Container(
        width: 168,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 96,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: exp.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Stack(
                children: [
                  Positioned(right: -12, bottom: -14, child: Icon(exp.icon, size: 92, color: Colors.white.withValues(alpha: 0.22))),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(exp.icon, color: Colors.white, size: 30),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exp.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Text(
                        exp.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.3),
                      ),
                    ),
                    Text(
                      [exp.code, exp.level].whereType<String>().join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.maroon),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'AI-DL Virtual Lab · Sardar Patel Institute of Technology',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
