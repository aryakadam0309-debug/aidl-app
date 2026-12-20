import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/experiments.dart';
import '../data/models.dart';

class LabProgress {
  final Set<LabStep> done;
  LabStep lastStep;
  int? bestPost; // best post-test score (correct answers)
  int attempts;
  DateTime? lastOpened;

  LabProgress({Set<LabStep>? done, this.lastStep = LabStep.aim, this.bestPost, this.attempts = 0, this.lastOpened}) : done = done ?? {};

  double get fraction => done.length / LabStep.values.length;
  bool get completed => done.length == LabStep.values.length;
  bool get started => done.isNotEmpty || lastOpened != null;

  Map<String, dynamic> toJson() => {
    'done': done.map((s) => s.index).toList(),
    'last': lastStep.index,
    'best': bestPost,
    'attempts': attempts,
    'opened': lastOpened?.toIso8601String(),
  };

  factory LabProgress.fromJson(Map<String, dynamic> j) => LabProgress(
    done: {for (final i in (j['done'] as List)) LabStep.values[i as int]},
    lastStep: LabStep.values[j['last'] as int],
    bestPost: j['best'] as int?,
    attempts: (j['attempts'] as int?) ?? 0,
    lastOpened: j['opened'] == null ? null : DateTime.tryParse(j['opened'] as String),
  );
}

class AppState extends ChangeNotifier {
  static const _key = 'aidl_progress_v1';
  static const _activityKey = 'aidl_activity_v1';
  final Map<String, LabProgress> _progress = {};

  final Map<String, int> _activity = {};
  SharedPreferences? _prefs;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_key);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((k, v) {
          if (experimentBySlug.containsKey(k)) _progress[k] = LabProgress.fromJson(v as Map<String, dynamic>);
        });
      }
      final act = _prefs!.getString(_activityKey);
      if (act != null) {
        (jsonDecode(act) as Map<String, dynamic>).forEach((k, v) => _activity[k] = v as int);
      }
    } catch (_) {}
    notifyListeners();
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void logStudy(Duration d) {
    final secs = d.inSeconds.clamp(0, 4 * 3600);
    if (secs < 5) return;
    final k = _day(DateTime.now());
    _activity[k] = (_activity[k] ?? 0) + secs;
    _prefs?.setString(_activityKey, jsonEncode(_activity));
    notifyListeners();
  }

  void _markActive() {
    final k = _day(DateTime.now());
    _activity.putIfAbsent(k, () => 0);
    _prefs?.setString(_activityKey, jsonEncode(_activity));
  }

  bool _activeOn(DateTime d) => _activity.containsKey(_day(d));

  int get streak {
    var d = DateTime.now();
    if (!_activeOn(d)) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (_activeOn(d)) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  List<int> get weekMinutes {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    return [for (var i = 0; i < 7; i++) ((_activity[_day(monday.add(Duration(days: i)))] ?? 0) / 60).round()];
  }

  void _save() {
    final map = _progress.map((k, v) => MapEntry(k, v.toJson()));
    _prefs?.setString(_key, jsonEncode(map));
  }

  LabProgress of(String slug) => _progress.putIfAbsent(slug, LabProgress.new);

  void open(String slug, LabStep step) {
    final p = of(slug);
    p.lastStep = step;
    p.lastOpened = DateTime.now();
    _markActive();
    _save();
    notifyListeners();
  }

  void completeStep(String slug, LabStep step) {
    final p = of(slug);
    if (p.done.add(step)) {
      _save();
      notifyListeners();
    }
  }

  void recordPostTest(String slug, int score) {
    final p = of(slug);
    p.attempts++;
    if (p.bestPost == null || score > p.bestPost!) p.bestPost = score;
    p.done.add(LabStep.postTest);
    _save();
    notifyListeners();
  }

  Experiment? get continueExperiment {
    final open = _progress.entries.where((e) => !e.value.completed && e.value.lastOpened != null).toList()
      ..sort((a, b) => b.value.lastOpened!.compareTo(a.value.lastOpened!));
    if (open.isEmpty) return null;
    final slug = open.first.key;
    return experimentBySlug[slug];
  }

  int get completedCount => experiments.where((e) => of(e.slug).completed).length;
  int get inProgressCount => experiments.where((e) => of(e.slug).started && !of(e.slug).completed).length;
  int get stepsDone => experiments.fold(0, (s, e) => s + of(e.slug).done.length);

  double get averageScore {
    final scored = experiments.where((e) => of(e.slug).bestPost != null).toList();
    if (scored.isEmpty) return 0;
    return scored.fold<double>(0, (s, e) => s + of(e.slug).bestPost! / e.postTest.length) / scored.length;
  }

  double pathProgress(LearningPath p) => p.slugs.fold<double>(0, (s, slug) => s + of(slug).fraction) / p.slugs.length;
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
