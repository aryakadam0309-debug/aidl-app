import 'package:flutter/material.dart';

import 'models.dart';
import 'unit1_math.dart';

final experiments = <Experiment>[...unit1Experiments];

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
