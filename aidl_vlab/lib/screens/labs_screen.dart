import 'package:flutter/material.dart';

import '../data/experiments.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'experiment_screen.dart';

class LabsScreen extends StatefulWidget {
  const LabsScreen({super.key});
  @override
  State<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends State<LabsScreen> {
  String query = '';
  String filter = 'All';
  bool byPath = false;
  static const filters = ['All', 'Beginner', 'Intermediate', 'Advanced'];

  bool _match(Experiment e) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !e.title.toLowerCase().contains(q) &&
        !e.tagline.toLowerCase().contains(q) &&
        !e.keyTerms.any((k) => k.toLowerCase().contains(q))) {
      return false;
    }
    return switch (filter) {
      'Beginner' || 'Intermediate' || 'Advanced' => e.level == filter,
      _ => true,
    };
  }

  List<Widget> _pathSlivers(List<Experiment> list) => [
    for (final p in learningPaths)
      if (p.slugs.any((s) => list.contains(experimentBySlug[s])))
        SliverList.list(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Icon(p.icon, color: p.color, size: 20),
                  const SizedBox(width: 8),
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(p.level, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                ],
              ),
            ),
            for (final (i, s) in p.slugs.indexed)
              if (list.contains(experimentBySlug[s]))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: ExperimentCard(exp: experimentBySlug[s]!, order: i + 1),
                ),
          ],
        ),
    const SliverToBoxAdapter(child: SizedBox(height: 16)),
  ];

  @override
  Widget build(BuildContext context) {
    final list = experiments.where(_match).toList();
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(child: Text('Experiments', style: Theme.of(context).textTheme.headlineMedium)),
                  IconButton(
                    tooltip: byPath ? 'Show as list' : 'Group by learning path',
                    onPressed: () => setState(() => byPath = !byPath),
                    icon: Icon(byPath ? Icons.view_agenda_rounded : Icons.route_rounded, color: AppColors.maroon),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: 'Search ${experiments.length} labs, topics, terms…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.maroon, width: 1.6),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = filters[i];
                  final sel = f == filter;
                  return ChoiceChip(
                    label: Text(f),
                    selected: sel,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => filter = f),
                    selectedColor: AppColors.maroon,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(color: sel ? Colors.white : AppColors.maroon, fontWeight: FontWeight.w700, fontSize: 13),
                    side: BorderSide(color: sel ? AppColors.maroon : AppColors.maroon.withValues(alpha: 0.35)),
                  );
                },
              ),
            ),
          ),
          if (list.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded, size: 48, color: AppColors.muted),
                    SizedBox(height: 8),
                    Text('No labs match your search', style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            )
          else if (byPath)
            ..._pathSlivers(list)
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverList.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => FadeSlideIn(
                  index: i.clamp(0, 6),
                  child: ExperimentCard(exp: list[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ExperimentCard extends StatelessWidget {
  final Experiment exp;
  final int? order;
  const ExperimentCard({super.key, required this.exp, this.order});

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).of(exp.slug);
    return AppCard(
      onTap: () => openExperiment(context, exp, step: p.started && !p.completed ? p.lastStep : null),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ExperimentThumb(exp, size: 62, heroTag: 'thumb-${exp.slug}'),
              if (order != null)
                Positioned(
                  left: -6,
                  top: -6,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.ink,
                    child: Text(
                      '$order',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exp.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                ),
                const SizedBox(height: 2),
                Text(
                  exp.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    LevelPill(exp.level),
                    if (exp.code != null) Pill(exp.code!, color: AppColors.muted, icon: Icons.tag_rounded),
                    StatusText(fraction: p.fraction, completed: p.completed),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
