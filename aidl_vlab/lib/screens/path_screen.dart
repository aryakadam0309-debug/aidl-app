import 'package:flutter/material.dart';

import '../data/experiments.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';

class PathScreen extends StatelessWidget {
  final LearningPath path;
  const PathScreen({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final prog = state.pathProgress(path);
    final labs = path.slugs.map((s) => experimentBySlug[s]!).toList();
    final next = labs.firstWhere((e) => !state.of(e.slug).completed, orElse: () => labs.first);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: path.color,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(path.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [path.color, Color.lerp(path.color, Colors.black, 0.35)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(right: -20, bottom: -30, child: Icon(path.icon, size: 200, color: Colors.white.withValues(alpha: 0.12))),
                    Positioned(
                      left: 20,
                      bottom: 62,
                      right: 20,
                      child: Row(
                        children: [
                          ProgressRing(
                            value: prog,
                            size: 58,
                            stroke: 6,
                            color: Colors.white,
                            track: Colors.white24,
                            child: Text(
                              '${(prog * 100).round()}%',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              '${path.blurb}\n${labs.length} labs · ${path.level}',
                              style: const TextStyle(color: Colors.white, height: 1.4, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverList.list(
              children: [
                for (var i = 0; i < labs.length; i++)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 36,
                          child: Column(
                            children: [
                              Container(width: 2, height: 14, color: i == 0 ? Colors.transparent : AppColors.line),
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: state.of(labs[i].slug).completed ? path.color : Colors.white,
                                  border: Border.all(color: path.color, width: 2),
                                ),
                                alignment: Alignment.center,
                                child: state.of(labs[i].slug).completed
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                                    : Text(
                                        '${i + 1}',
                                        style: TextStyle(color: path.color, fontWeight: FontWeight.w800),
                                      ),
                              ),
                              Expanded(child: Container(width: 2, color: i == labs.length - 1 ? Colors.transparent : AppColors.line)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppCard(
                              onTap: () => openExperiment(context, labs[i]),
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  ExperimentThumb(labs[i], size: 46),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(labs[i].title, style: const TextStyle(fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 4),
                                        StatusText(fraction: state.of(labs[i].slug).fraction, completed: state.of(labs[i].slug).completed),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: prog >= 1 ? const Color(0xFFFFF8E1) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: prog >= 1 ? AppColors.gold : AppColors.line, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Icon(prog >= 1 ? Icons.workspace_premium_rounded : Icons.lock_outline_rounded, color: AppColors.gold, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          prog >= 1
                              ? 'Certificate unlocked! View it in Progress.'
                              : 'Finish all ${labs.length} labs to earn the ${path.name} certificate.',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () => openExperiment(context, next),
            child: Text(prog >= 1 ? 'Review path' : 'Continue: ${next.shortTitle} →'),
          ),
        ),
      ),
    );
  }
}
