import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_models.dart';

// ML-7: Anomaly Detection
class Ml7Sim extends StatefulWidget {
  const Ml7Sim({super.key});

  @override
  State<Ml7Sim> createState() => _Ml7SimState();
}

class _Ml7SimState extends State<Ml7Sim> {
  double _anomalyThreshold = 0.7;
  int _anomalyCount = 10;

  late List<List<double>> _normalData;
  late List<List<double>> _anomalies;
  late List<double> _anomalyScores;
  late int _detectedAnomalies;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(123);

    // Normal data cluster
    _normalData = List.generate(100, (i) {
      return [random.nextGaussian() * 2 + 5, random.nextGaussian() * 2 + 5];
    });

    // Anomalies (scattered far from normal cluster)
    _anomalies = List.generate(_anomalyCount, (i) {
      return [random.nextDouble() * 15, random.nextDouble() * 15];
    });

    final allData = [..._normalData, ..._anomalies];
    _anomalyScores = AnomalyDetector.computeAnomalyScores(allData);

    _detectedAnomalies = _anomalyScores
        .skip(_normalData.length)
        .where((score) => score >= _anomalyThreshold)
        .length;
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
              'MACHINE LEARNING Â· ML-7',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Anomaly Detection',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Identify unusual patterns that deviate from normal behavior.',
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
              'Detection Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Anomaly Threshold: ${_anomalyThreshold.toStringAsFixed(2)}'),
            Slider(
              value: _anomalyThreshold,
              min: 0.5,
              max: 0.95,
              divisions: 9,
              onChanged: (val) => setState(() {
                _anomalyThreshold = val;
                _detectedAnomalies = _anomalyScores
                    .skip(_normalData.length)
                    .where((score) => score >= _anomalyThreshold)
                    .length;
              }),
            ),
            const SizedBox(height: 16),
            Text('Actual Anomalies: $_anomalyCount'),
            Slider(
              value: _anomalyCount.toDouble(),
              min: 5,
              max: 30,
              divisions: 25,
              onChanged: (val) => setState(() {
                _anomalyCount = val.toInt();
                _regenerateData();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    final precision = _detectedAnomalies > 0
        ? _detectedAnomalies / _anomalyCount
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detection Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Detected',
                    '$_detectedAnomalies',
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Actual',
                    '$_anomalyCount',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Precision',
                    '${(precision * 100).toStringAsFixed(1)}%',
                    Colors.green,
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
              'Anomaly Visualization',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _AnomalyPainter(
                  normalData: _normalData,
                  anomalies: _anomalies,
                  anomalyScores: _anomalyScores,
                  threshold: _anomalyThreshold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Normal samples | Red: True anomalies | Yellow border: Detected as anomaly',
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
              'About Anomaly Detection',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Anomaly detection identifies rare items, events or observations which deviate significantly from the majority of the data. This implementation uses distance-based methods to compute anomaly scores.',
            ),
          ],
        ),
      ),
    );
  }
}

class _AnomalyPainter extends CustomPainter {
  final List<List<double>> normalData;
  final List<List<double>> anomalies;
  final List<double> anomalyScores;
  final double threshold;

  _AnomalyPainter({
    required this.normalData,
    required this.anomalies,
    required this.anomalyScores,
    required this.threshold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x / 15) * plotWidth;
    double toY(double y) => size.height - padding - (y / 15) * plotHeight;

    // Draw normal data
    for (var i = 0; i < normalData.length; i++) {
      final point = normalData[i];
      canvas.drawCircle(
        Offset(toX(point[0]), toY(point[1])),
        3,
        Paint()..color = Colors.blue,
      );
    }

    // Draw anomalies
    for (var i = 0; i < anomalies.length; i++) {
      final point = anomalies[i];
      final score = anomalyScores[normalData.length + i];
      final isDetected = score >= threshold;

      canvas.drawCircle(
        Offset(toX(point[0]), toY(point[1])),
        4,
        Paint()..color = Colors.red,
      );

      if (isDetected) {
        canvas.drawCircle(
          Offset(toX(point[0]), toY(point[1])),
          7,
          Paint()
            ..color = Colors.yellow
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

extension on Random {
  double nextGaussian() {
    final u1 = max(nextDouble(), 1e-10);
    final u2 = nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
