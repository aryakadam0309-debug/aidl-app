import 'package:flutter/material.dart';

import 'dl/dl1_sim.dart';
import 'dl/dl2_sim.dart';
import 'dl/dl3_sim.dart';
import 'dl/dl4_sim.dart';
import 'dl/dl5_sim.dart';
import 'dl/dl6_sim.dart';
import 'dl/dl8_sim.dart';
import 'dl/dl9_sim.dart';
import 'eigen_sim.dart';
import 'gradient_descent_sim.dart';
import 'handdrawn_digits_sim.dart';
import 'linear_algebra_sim.dart';
import 'ml/ml1_sim.dart';
import 'ml/ml2_sim.dart';
import 'ml/ml3_sim.dart';
import 'ml/ml4_sim.dart';
import 'ml/ml5_sim.dart';
import 'ml/ml6_sim.dart';
import 'ml/ml7_sim.dart';
import 'ml/ml8_sim.dart';
import 'ml/ml9_sim.dart';
import 'ml/ml10_sim.dart';
import 'ml/ml11_sim.dart';
import 'optimization_sim.dart';
import 'root_finding_sim.dart';
import 'ai/ai1_search_sim.dart';
import 'ai/ai5_qlearning_sim.dart';
import 'ai/ai6_ocr_sim.dart';
import 'st/st2_sim.dart';
import 'st/st3_sim.dart';
import 'st/st4_sim.dart';
import 'st/st5_sim.dart';
import 'st/st6_sim.dart';
import 'st/st7_sim.dart';
import 'st/st8_sim.dart';
import 'ai/ai2_csp_sim.dart';
import 'ai/ai3_fuzzy_sim.dart';
import 'ai/ai4_genetic_sim.dart';
import 'ai/ai7_pose_sim.dart';
import 'sc/sc1_sim.dart';
import 'sc/sc2_sim.dart';
import 'sc/sc3_sim.dart';
import 'sc/sc4_sim.dart';
import 'sc/sc5_sim.dart';
import 'sc/sc6_sim.dart';
import 'st/st1_sim.dart';

Widget buildSimulation(String slug) => switch (slug) {
  // Unit 1: Mathematics
  'linear-algebra' => const LinearAlgebraSim(),
  'numerical-methods' => const RootFindingSim(),
  'gradient-descent' => const GradientDescentSim(),
  'eigenvectors' => const EigenSim(),
  'optimization' => const OptimizationSim(),

  // Unit 2: Deep Learning
  'handdrawn-digits' => const HandDrawnDigitsSim(),
  'dl1-activation-function-explorer' => const Dl1Sim(),
  'dl2-neural-network-training-and-backpropagation' => const Dl2Sim(),
  'dl3-optimizers-sgd-momentum-rmsprop-adam' => const Dl3Sim(),
  'dl4-regularization-techniques-l1-l2-dropout' => const Dl4Sim(),
  'dl5-transfer-learning' => const Dl5Sim(),
  'dl6-batch-normalization' => const Dl6Sim(),
  'dl8-convolutional-neural-networks-cnn' => const Dl8Sim(),
  'dl9-recurrent-neural-networks-rnn' => const Dl9Sim(),

  // Unit 3: Statistics
  'st1-probability-distributions' => const St1Sim(),

  // Unit 4: Machine Learning
  'ml-1-decision-tree-visualization-and-overfitting' => const Ml1Sim(),
  'ml-2-k-nearest-neighbors-knn-classifier' => const Ml2Sim(),
  'ml-3-k-means-clustering' => const Ml3Sim(),
  'ml-4-model-evaluation-and-cross-validation' => const Ml4Sim(),
  'ml-5-principal-component-analysis-pca' => const Ml5Sim(),
  'ml-6-missing-data-imputation' => const Ml6Sim(),
  'ml-7-anomaly-detection' => const Ml7Sim(),
  'ml-8-logistic-regression' => const Ml8Sim(),
  'ml-9-support-vector-machine-svm' => const Ml9Sim(),
  'ml-10-random-forest' => const Ml10Sim(),
  'ml-11-ensemble-learning' => const Ml11Sim(),

  // Unit 5: Artificial Intelligence
  'ai2-constraint-satisfaction-problems' => const Ai2CspSim(),
  'ai3-fuzzy-logic' => const Ai3FuzzySim(),
  'ai4-genetic-algorithm' => const Ai4GeneticSim(),
  'ai7-pose-estimation' => const Ai7PoseSim(),

  // Unit 6: Soft Computing
  'sc-1-mp-neuron-and-logic-gates-building' => const Sc1Sim(),
  'sc-2-activation-function-explorer' => const Sc2Sim(),
  'sc-3-neural-network-training-perceptron-vs-adaline' => const Sc3Sim(),
  'sc-4-supervised-learning-backpropagation-and-rbf' => const Sc4Sim(),
  'sc-5-unsupervised-learning-self-organizing-map-som' => const Sc5Sim(),
  'sc-6-associative-memory-network-dhn-and-bam' => const Sc6Sim(),

  'st-2-sampling-distribution-and-central-limit-theorem' => const St2Sim(),
  'st-3-hypothesis-testing-and-statistical-power' => const St3Sim(),
  'st-4-bootstrap-and-permutation-testing' => const St4Sim(),
  'st-5-bayesian-inference-simulator' => const St5Sim(),
  'st-6-statistical-quality-control' => const St6Sim(),
  'st-7-design-of-experiments' => const St7Sim(),
  'st-8-time-series-analysis-and-forecasting' => const St8Sim(),

  'ai1-search-algorithms' => const Ai1SearchSim(),
  'ai5-qlearning' => const Ai5QLearningSim(),
  'ai6-ocr' => const Ai6OcrSim(),
  // Default: Coming soon
  _ => const Center(
    child: Padding(
      padding: EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Simulation Coming Soon',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'This simulation is currently under development.',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  ),
};
