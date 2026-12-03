import 'package:flutter/material.dart';

class Question {
  final String text;
  final List<String> options;
  final int answer;
  final String explanation;
  const Question(this.text, this.options, this.answer, this.explanation);
}

class TheoryTable {
  final List<List<String>> rows;
  const TheoryTable(this.rows);
}

class TheorySection {
  final String heading;
  final String body;
  final String? equation;
  final String? equationCaption;
  final List<String> bullets;
  final TheoryTable? table;
  final String? after;
  const TheorySection(this.heading, this.body, {this.equation, this.equationCaption, this.bullets = const [], this.table, this.after});
}

enum CalloutKind { mistake, tip, takeaway, note }

class Callout {
  final CalloutKind kind;
  final String text;
  const Callout(this.kind, this.text);
}

class SimLink {
  final String control;
  final String theory;
  const SimLink(this.control, this.theory);
}

class ProcedureStep {
  final String action;
  final String expected;
  const ProcedureStep(this.action, this.expected);
}

class Reference {
  final String title;
  final String source;
  const Reference(this.title, this.source);
}

class Experiment {
  final int id;
  final String slug;
  final String title;
  final String tagline;
  final String level;
  final String topic;
  final IconData icon;
  final List<Color> gradient;

  // 1. Aim
  final String aim;
  final List<String> outcomes;
  final List<String> prerequisites;
  // 2. Theory
  final List<TheorySection> theory;
  final List<String> keyTerms;
  // 3. Pre-test
  final List<Question> preTest;
  // 4. Procedure
  final List<ProcedureStep> procedure;
  // 6. Post-test
  final List<Question> postTest;
  // 7. References
  final List<Reference> references;

  final String? code;
  final String? shortName;
  final List<String> unlocks;
  final List<String> assumptions;
  final List<String> applications;
  final TheorySection? workedExample;
  final List<SimLink> simLinks;
  final List<Callout> callouts;
  final Map<String, String> glossary;

  const Experiment({
    required this.id,
    required this.slug,
    required this.title,
    required this.tagline,
    required this.level,
    required this.topic,
    required this.icon,
    required this.gradient,
    required this.aim,
    required this.outcomes,
    required this.prerequisites,
    required this.theory,
    required this.keyTerms,
    required this.preTest,
    required this.procedure,
    required this.postTest,
    required this.references,
    this.code,
    this.shortName,
    this.unlocks = const [],
    this.assumptions = const [],
    this.applications = const [],
    this.workedExample,
    this.simLinks = const [],
    this.callouts = const [],
    this.glossary = const {},
  });
}

class LearningPath {
  final String name;
  final String level;
  final String blurb;
  final IconData icon;
  final List<String> slugs;
  final Color color;
  const LearningPath(this.name, this.level, this.blurb, this.icon, this.slugs, this.color);
}

/// The fixed 7-step format every experiment follows.
enum LabStep { aim, theory, preTest, procedure, simulation, postTest, references }

extension LabStepX on LabStep {
  String get label => const ['Aim', 'Theory', 'Pre-test', 'Procedure', 'Simulation', 'Post-test', 'References'][index];

  String get hint => const [
    'What you\'ll learn',
    'Read + watch',
    '5 quick Qs',
    'Steps to follow',
    'Do it yourself',
    'Test + explanations',
    'Learn more',
  ][index];

  IconData get icon => const [
    Icons.flag_rounded,
    Icons.menu_book_rounded,
    Icons.quiz_outlined,
    Icons.format_list_numbered_rounded,
    Icons.science_rounded,
    Icons.fact_check_rounded,
    Icons.library_books_rounded,
  ][index];
}

extension ExperimentX on Experiment {
  String get label => code ?? 'Exp $id';

  String get shortTitle => shortName ?? title;
}
