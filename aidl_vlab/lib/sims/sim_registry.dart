import 'package:flutter/material.dart';

import 'eigen_sim.dart';
import 'gradient_descent_sim.dart';
import 'linear_algebra_sim.dart';
import 'optimization_sim.dart';
import 'root_finding_sim.dart';

Widget buildSimulation(String slug) => switch (slug) {
  'linear-algebra' => const LinearAlgebraSim(),
  'numerical-methods' => const RootFindingSim(),
  'gradient-descent' => const GradientDescentSim(),
  'eigenvectors' => const EigenSim(),
  'optimization' => const OptimizationSim(),
  _ => const Center(child: Text('Simulation coming soon')),
};
