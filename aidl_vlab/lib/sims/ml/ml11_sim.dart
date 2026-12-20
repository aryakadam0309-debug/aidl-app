import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_algorithms.dart';
import '../../utils/ml_models.dart';

// ML-11: Ensemble Learning
class Ml11Sim extends StatefulWidget {
  const Ml11Sim({super.key});

  @override
  State<Ml11Sim> createState() => _Ml11SimState();
}

class _Ml11SimState extends State<Ml11Sim> {
  String _ensembleMethod = 'voting';
  bool _useLogistic = true;
  bool _useSVM = true;
  bool _useRandomForest = true;

  late List<Point2D> _data;
  late LogisticRegression _logisticModel;
  late SVM _svmModel;
  late RandomForestClassifier _rfModel;
  late EnsembleClassifier _ensemble;
  late double _logisticAcc;
  late double _svmAcc;
  late double _rfAcc;
  late double _ensembleAcc;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(42);
    _data = [];

    // Create complex decision boundary
    for (var i = 0; i < 60; i++) {
      final x = random.nextDouble() * 10 - 5;
      final y = random.nextDouble() * 10 - 5;
      final label = (sin(x) + cos(y) > 0) ? 1 : 0;
      _data.add(Point2D.named(id: i, x: x, y: y, cluster: label));
    }

    _trainModels();
  }

  void _trainModels() {
    final X = _data.map((p) => [p.x, p.y]).toList();
    final y = _data.map((p) => p.cluster!).toList();

    // Train individual models
    _logisticModel = LogisticRegression();
    _logisticModel.fit(X, y, learningRate: 0.1, epochs: 200);

    _svmModel = SVM();
    _svmModel.fit(X, y, learningRate: 0.001, epochs: 500, lambda: 0.01);

    _rfModel = RandomForestClassifier(nTrees: 10, maxDepth: 5);
    _rfModel.fit(X, y, Random(123));

    // Calculate individual accuracies
    _logisticAcc = _calculateAccuracy((x) => _logisticModel.predictClass(x));
    _svmAcc = _calculateAccuracy((x) => _svmModel.predict(x));
    _rfAcc = _calculateAccuracy((x) => _rfModel.predict(x));

    // Create ensemble
    _ensemble = EnsembleClassifier();
    if (_useLogistic) {
      _ensemble.addModel((x) => _logisticModel.predictClass(x));
    }
    if (_useSVM) {
      _ensemble.addModel((x) => _svmModel.predict(x));
    }
    if (_useRandomForest) {
      _ensemble.addModel((x) => _rfModel.predict(x));
    }

    if (_ensemble.models.isNotEmpty) {
      _ensembleAcc = _calculateAccuracy((x) => _ensemble.predictVoting(x));
    } else {
      _ensembleAcc = 0;
    }
  }

  double _calculateAccuracy(Function(List<double>) predictor) {
    int correct = 0;
    for (var point in _data) {
      if (predictor([point.x, point.y]) == point.cluster) {
        correct++;
      }
    }
    return correct / _data.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildControls(),
          const SizedBox(height: 16),
          _buildMetrics(),
          const SizedBox(height: 16),
          _buildVisualization(),
          const SizedBox(height: 16),
          _buildExplanation(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      color: const Color(0xFF66BB6A),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MACHINE LEARNING Â· ML-11',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ensemble Learning',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Combine multiple models to improve predictive performance.',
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
              'Ensemble Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Select Models to Include:'),
            CheckboxListTile(
              title: const Text('Logistic Regression'),
              subtitle: Text(
                'Accuracy: ${(_logisticAcc * 100).toStringAsFixed(1)}%',
              ),
              value: _useLogistic,
              onChanged: (val) => setState(() {
                _useLogistic = val!;
                _trainModels();
              }),
            ),
            CheckboxListTile(
              title: const Text('Support Vector Machine'),
              subtitle: Text(
                'Accuracy: ${(_svmAcc * 100).toStringAsFixed(1)}%',
              ),
              value: _useSVM,
              onChanged: (val) => setState(() {
                _useSVM = val!;
                _trainModels();
              }),
            ),
            CheckboxListTile(
              title: const Text('Random Forest'),
              subtitle: Text('Accuracy: ${(_rfAcc * 100).toStringAsFixed(1)}%'),
              value: _useRandomForest,
              onChanged: (val) => setState(() {
                _useRandomForest = val!;
                _trainModels();
              }),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _regenerateData()),
              child: const Text('Generate New Data'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Model Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Logistic',
                    '${(_logisticAcc * 100).toStringAsFixed(1)}%',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'SVM',
                    '${(_svmAcc * 100).toStringAsFixed(1)}%',
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Random Forest',
                    '${(_rfAcc * 100).toStringAsFixed(1)}%',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Ensemble',
                    '${(_ensembleAcc * 100).toStringAsFixed(1)}%',
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _ensembleAcc > max(_logisticAcc, max(_svmAcc, _rfAcc))
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _ensembleAcc > max(_logisticAcc, max(_svmAcc, _rfAcc))
                      ? Colors.green
                      : Colors.orange,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _ensembleAcc > max(_logisticAcc, max(_svmAcc, _rfAcc))
                        ? Icons.check_circle
                        : Icons.info,
                    color:
                        _ensembleAcc > max(_logisticAcc, max(_svmAcc, _rfAcc))
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _ensembleAcc > max(_logisticAcc, max(_svmAcc, _rfAcc))
                          ? 'Ensemble outperforms all individual models!'
                          : 'Individual models may sometimes outperform the ensemble on specific data.',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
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
              style: const TextStyle(fontSize: 11),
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

  Widget _buildVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ensemble Decision Boundary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _EnsemblePainter(data: _data, ensemble: _ensemble),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Class 0 | Red: Class 1 | Background: Ensemble prediction',
              style: TextStyle(color: Colors.grey, fontSize: 12),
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
              'About Ensemble Learning',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Ensemble methods combine multiple models to produce better predictive performance than any single model. By leveraging the strengths of different algorithms, ensembles can reduce overfitting and improve generalization. Common techniques include voting (classification) and averaging (regression).',
            ),
          ],
        ),
      ),
    );
  }
}

class _EnsemblePainter extends CustomPainter {
  final List<Point2D> data;
  final EnsembleClassifier ensemble;

  _EnsemblePainter({required this.data, required this.ensemble});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 5) / 10 * plotWidth;
    double toY(double y) => size.height - padding - (y + 5) / 10 * plotHeight;

    // Draw decision boundary
    if (ensemble.models.isNotEmpty) {
      const gridSize = 30;
      for (var i = 0; i < gridSize; i++) {
        for (var j = 0; j < gridSize; j++) {
          final x = -5 + (i / gridSize) * 10;
          final y = -5 + (j / gridSize) * 10;
          final prediction = ensemble.predictVoting([x, y]);

          canvas.drawRect(
            Rect.fromLTWH(
              toX(x),
              toY(y + 10 / gridSize),
              plotWidth / gridSize,
              plotHeight / gridSize,
            ),
            Paint()
              ..color = prediction == 0
                  ? Colors.blue.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
          );
        }
      }
    }

    // Draw data points
    for (var point in data) {
      canvas.drawCircle(
        Offset(toX(point.x), toY(point.y)),
        4,
        Paint()..color = point.cluster == 0 ? Colors.blue : Colors.red,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
