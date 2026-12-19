import 'package:flutter/material.dart';
import 'models.dart';

const _r1 = Reference(
  '[1] Montgomery, D. C., & Runger, G. C. (2018). Applied Statistics and Probability for Engineers',
  'Wiley',
);

final unit3Experiments = <Experiment>[
  Experiment(
    id: 301,
    code: 'ST-1',
    slug: 'st1-probability-distributions',
    shortName: 'Probability Distributions',
    title: 'Probability Distributions Simulator',
    tagline: 'Explore normal, binomial, Poisson and other distributions',
    level: 'Beginner',
    topic: 'Statistics',
    icon: Icons.show_chart,
    gradient: [Color(0xFF42A5F5), Color(0xFF1565C0)],
    aim: 'Understand probability distributions, their parameters, and how they model real-world phenomena.',
    outcomes: [
      'Identify common probability distributions and their parameters',
      'Visualize probability density and cumulative distribution functions',
      'Calculate mean, variance, and other statistical measures',
      'Apply distributions to practical scenarios',
    ],
    prerequisites: ['MA-3'],
    unlocks: ['ST-2', 'ML-1'],
    theory: [
      TheorySection(
        'Probability Distributions',
        'A probability distribution describes how probabilities are distributed over the values of a random variable. Discrete distributions model countable outcomes, while continuous distributions model measurements on a continuous scale.',
      ),
    ],
    assumptions: [],
    applications: [],
    workedExample: null,
    simLinks: [],
    callouts: [],
    keyTerms: ['Distribution', 'PDF', 'CDF', 'Mean', 'Variance'],
    glossary: {},
    preTest: [],
    procedure: [],
    postTest: [],
    references: [_r1],
  ),
  
  // ST-2 through ST-8 placeholders
  ...List.generate(7, (i) {
    final codes = ['ST-2', 'ST-3', 'ST-4', 'ST-5', 'ST-6', 'ST-7', 'ST-8'];
    final titles = [
      'Sampling Distribution and Central Limit Theorem',
      'Hypothesis Testing and Statistical Power',
      'Bootstrap and Permutation Testing',
      'Bayesian Inference Simulator',
      'Statistical Quality Control',
      'Design of Experiments',
      'Time Series Analysis and Forecasting',
    ];
    
    return Experiment(
      id: 302 + i,
      code: codes[i],
      slug: '${codes[i].toLowerCase()}-${titles[i].toLowerCase().replaceAll(' ', '-')}',
      shortName: titles[i],
      title: titles[i],
      tagline: 'Interactive ${titles[i]} simulation',
      level: i < 3 ? 'Beginner' : (i < 5 ? 'Intermediate' : 'Advanced'),
      topic: 'Statistics',
      icon: Icons.analytics_outlined,
      gradient: [Color(0xFF42A5F5), Color(0xFF1565C0)],
      aim: 'Understand ${titles[i].toLowerCase()}',
      outcomes: ['Learn key concepts', 'Apply statistical methods'],
      prerequisites: [],
      unlocks: [],
      theory: [TheorySection('Overview', 'Statistical methods for ${titles[i].toLowerCase()}')],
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
