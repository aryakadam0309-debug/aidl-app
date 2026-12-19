import 'package:flutter/material.dart';
import 'models.dart';

const _r1 = Reference(
  '[1] Hastie, T., Tibshirani, R., & Friedman, J. (2009). The Elements of Statistical Learning',
  'Springer',
);

final unit4Experiments = <Experiment>[
  // ML-1 through ML-11
  ...List.generate(11, (i) {
    final codes = ['ML-1', 'ML-2', 'ML-3', 'ML-4', 'ML-5', 'ML-6', 'ML-7', 'ML-8', 'ML-9', 'ML-10', 'ML-11'];
    final titles = [
      'Decision Tree Visualization and Overfitting',
      'K-Nearest Neighbors (KNN)',
      'K-Means Clustering',
      'Model Evaluation and Cross-Validation',
      'Principal Component Analysis (PCA)',
      'Missing Data Imputation',
      'Anomaly Detection',
      'Logistic Regression',
      'Support Vector Machine (SVM)',
      'Random Forest',
      'Ensemble Learning',
    ];
    
    return Experiment(
      id: 401 + i,
      code: codes[i],
      slug: '${codes[i].toLowerCase()}-${titles[i].toLowerCase().replaceAll(' ', '-').replaceAll('(', '').replaceAll(')', '')}',
      shortName: titles[i],
      title: titles[i],
      tagline: 'Interactive ${titles[i]} simulation',
      level: i < 3 ? 'Beginner' : (i < 10 ? 'Intermediate' : 'Advanced'),
      topic: 'Machine Learning',
      icon: Icons.psychology,
      gradient: [Color(0xFF66BB6A), Color(0xFF388E3C)],
      aim: 'Understand ${titles[i].toLowerCase()}',
      outcomes: ['Learn algorithm mechanics', 'Apply to real datasets'],
      prerequisites: [],
      unlocks: [],
      theory: [TheorySection('Overview', 'Machine learning with ${titles[i].toLowerCase()}')],
      assumptions: [],
      applications: [],
      workedExample: null,
      simLinks: [],
      callouts: [],
      keyTerms: [],
      glossary: {},
      preTest: [],
      procedure: [],
      postTest: [],
      references: [_r1],
    );
  }),
];
