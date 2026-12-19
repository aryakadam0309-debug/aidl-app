import 'package:flutter/material.dart';
import 'models.dart';

const _r1 = Reference(
  '[1] Haykin, S. (2009). Neural Networks and Learning Machines',
  'Pearson',
);

final unit6Experiments = <Experiment>[
  // SC-1 through SC-6
  ...List.generate(6, (i) {
    final codes = ['SC-1', 'SC-2', 'SC-3', 'SC-4', 'SC-5', 'SC-6'];
    final titles = [
      'MP-Neuron and Logic Gates Building',
      'Activation Function Explorer',
      'Neural Network Training: Perceptron vs ADALINE',
      'Supervised Learning: Backpropagation and RBF',
      'Unsupervised Learning: Self-Organizing Map (SOM)',
      'Associative Memory Network: DHN and BAM',
    ];
    
    return Experiment(
      id: 601 + i,
      code: codes[i],
      slug: '${codes[i].toLowerCase()}-${titles[i].toLowerCase().replaceAll(' ', '-').replaceAll(':', '').replaceAll('(', '').replaceAll(')', '')}',
      shortName: titles[i],
      title: titles[i],
      tagline: 'Interactive ${titles[i]} simulation',
      level: i < 2 ? 'Beginner' : 'Intermediate',
      topic: 'Soft Computing',
      icon: Icons.memory,
      gradient: [Color(0xFF26A69A), Color(0xFF00695C)],
      aim: 'Understand ${titles[i].toLowerCase()}',
      outcomes: ['Learn neural network concepts', 'Implement learning algorithms'],
      prerequisites: [],
      unlocks: [],
      theory: [TheorySection('Overview', 'Neural computing with ${titles[i].toLowerCase()}')],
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
