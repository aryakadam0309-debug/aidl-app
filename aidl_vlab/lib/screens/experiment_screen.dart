import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/experiments.dart';
import '../data/models.dart';
import '../sims/sim_registry.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/quiz.dart';

void openExperiment(BuildContext context, Experiment exp, {LabStep? step}) {
  Navigator.of(context).push(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) =>
          ExperimentScreen(exp: exp, initialStep: step ?? LabStep.aim),
      transitionsBuilder: (_, a, _, child) {
        final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class ExperimentScreen extends StatefulWidget {
  final Experiment exp;
  final LabStep initialStep;
  const ExperimentScreen({
    super.key,
    required this.exp,
    this.initialStep = LabStep.aim,
  });
  @override
  State<ExperimentScreen> createState() => _ExperimentScreenState();
}

class _ExperimentScreenState extends State<ExperimentScreen> {
  late LabStep step = widget.initialStep;
  final _scroll = ScrollController();
  final _stepScroll = ScrollController();
  bool quizDone = false;
  final _opened = DateTime.now();
  AppState? _appState;

  Experiment get exp => widget.exp;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appState = AppScope.read(context);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppScope.read(context).open(exp.slug, step);
        _scrollStepIntoView();
      }
    });
  }

  @override
  void dispose() {
    _appState?.logStudy(DateTime.now().difference(_opened));
    _scroll.dispose();
    _stepScroll.dispose();
    super.dispose();
  }

  void _scrollStepIntoView() {
    if (!_stepScroll.hasClients) return;
    final target = (step.index * 104.0 - 120).clamp(
      0.0,
      _stepScroll.position.maxScrollExtent,
    );
    _stepScroll.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _goTo(LabStep s) {
    if (!mounted) return;
    setState(() {
      step = s;
      quizDone = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppScope.read(context).open(exp.slug, s);
        if (_scroll.hasClients) _scroll.jumpTo(0);
        _scrollStepIntoView();
      }
    });
  }

  void _next() {
    final state = AppScope.read(context);
    if (step != LabStep.preTest && step != LabStep.postTest)
      state.completeStep(exp.slug, step);
    if (step == LabStep.references) {
      state.completeStep(exp.slug, step);
      _celebrate();
      return;
    }
    _goTo(LabStep.values[step.index + 1]);
  }

  void _celebrate() {
    showDialog(
      context: context,
      builder: (ctx) => _CompletionDialog(
        exp: exp,
        done: AppScope.read(context).of(exp.slug).completed,
      ),
    );
  }

  void _snack(String msg, {IconData icon = Icons.check_circle_rounded}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(msg)),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.of(exp.slug);
    final isQuiz = step == LabStep.preTest || step == LabStep.postTest;
    final isLast = step == LabStep.references;

    return Scaffold(
      body: Column(
        children: [
          _Header(exp: exp, step: step),
          _StepRail(
            controller: _stepScroll,
            current: step,
            done: p.done,
            onTap: _goTo,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).animate(a),
                  child: c,
                ),
              ),
              child: SingleChildScrollView(
                key: ValueKey(step),
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: _content(state, p),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                if (step.index > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: OutlinedButton(
                      onPressed: () => _goTo(LabStep.values[step.index - 1]),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(56, 52),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                Expanded(
                  child: isQuiz && !quizDone
                      ? TextButton(
                          onPressed: _next,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 52),
                          ),
                          child: Text(
                            'Skip to ${LabStep.values[step.index + 1].label} ',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : FilledButton(
                          onPressed: _next,
                          child: Text(
                            isLast
                                ? 'Finish lab'
                                : 'Next: ${LabStep.values[step.index + 1].label} ',
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(AppState state, LabProgress p) {
    switch (step) {
      case LabStep.aim:
        return _AimView(exp: exp);
      case LabStep.theory:
        return _TheoryView(exp: exp);
      case LabStep.preTest:
        return QuizView(
          key: const ValueKey('pre'),
          title: 'Pre-test',
          questions: exp.preTest,
          graded: false,
          onFinished: (_) {
            state.completeStep(exp.slug, LabStep.preTest);
            setState(() => quizDone = true);
          },
        );
      case LabStep.procedure:
        return _ProcedureView(exp: exp);
      case LabStep.simulation:
        return _SimView(exp: exp, onHelp: () => _showHelp(context));
      case LabStep.postTest:
        return QuizView(
          key: const ValueKey('post'),
          title: 'Post-test',
          questions: exp.postTest,
          graded: true,
          bestScore: p.bestPost,
          onFinished: (s) {
            state.recordPostTest(exp.slug, s);
            setState(() => quizDone = true);
          },
        );
      case LabStep.references:
        return _ReferencesView(
          exp: exp,
          onSubmit: () => _snack('Thanks for your feedback!'),
        );
    }
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, c) => ListView(
          controller: c,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              'How to use this simulation',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _ProcedureList(exp.procedure),
          ],
        ),
      ),
    );
  }
}

//  Header & rail

class _Header extends StatelessWidget {
  final Experiment exp;
  final LabStep step;
  const _Header({required this.exp, required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFB71C1C), AppColors.maroon, AppColors.maroonDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 14),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              Hero(
                tag: 'thumb-${exp.slug}',
                child: ExperimentThumb(exp, size: 40),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exp.shortTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${exp.label} Ãƒâ€šStep ${step.index + 1}/7 Ãƒâ€š${step.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRail extends StatelessWidget {
  final ScrollController controller;
  final LabStep current;
  final Set<LabStep> done;
  final ValueChanged<LabStep> onTap;
  const _StepRail({
    required this.controller,
    required this.current,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: 58,
            child: ListView.builder(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: LabStep.values.length,
              itemBuilder: (context, i) {
                final s = LabStep.values[i];
                final isCur = s == current;
                final isDone = done.contains(s);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Pressable(
                    onTap: () => onTap(s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isCur
                            ? AppColors.maroon
                            : isDone
                            ? AppColors.rightBg
                            : AppColors.cream,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isCur
                              ? AppColors.maroon
                              : isDone
                              ? AppColors.right.withValues(alpha: 0.4)
                              : AppColors.line,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone && !isCur
                                ? Icons.check_circle_rounded
                                : s.icon,
                            size: 16,
                            color: isCur
                                ? Colors.white
                                : isDone
                                ? AppColors.right
                                : AppColors.muted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            s.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isCur
                                  ? Colors.white
                                  : isDone
                                  ? AppColors.right
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          AnimatedBar(
            value: done.length / 7,
            height: 3,
            track: AppColors.line,
            color: AppColors.right,
          ),
        ],
      ),
    );
  }
}

//  Step views

class _AimView extends StatelessWidget {
  final Experiment exp;
  const _AimView({required this.exp});
  @override
  Widget build(BuildContext context) {
    final path =
        learningPaths.cast<LearningPath?>().firstWhere(
          (p) => p!.slugs.contains(exp.slug),
          orElse: () => null,
        ) ??
        learningPaths.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: exp.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: exp.gradient.last.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -18,
                top: -18,
                child: Icon(
                  exp.icon,
                  size: 120,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${path.name}   ${exp.code ?? 'Experiment ${exp.id}'}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    exp.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Pill(
                        exp.level,
                        color: Colors.white,
                        icon: Icons.signal_cellular_alt_rounded,
                      ),
                      Pill(
                        exp.topic,
                        color: Colors.white,
                        icon: Icons.category_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const _H('Aim', Icons.flag_rounded),
        Text(exp.aim, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 22),
        const _H('You will be able to', Icons.task_alt_rounded),
        for (final (i, o) in exp.outcomes.indexed)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.rightBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.right,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      o,
                      style: const TextStyle(fontSize: 15.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        const _H('Before you start', Icons.backpack_rounded),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in exp.prerequisites)
              Chip(
                avatar: const Icon(
                  Icons.school_outlined,
                  size: 16,
                  color: AppColors.maroon,
                ),
                label: Text(p),
                backgroundColor: Colors.white,
              ),
          ],
        ),
        if (exp.unlocks.isNotEmpty) ...[
          const SizedBox(height: 18),
          const _H('Unlocks', Icons.lock_open_rounded),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in exp.unlocks)
                Chip(
                  avatar: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.right,
                  ),
                  label: Text(u),
                  backgroundColor: Colors.white,
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        const _Tip(
          'Progress is saved on this device after every step, so you can stop and continue later.',
        ),
      ],
    );
  }
}

class _TheoryView extends StatelessWidget {
  final Experiment exp;
  const _TheoryView({required this.exp});
  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in exp.theory.indexed) ...[
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.blush,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: AppColors.maroon,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.heading,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SectionBody(s),
          const SizedBox(height: 24),
        ],
        if (exp.workedExample != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.6),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calculate_rounded, color: AppColors.gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        exp.workedExample!.heading,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _SectionBody(exp.workedExample!),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (exp.assumptions.isNotEmpty) ...[
          const _H('Assumptions and limitations', Icons.rule_rounded),
          _Bullets(exp.assumptions),
          const SizedBox(height: 18),
        ],
        if (exp.applications.isNotEmpty) ...[
          const _H('Applications', Icons.lightbulb_outline_rounded),
          _Bullets(exp.applications),
          const SizedBox(height: 18),
        ],
        if (exp.simLinks.isNotEmpty) ...[
          const _H('Link to the simulation', Icons.science_outlined),
          _TheoryTableView(
            TheoryTable([
              ['Simulation control or output', 'Theory it demonstrates'],
              for (final l in exp.simLinks) [l.control, l.theory],
            ]),
          ),
          const SizedBox(height: 18),
        ],
        for (final c in exp.callouts) ...[
          _CalloutView(c),
          const SizedBox(height: 10),
        ],
        if (exp.callouts.isNotEmpty) const SizedBox(height: 14),
        const _H('Key terms', Icons.key_rounded),
        if (exp.glossary.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Tap a term to see its definition.',
              style: body?.copyWith(color: AppColors.muted, fontSize: 13.5),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in exp.keyTerms)
              if (exp.glossary[t] case final def?)
                ActionChip(
                  label: Text(
                    t,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                  backgroundColor: AppColors.blush,
                  side: BorderSide.none,
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    backgroundColor: Colors.white,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            def,
                            style: const TextStyle(fontSize: 15.5, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Chip(
                  label: Text(
                    t,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                  backgroundColor: AppColors.blush,
                  side: BorderSide.none,
                ),
          ],
        ),
      ],
    );
  }
}

class _SectionBody extends StatelessWidget {
  final TheorySection s;
  const _SectionBody(this.s);
  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.body, style: body),
        if (s.bullets.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Bullets(s.bullets),
        ],
        if (s.equation != null) ...[
          const SizedBox(height: 12),
          _Equation(s.equation!, s.equationCaption),
        ],
        if (s.table != null) ...[
          const SizedBox(height: 12),
          _TheoryTableView(s.table!),
        ],
        if (s.after != null) ...[
          const SizedBox(height: 12),
          Text(s.after!, style: body),
        ],
      ],
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  const _Bullets(this.items);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final b in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 9, right: 10, left: 4),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.maroon,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    b,
                    style: const TextStyle(fontSize: 15.5, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TheoryTableView extends StatelessWidget {
  final TheoryTable table;
  const _TheoryTableView(this.table);
  @override
  Widget build(BuildContext context) {
    final rows = table.rows;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.line),
          verticalInside: BorderSide(color: AppColors.line),
        ),
        children: [
          for (final (r, row) in rows.indexed)
            TableRow(
              decoration: BoxDecoration(color: r == 0 ? AppColors.blush : null),
              children: [
                for (final cell in row)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Text(
                      cell,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: r == 0 ? FontWeight.w800 : FontWeight.w500,
                        color: r == 0 ? AppColors.maroon : AppColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CalloutView extends StatelessWidget {
  final Callout c;
  const _CalloutView(this.c);
  @override
  Widget build(BuildContext context) {
    final (label, icon, fg, bg) = switch (c.kind) {
      CalloutKind.mistake => (
        'Common mistake',
        Icons.error_outline_rounded,
        AppColors.wrong,
        AppColors.wrongBg,
      ),
      CalloutKind.tip => (
        'Tip',
        Icons.tips_and_updates_rounded,
        AppColors.tip,
        AppColors.tipBg,
      ),
      CalloutKind.takeaway => (
        'Key takeaway',
        Icons.star_rounded,
        AppColors.right,
        AppColors.rightBg,
      ),
      CalloutKind.note => (
        'Note',
        Icons.info_outline_rounded,
        AppColors.muted,
        AppColors.cream,
      ),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: fg, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: TextStyle(fontWeight: FontWeight.w800, color: fg),
                  ),
                  TextSpan(text: c.text),
                ],
              ),
              style: const TextStyle(height: 1.45, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Equation extends StatelessWidget {
  final String eq;
  final String? caption;
  const _Equation(this.eq, this.caption);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          left: BorderSide(color: AppColors.maroon, width: 4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              eq,
              style: const TextStyle(
                fontFamily: 'serif',
                fontSize: 19,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 6),
            Text(
              caption!.toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.1,
                color: AppColors.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProcedureView extends StatelessWidget {
  final Experiment exp;
  const _ProcedureView({required this.exp});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Procedure',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Follow these steps in the simulation. Each step shows what you should expect to see.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        _ProcedureList(exp.procedure),
        const SizedBox(height: 8),
        const _Tip('Write the observations for each step in your lab journal.'),
      ],
    );
  }
}

class _ProcedureList extends StatelessWidget {
  final List<ProcedureStep> steps;
  const _ProcedureList(this.steps);
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          FadeSlideIn(
            index: i,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.maroon,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          color: i == steps.length - 1
                              ? Colors.transparent
                              : AppColors.blush,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              steps[i].action,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.rightBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.visibility_rounded,
                                  size: 15,
                                  color: AppColors.right,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Expected: ${steps[i].expected}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF136C3D),
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SimView extends StatelessWidget {
  final Experiment exp;
  final VoidCallback onHelp;
  const _SimView({required this.exp, required this.onHelp});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.science_rounded, color: AppColors.maroon),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Simulation',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Help',
              onPressed: onHelp,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.tipBg,
                foregroundColor: AppColors.tip,
              ),
              icon: const Icon(Icons.help_outline_rounded),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: 'Full screen',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: (_) => _FullscreenSim(exp: exp),
                ),
              ),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.blush,
                foregroundColor: AppColors.maroon,
              ),
              icon: const Icon(Icons.fullscreen_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(height: 560, child: buildSimulation(exp.slug)),
      ],
    );
  }
}

class _FullscreenSim extends StatelessWidget {
  final Experiment exp;
  const _FullscreenSim({required this.exp});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${exp.shortTitle} Ãƒâ€šSimulation',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SizedBox(height: 560, child: buildSimulation(exp.slug)),
          ),
        ),
      ),
    );
  }
}

class _ReferencesView extends StatefulWidget {
  final Experiment exp;
  final VoidCallback onSubmit;
  const _ReferencesView({required this.exp, required this.onSubmit});
  @override
  State<_ReferencesView> createState() => _ReferencesViewState();
}

class _ReferencesViewState extends State<_ReferencesView> {
  int rating = 0;
  bool sent = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'References',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        for (final (i, r) in widget.exp.references.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: [
                        AppColors.blush,
                        AppColors.tipBg,
                        AppColors.rightBg,
                      ][i % 3],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      [
                        Icons.menu_book_rounded,
                        Icons.article_rounded,
                        Icons.public_rounded,
                      ][i % 3],
                      color: [
                        AppColors.maroon,
                        AppColors.tip,
                        AppColors.right,
                      ][i % 3],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          r.source,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        AppCard(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: sent
                ? const Row(
                    children: [
                      Icon(Icons.favorite_rounded, color: AppColors.maroon),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Thanks! Your feedback helps us improve this lab.',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'How was this lab?',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var i = 1; i <= 5; i++)
                            IconButton(
                              onPressed: () => setState(() => rating = i),
                              icon: AnimatedScale(
                                scale: rating >= i ? 1.15 : 1,
                                duration: const Duration(milliseconds: 150),
                                child: Icon(
                                  rating >= i
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: AppColors.gold,
                                  size: 32,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'What could be clearer? (optional)',
                          filled: true,
                          fillColor: AppColors.cream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: rating == 0
                              ? null
                              : () {
                                  setState(() => sent = true);
                                  widget.onSubmit();
                                },
                          child: const Text('Send feedback'),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  final IconData icon;
  const _H(this.text, this.icon);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.maroon, size: 20),
          const SizedBox(width: 8),
          Text(text, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  final String text;
  const _Tip(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tipBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.tips_and_updates_rounded,
            color: AppColors.tip,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF174EA6), height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

//  Completion

class _CompletionDialog extends StatefulWidget {
  final Experiment exp;
  final bool done;
  const _CompletionDialog({required this.exp, required this.done});
  @override
  State<_CompletionDialog> createState() => _CompletionDialogState();
}

class _CompletionDialogState extends State<_CompletionDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).of(widget.exp.slug);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 40),
            padding: const EdgeInsets.fromLTRB(24, 56, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.completed ? 'Lab complete!' : 'Almost there!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p.completed
                      ? 'You finished all 7 steps of ${widget.exp.shortTitle}.'
                      : 'You\'ve done ${p.done.length} of 7 steps. Finish the remaining ones to complete the lab.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _MiniStat('Steps', '${p.done.length}/7'),
                    _MiniStat(
                      'Best post-test',
                      p.bestPost == null
                          ? ''
                          : '${p.bestPost}/${widget.exp.postTest.length}',
                    ),
                    _MiniStat('Attempts', '${p.attempts}'),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).maybePop();
                  },
                  child: const Text('Back to labs'),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) =>
                    CustomPaint(painter: _ConfettiPainter(_c.value)),
              ),
            ),
          ),
          ScaleTransition(
            scale: CurvedAnimation(
              parent: _c,
              curve: const Interval(0, 0.35, curve: Curves.elasticOut),
            ),
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD54F), AppColors.gold],
                ),
                border: Border.all(color: Colors.white, width: 5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  const _MiniStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.maroon,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(12);
    for (var i = 0; i < 70; i++) {
      final angle = -math.pi / 2 + (r.nextDouble() - 0.5) * math.pi * 1.4;
      final speed = 260 + r.nextDouble() * 320;
      final tt = t * 1.6;
      final x = size.width / 2 + math.cos(angle) * speed * tt;
      final y = 80 + math.sin(angle) * speed * tt + 420 * tt * tt;
      final c = AppColors.classes[i % AppColors.classes.length].withValues(
        alpha: (1 - t).clamp(0.0, 1.0),
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tt * 8 + i);
      canvas.drawRect(const Rect.fromLTWH(-4, -2, 8, 4), Paint()..color = c);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}
