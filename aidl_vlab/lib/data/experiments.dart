import 'package:flutter/material.dart';

import 'models.dart';
import 'unit1_math.dart';
import 'unit2_deeplearning.dart';
import 'unit3_statistics.dart';
import 'unit4_machine_learning.dart';
import 'unit5_artificial_intelligence.dart';
import 'unit6_soft_computing.dart';

final experiments = <Experiment>[
  ...unit1Experiments,
  ...unit2Experiments,
  ...unit3Experiments,
  ...unit4Experiments,
  ...unit5Experiments,
  ...unit6Experiments,
];

final experimentBySlug = {for (final e in experiments) e.slug: e};

const learningPaths = <LearningPath>[
  LearningPath(
    'Unit 1 · Mathematics',
    'Beginner → Advanced',
    'Linear algebra, numerical methods and optimization behind ML and DL',
    Icons.functions_rounded,
    ['linear-algebra', 'numerical-methods', 'gradient-descent', 'eigenvectors', 'optimization'],
    Color(0xFF00695C),
  ),
  LearningPath(
    'Unit 2 · Deep Learning',
    'Beginner → Advanced',
    'Neural networks, activation functions, and training algorithms',
    Icons.psychology_rounded,
    ['handdrawn-digits', 'dl1-activation-function-explorer'],
    Color(0xFF764ba2),
  ),
  LearningPath(
    'Unit 3 · Statistics',
    'Beginner → Advanced',
    'Probability distributions, hypothesis testing, and statistical inference',
    Icons.analytics_rounded,
    ['st1-probability-distributions'],
    Color(0xFF1565C0),
  ),
  LearningPath(
    'Unit 4 · Machine Learning',
    'Beginner → Advanced',
    'Classification, regression, clustering, and model evaluation',
    Icons.smart_toy_rounded,
    ['ml-1-decision-tree-visualization-and-overfitting', 'ml-2-k-nearest-neighbors-knn'],
    Color(0xFF388E3C),
  ),
  LearningPath(
    'Unit 5 · Artificial Intelligence',
    'Intermediate → Advanced',
    'Search algorithms, constraint satisfaction, and evolutionary computing',
    Icons.computer_rounded,
    ['ai2-constraint-satisfaction-problems', 'ai3-fuzzy-logic'],
    Color(0xFFE64A19),
  ),
  LearningPath(
    'Unit 6 · Soft Computing',
    'Beginner → Intermediate',
    'Neural computation, perceptrons, and associative memory',
    Icons.memory_rounded,
    ['sc-1-mp-neuron-and-logic-gates-building'],
    Color(0xFF00695C),
  ),
];

const dailyBytes = [
  ('Quick tip', 'Read a matrix column by column. Each column answers the question "where does this basis vector go?"'),
  (
    'Quick tip',
    'On a log-scale error plot, "error halves each step" is a straight line, so you can compare bisection and Newton-Raphson by the steepness of their curves.',
  ),
  ('Quick tip', 'Run the same start point at three learning rates (small, moderate, large) and compare the gradient descent paths.'),
  ('Quick tip', 'Use the check tr A = λ₁ + λ₂ and det A = λ₁λ₂ to confirm eigenvalues you have found.'),
  ('Quick tip', 'Run the same function from five different starting points before judging an optimizer.'),
];
