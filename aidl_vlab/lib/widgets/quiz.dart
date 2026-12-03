import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';
import 'common.dart';

class _Shuffled {
  final Question q;
  final List<int> order; // display index -> original option index
  _Shuffled(this.q, this.order);
  int get correctDisplay => order.indexOf(q.answer);
}

/// Quiz per proposal §3.6: select → Check → feedback + explanation, shuffled
/// questions & options, review screen, retry.
class QuizView extends StatefulWidget {
  final List<Question> questions;
  final String title;
  final bool graded;
  final int? bestScore;
  final void Function(int score) onFinished;
  const QuizView({super.key, required this.questions, required this.title, required this.graded, this.bestScore, required this.onFinished});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  late List<_Shuffled> items;
  int index = 0;
  int? selected;
  bool checked = false;
  final answers = <int?>[];
  bool finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final r = math.Random();
    items = [
      for (final q in [...widget.questions]..shuffle(r)) _Shuffled(q, List.generate(q.options.length, (i) => i)..shuffle(r)),
    ];
    index = 0;
    selected = null;
    checked = false;
    answers
      ..clear()
      ..addAll(List.filled(items.length, null));
    finished = false;
  }

  int get score => [for (var i = 0; i < items.length; i++) answers[i] == items[i].correctDisplay].where((b) => b).length;

  void _primary() {
    setState(() {
      if (!checked) {
        checked = true;
        answers[index] = selected;
      } else if (index < items.length - 1) {
        index++;
        selected = null;
        checked = false;
      } else {
        finished = true;
        widget.onFinished(score);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a),
          child: c,
        ),
      ),
      child: finished ? _results() : _question(),
    );
  }

  Widget _question() {
    final item = items[index];
    final correct = selected == item.correctDisplay;
    return Column(
      key: ValueKey('q$index'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('${widget.title}  ', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text(
              '${index + 1}/${items.length}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.maroon),
            ),
            const Spacer(),
            if (!widget.graded) const Pill('Not graded', color: AppColors.tip, icon: Icons.self_improvement_rounded),
            if (widget.graded && widget.bestScore != null)
              Pill('Best ${widget.bestScore}/${items.length}', color: AppColors.gold, icon: Icons.emoji_events_rounded),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedBar(value: (index + (checked ? 1 : 0)) / items.length),
        const SizedBox(height: 20),
        Text(item.q.text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.35)),
        const SizedBox(height: 16),
        for (var d = 0; d < item.order.length; d++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Option(
              letter: String.fromCharCode(65 + d),
              text: item.q.options[item.order[d]],
              state: !checked
                  ? (selected == d ? _OptState.selected : _OptState.idle)
                  : d == item.correctDisplay
                  ? _OptState.correct
                  : d == selected
                  ? _OptState.wrong
                  : _OptState.dim,
              onTap: checked ? null : () => setState(() => selected = d),
            ),
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: !checked
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 4, bottom: 6),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: correct ? AppColors.rightBg : AppColors.wrongBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: (correct ? AppColors.right : AppColors.wrong).withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: correct ? AppColors.right : AppColors.wrong,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            correct ? 'Correct! Why:' : 'Not quite. Here\'s why:',
                            style: TextStyle(fontWeight: FontWeight.w800, color: correct ? AppColors.right : AppColors.wrong),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item.q.explanation, style: const TextStyle(height: 1.45)),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: selected == null ? null : _primary,
          style: FilledButton.styleFrom(disabledBackgroundColor: AppColors.line),
          child: Text(
            !checked
                ? 'Check'
                : index < items.length - 1
                ? 'Next question'
                : 'See results',
          ),
        ),
      ],
    );
  }

  Widget _results() {
    final s = score, n = items.length;
    final pct = s / n;
    final msg = pct == 1
        ? 'Perfect score! 🎉'
        : pct >= 0.6
        ? 'Great work — you passed!'
        : 'Keep practising — review and retry.';
    return Column(
      key: const ValueKey('results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: ProgressRing(
            value: pct,
            size: 132,
            stroke: 12,
            color: pct >= 0.6 ? AppColors.right : AppColors.wrong,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$s/$n', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                Text(
                  '${(pct * 100).round()}%',
                  style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          msg,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        if (widget.graded)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Your best score is saved to your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ),
        const SizedBox(height: 20),
        const Text('Review', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        for (var i = 0; i < n; i++) _ReviewTile(i + 1, items[i], answers[i]),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => setState(_start),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry (questions reshuffled)'),
        ),
      ],
    );
  }
}

enum _OptState { idle, selected, correct, wrong, dim }

class _Option extends StatelessWidget {
  final String letter, text;
  final _OptState state;
  final VoidCallback? onTap;
  const _Option({required this.letter, required this.text, required this.state, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (state) {
      _OptState.idle => (Colors.white, AppColors.line, AppColors.ink),
      _OptState.selected => (AppColors.blush, AppColors.maroon, AppColors.maroon),
      _OptState.correct => (AppColors.rightBg, AppColors.right, AppColors.right),
      _OptState.wrong => (AppColors.wrongBg, AppColors.wrong, AppColors.wrong),
      _OptState.dim => (Colors.white, AppColors.line, AppColors.muted),
    };
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: state == _OptState.idle || state == _OptState.dim ? 1.2 : 2),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: state == _OptState.idle || state == _OptState.dim ? AppColors.cream : border,
              ),
              child: state == _OptState.correct
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                  : state == _OptState.wrong
                  ? const Icon(Icons.close_rounded, color: Colors.white, size: 18)
                  : Text(
                      letter,
                      style: TextStyle(fontWeight: FontWeight.w800, color: state == _OptState.selected ? Colors.white : AppColors.muted),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final int n;
  final _Shuffled item;
  final int? answer;
  const _ReviewTile(this.n, this.item, this.answer);
  @override
  Widget build(BuildContext context) {
    final ok = answer == item.correctDisplay;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(),
          leading: CircleAvatar(
            radius: 14,
            backgroundColor: ok ? AppColors.rightBg : AppColors.wrongBg,
            child: Icon(ok ? Icons.check_rounded : Icons.close_rounded, size: 16, color: ok ? AppColors.right : AppColors.wrong),
          ),
          title: Text('Q$n. ${item.q.text}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!ok && answer != null)
              Text(
                'Your answer: ${item.q.options[item.order[answer!]]}',
                style: const TextStyle(color: AppColors.wrong, fontWeight: FontWeight.w600),
              ),
            Text(
              'Correct: ${item.q.options[item.q.answer]}',
              style: const TextStyle(color: AppColors.right, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(item.q.explanation, style: const TextStyle(color: AppColors.muted, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
