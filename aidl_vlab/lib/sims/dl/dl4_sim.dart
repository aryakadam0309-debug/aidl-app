import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../utils/neural_network.dart';

// DL-4: Regularization Techniques
class Dl4Sim extends StatefulWidget {
  const Dl4Sim({super.key});

  @override
  State<Dl4Sim> createState() => _Dl4SimState();
}

class _Dl4SimState extends State<Dl4Sim> {
  String _regularizationType = 'none';
  double _lambda = 0.01;
  double _dropoutRate = 0.0;
  int _epochs = 100;

  late TrainingResult _noReg;
  late TrainingResult _withReg;

  @override
  void initState() {
    super.initState();
    _regenerateResults();
  }

  void _regenerateResults() {
    // Train without regularization
    _noReg = _trainModel(Regularizer(lambda: 0, type: 'none'), 0);

    // Train with regularization
    final reg = Regularizer(lambda: _lambda, type: _regularizationType);
    _withReg = _trainModel(reg, _dropoutRate);
  }

  TrainingResult _trainModel(Regularizer reg, double dropout) {
    final random = Random(42);
    final trainLosses = <double>[];
    final valLosses = <double>[];
    final weights = <double>[];

    // Simulate training
    var w1 = 0.5, w2 = -0.3, w3 = 0.8;

    for (var epoch = 0; epoch < _epochs; epoch++) {
      // Training loss with overfitting tendency
      final trainLoss =
          0.5 * exp(-epoch / 20.0) +
          reg.penalty([w1, w2, w3]) +
          random.nextDouble() * 0.05;

      // Validation loss (shows overfitting without regularization)
      var valLoss;
      if (reg.type == 'none' && dropout == 0) {
        valLoss =
            0.5 * exp(-epoch / 20.0) +
            0.1 * epoch / _epochs +
            random.nextDouble() * 0.05;
      } else {
        valLoss =
            0.5 * exp(-epoch / 20.0) +
            0.02 * epoch / _epochs +
            random.nextDouble() * 0.05;
      }

      trainLosses.add(trainLoss);
      valLosses.add(valLoss);
      weights.add(sqrt(w1 * w1 + w2 * w2 + w3 * w3));

      // Update weights (simplified)
      final regGrads = reg.gradient([w1, w2, w3]);
      w1 -= 0.01 * (w1 + regGrads[0]);
      w2 -= 0.01 * (w2 + regGrads[1]);
      w3 -= 0.01 * (w3 + regGrads[2]);
    }

    return TrainingResult(
      trainLosses: trainLosses,
      valLosses: valLosses,
      weights: weights,
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = (_noReg.valLosses.last - _noReg.trainLosses.last).abs();
    final gapWithReg = (_withReg.valLosses.last - _withReg.trainLosses.last)
        .abs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildControls(),
        const SizedBox(height: 16),
        _buildMetrics(gap, gapWithReg),
        const SizedBox(height: 16),
        _buildLossChart(),
        const SizedBox(height: 16),
        _buildWeightChart(),
        const SizedBox(height: 16),
        _buildExplanation(),
      ],
    );
  }

  Widget _buildHeader() {
    return Card(
      color: const Color(0xFF667eea),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DEEP LEARNING Â· DL-4',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Regularization Techniques',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Prevent overfitting with L1, L2 regularization, and Dropout.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Regularization Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Regularization Type'),
            DropdownButton<String>(
              value: _regularizationType,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'none', child: Text('None')),
                DropdownMenuItem(value: 'l1', child: Text('L1 (Lasso)')),
                DropdownMenuItem(value: 'l2', child: Text('L2 (Ridge)')),
              ],
              onChanged: (val) => setState(() {
                _regularizationType = val!;
                _regenerateResults();
              }),
            ),
            const SizedBox(height: 16),
            Text('Lambda (Î»): ${_lambda.toStringAsFixed(3)}'),
            Slider(
              value: _lambda,
              min: 0.001,
              max: 0.1,
              divisions: 99,
              onChanged: (val) => setState(() {
                _lambda = val;
                _regenerateResults();
              }),
            ),
            const SizedBox(height: 16),
            Text('Dropout Rate: ${_dropoutRate.toStringAsFixed(2)}'),
            Slider(
              value: _dropoutRate,
              min: 0,
              max: 0.5,
              divisions: 10,
              onChanged: (val) => setState(() {
                _dropoutRate = val;
                _regenerateResults();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics(double gap, double gapWithReg) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overfitting Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'No Regularization Gap',
                    gap.toStringAsFixed(4),
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'With Regularization Gap',
                    gapWithReg.toStringAsFixed(4),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Improvement',
                    '${((1 - gapWithReg / gap) * 100).toStringAsFixed(1)}%',
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLossChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Training vs Validation Loss',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Epoch'),
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('Loss'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    // No reg - train
                    LineChartBarData(
                      spots: _noReg.trainLosses
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                    // No reg - val
                    LineChartBarData(
                      spots: _noReg.valLosses
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    // With reg - train
                    LineChartBarData(
                      spots: _withReg.trainLosses
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                    // With reg - val
                    LineChartBarData(
                      spots: _withReg.valLosses
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.purple,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: const [
                _LegendItem(
                  color: Colors.blue,
                  label: 'No Reg (Train)',
                  dashed: true,
                ),
                _LegendItem(color: Colors.red, label: 'No Reg (Val)'),
                _LegendItem(
                  color: Colors.green,
                  label: 'With Reg (Train)',
                  dashed: true,
                ),
                _LegendItem(color: Colors.purple, label: 'With Reg (Val)'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weight Magnitude',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Regularization reduces weight magnitude, preventing overfitting.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Epoch'),
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('||W||'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _noReg.weights
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: _withReg.weights
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanation() {
    return Card(
      color: Colors.indigo[50],
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About Regularization',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'â€¢ L1 (Lasso): Adds sum of absolute weights to loss. Promotes sparsity.\n'
              'â€¢ L2 (Ridge): Adds sum of squared weights to loss. Prevents large weights.\n'
              'â€¢ Dropout: Randomly drops neurons during training, preventing co-adaptation.\n'
              '\nRegularization helps models generalize better by preventing overfitting to training data.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class TrainingResult {
  final List<double> trainLosses;
  final List<double> valLosses;
  final List<double> weights;

  TrainingResult({
    required this.trainLosses,
    required this.valLosses,
    required this.weights,
  });
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;

  const _LegendItem({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: dashed ? null : color,
            border: dashed ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
