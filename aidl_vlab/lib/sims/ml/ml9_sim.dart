import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_algorithms.dart';
import '../../utils/ml_models.dart';

// ML-9: Support Vector Machine
class Ml9Sim extends StatefulWidget {
  const Ml9Sim({super.key});

  @override
  State<Ml9Sim> createState() => _Ml9SimState();
}

class _Ml9SimState extends State<Ml9Sim> {
  double _learningRate = 0.001;
  int _epochs = 1000;
  double _lambda = 0.01;

  late List<Point2D> _data;
  late SVM _model;
  late double _accuracy;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(42);
    _data = [];

    for (var i = 0; i < 50; i++) {
      _data.add(
        Point2D.named(
          id: i,
          x: random.nextDouble() * 4 - 2,
          y: random.nextDouble() * 4 - 2,
          cluster: 0,
        ),
      );
    }

    for (var i = 0; i < 50; i++) {
      _data.add(
        Point2D.named(
          id: i + 50,
          x: random.nextDouble() * 4 + 1.5,
          y: random.nextDouble() * 4 + 1.5,
          cluster: 1,
        ),
      );
    }

    _trainModel();
  }

  void _trainModel() {
    _model = SVM();
    final X = _data.map((p) => [p.x, p.y]).toList();
    final y = _data.map((p) => p.cluster!).toList();

    _model.fit(
      X,
      y,
      learningRate: _learningRate,
      epochs: _epochs,
      lambda: _lambda,
    );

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
              'MACHINE LEARNING Â· ML-9',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Support Vector Machine (SVM)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Find the optimal hyperplane that maximizes the margin between classes.',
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
            Text('Learning Rate: ${_learningRate.toStringAsFixed(4)}'),
            Slider(
              value: _learningRate,
              min: 0.0001,
              max: 0.01,
              divisions: 99,
              onChanged: (val) => setState(() {
                _learningRate = val;
                _trainModel();
              }),
            ),
            const SizedBox(height: 16),
            Text('Epochs: $_epochs'),
            Slider(
              value: _epochs.toDouble(),
              min: 100,
              max: 2000,
              divisions: 19,
              onChanged: (val) => setState(() {
                _epochs = val.toInt();
                _trainModel();
              }),
            ),
            const SizedBox(height: 16),
            Text('Regularization (Î»): ${_lambda.toStringAsFixed(3)}'),
            Slider(
              value: _lambda,
              min: 0.001,
              max: 0.1,
              divisions: 99,
              onChanged: (val) => setState(() {
                _lambda = val;
                _trainModel();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    final margin =
        2 /
        sqrt(
          _model.weights[0] * _model.weights[0] +
              _model.weights[1] * _model.weights[1],
        );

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
                    'Margin',
                    margin.toStringAsFixed(3),
                    Colors.blue,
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
            Text(label, style: const TextStyle(fontSize: 12)),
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
              'Decision Boundary & Margin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _SVMPainter(data: _data, model: _model),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Class 0 | Red: Class 1 | Black: Decision boundary | Gray: Margin',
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
              'About SVM',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Support Vector Machines find the hyperplane that maximizes the margin between classes. The margin is the distance between the hyperplane and the nearest points from each class (support vectors).',
            ),
          ],
        ),
      ),
    );
  }
}

class _SVMPainter extends CustomPainter {
  final List<Point2D> data;
  final SVM model;

  _SVMPainter({required this.data, required this.model});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 3) / 9 * plotWidth;
    double toY(double y) => size.height - padding - (y + 3) / 9 * plotHeight;

    // Draw margin boundaries
    if (model.weights[1] != 0) {
      final margin =
          1 /
          sqrt(
            model.weights[0] * model.weights[0] +
                model.weights[1] * model.weights[1],
          );

      for (var x = -3.0; x <= 6.0; x += 0.1) {
        // Decision boundary
        final y = -(model.weights[0] * x + model.bias) / model.weights[1];
        canvas.drawCircle(
          Offset(toX(x), toY(y)),
          2,
          Paint()..color = Colors.black,
        );

        // Upper margin
        final y1 = -(model.weights[0] * x + model.bias + 1) / model.weights[1];
        canvas.drawCircle(
          Offset(toX(x), toY(y1)),
          1,
          Paint()..color = Colors.grey,
        );

        // Lower margin
        final y2 = -(model.weights[0] * x + model.bias - 1) / model.weights[1];
        canvas.drawCircle(
          Offset(toX(x), toY(y2)),
          1,
          Paint()..color = Colors.grey,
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
