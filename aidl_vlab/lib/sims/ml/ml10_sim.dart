import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_algorithms.dart';
import '../../utils/ml_models.dart';

// ML-10: Random Forest
class Ml10Sim extends StatefulWidget {
  const Ml10Sim({super.key});

  @override
  State<Ml10Sim> createState() => _Ml10SimState();
}

class _Ml10SimState extends State<Ml10Sim> {
  int _nTrees = 10;
  int _maxDepth = 5;
  int _minSamplesLeaf = 2;

  late List<Point2D> _data;
  late RandomForestClassifier _model;
  late double _accuracy;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(42);
    _data = [];

    // Create non-linear separable data (circles)
    for (var i = 0; i < 50; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final radius = random.nextDouble() * 2 + 0.5;
      _data.add(
        Point2D.named(
          id: i,
          x: cos(angle) * radius,
          y: sin(angle) * radius,
          cluster: 0,
        ),
      );
    }

    for (var i = 0; i < 50; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final radius = random.nextDouble() * 2 + 4;
      _data.add(
        Point2D.named(
          id: i + 50,
          x: cos(angle) * radius,
          y: sin(angle) * radius,
          cluster: 1,
        ),
      );
    }

    _trainModel();
  }

  void _trainModel() {
    final random = Random(123);
    _model = RandomForestClassifier(
      nTrees: _nTrees,
      maxDepth: _maxDepth,
      minSamplesLeaf: _minSamplesLeaf,
    );

    final X = _data.map((p) => [p.x, p.y]).toList();
    final y = _data.map((p) => p.cluster!).toList();

    _model.fit(X, y, random);

    int correct = 0;
    for (var i = 0; i < _data.length; i++) {
      if (_model.predict([_data[i].x, _data[i].y]) == _data[i].cluster) {
        correct++;
      }
    }
    _accuracy = correct / _data.length;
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
              'MACHINE LEARNING Â· ML-10',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Random Forest',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ensemble of decision trees trained on bootstrap samples.',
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
              'Forest Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Number of Trees: $_nTrees'),
            Slider(
              value: _nTrees.toDouble(),
              min: 5,
              max: 50,
              divisions: 9,
              onChanged: (val) => setState(() {
                _nTrees = val.toInt();
                _trainModel();
              }),
            ),
            const SizedBox(height: 16),
            Text('Max Depth: $_maxDepth'),
            Slider(
              value: _maxDepth.toDouble(),
              min: 2,
              max: 10,
              divisions: 8,
              onChanged: (val) => setState(() {
                _maxDepth = val.toInt();
                _trainModel();
              }),
            ),
            const SizedBox(height: 16),
            Text('Min Samples per Leaf: $_minSamplesLeaf'),
            Slider(
              value: _minSamplesLeaf.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (val) => setState(() {
                _minSamplesLeaf = val.toInt();
                _trainModel();
              }),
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
              'Forest Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Accuracy',
                    '${(_accuracy * 100).toStringAsFixed(1)}%',
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard('Trees', '$_nTrees', Colors.blue),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Max Depth',
                    '$_maxDepth',
                    Colors.purple,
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
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
              'Decision Boundary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _RandomForestPainter(data: _data, model: _model),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Class 0 | Red: Class 1 | Background: Forest prediction',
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
              'About Random Forest',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Random Forest is an ensemble method that builds multiple decision trees and merges them together. Each tree is trained on a random bootstrap sample of the data, and uses a random subset of features at each split. The final prediction is made by majority voting.',
            ),
          ],
        ),
      ),
    );
  }
}

class _RandomForestPainter extends CustomPainter {
  final List<Point2D> data;
  final RandomForestClassifier model;

  _RandomForestPainter({required this.data, required this.model});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 7) / 14 * plotWidth;
    double toY(double y) => size.height - padding - (y + 7) / 14 * plotHeight;

    // Draw decision boundary (grid)
    const gridSize = 30;
    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        final x = -7 + (i / gridSize) * 14;
        final y = -7 + (j / gridSize) * 14;
        final prediction = model.predict([x, y]);

        canvas.drawRect(
          Rect.fromLTWH(
            toX(x),
            toY(y + 14 / gridSize),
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
