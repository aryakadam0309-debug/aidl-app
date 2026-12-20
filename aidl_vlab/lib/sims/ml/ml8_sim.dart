import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_algorithms.dart';
import '../../utils/ml_models.dart';

// ML-8: Logistic Regression
class Ml8Sim extends StatefulWidget {
  const Ml8Sim({super.key});

  @override
  State<Ml8Sim> createState() => _Ml8SimState();
}

class _Ml8SimState extends State<Ml8Sim> {
  double _learningRate = 0.1;
  int _epochs = 100;

  late List<Point2D> _data;
  late LogisticRegression _model;
  late double _accuracy;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    // Generate linearly separable data
    final random = Random(42);
    _data = [];

    for (var i = 0; i < 50; i++) {
      _data.add(
        Point2D.named(
          id: i,
          x: random.nextDouble() * 5 - 2,
          y: random.nextDouble() * 5 - 2,
          cluster: 0,
        ),
      );
    }

    for (var i = 0; i < 50; i++) {
      _data.add(
        Point2D.named(
          id: i + 50,
          x: random.nextDouble() * 5 + 1,
          y: random.nextDouble() * 5 + 1,
          cluster: 1,
        ),
      );
    }

    _trainModel();
  }

  void _trainModel() {
    _model = LogisticRegression();
    final X = _data.map((p) => [p.x, p.y]).toList();
    final y = _data.map((p) => p.cluster!).toList();

    _model.fit(X, y, learningRate: _learningRate, epochs: _epochs);

    // Calculate accuracy
    int correct = 0;
    for (var i = 0; i < _data.length; i++) {
      if (_model.predictClass([_data[i].x, _data[i].y]) == _data[i].cluster) {
        correct++;
      }
    }
    _accuracy = correct / _data.length;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              'MACHINE LEARNING Â· ML-8',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Logistic Regression',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Binary classification using the logistic function (sigmoid).',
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
              'Training Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Learning Rate: ${_learningRate.toStringAsFixed(2)}'),
            Slider(
              value: _learningRate,
              min: 0.01,
              max: 0.5,
              divisions: 49,
              onChanged: (val) => setState(() {
                _learningRate = val;
                _trainModel();
              }),
            ),
            const SizedBox(height: 16),
            Text('Epochs: $_epochs'),
            Slider(
              value: _epochs.toDouble(),
              min: 10,
              max: 500,
              divisions: 49,
              onChanged: (val) => setState(() {
                _epochs = val.toInt();
                _trainModel();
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
              'Model Performance',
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
                  child: _buildMetricCard(
                    'Weight 1',
                    _model.weights[0].toStringAsFixed(3),
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Weight 2',
                    _model.weights[1].toStringAsFixed(3),
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Bias',
                    _model.bias.toStringAsFixed(3),
                    Colors.orange,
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
            Text(label, style: const TextStyle(fontSize: 11)),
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
              'Decision Boundary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _LogisticRegressionPainter(data: _data, model: _model),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Class 0 | Red: Class 1 | Line: Decision boundary',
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
              'About Logistic Regression',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Logistic regression uses the sigmoid function to model probabilities for binary classification. It learns a linear decision boundary that separates the two classes.',
            ),
          ],
        ),
      ),
    );
  }
}

class _LogisticRegressionPainter extends CustomPainter {
  final List<Point2D> data;
  final LogisticRegression model;

  _LogisticRegressionPainter({required this.data, required this.model});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 3) / 10 * plotWidth;
    double toY(double y) => size.height - padding - (y + 3) / 10 * plotHeight;

    // Draw decision boundary
    if (model.weights[1] != 0) {
      for (var x = -3.0; x <= 7.0; x += 0.1) {
        final y = -(model.weights[0] * x + model.bias) / model.weights[1];
        canvas.drawCircle(
          Offset(toX(x), toY(y)),
          1,
          Paint()..color = Colors.black,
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
