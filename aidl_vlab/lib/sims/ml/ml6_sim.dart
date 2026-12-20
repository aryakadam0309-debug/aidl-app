import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_models.dart';

// ML-6: Missing Data Imputation
class Ml6Sim extends StatefulWidget {
  const Ml6Sim({super.key});

  @override
  State<Ml6Sim> createState() => _Ml6SimState();
}

class _Ml6SimState extends State<Ml6Sim> {
  int _missingPercent = 20;
  String _imputationMethod = 'mean';
  int _kNeighbors = 5;

  late List<List<double?>> _originalData;
  late List<List<double?>> _dataWithMissing;
  late List<List<double?>> _imputedData;
  late double _imputationError;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(42);

    // Generate original complete data
    _originalData = List.generate(100, (i) {
      return [
        random.nextDouble() * 10,
        random.nextDouble() * 10 + (i % 2 == 0 ? 2 : 0),
      ];
    });

    // Introduce missing values
    _dataWithMissing = _originalData.map((row) {
      return row.map((val) {
        return random.nextInt(100) < _missingPercent ? null : val;
      }).toList();
    }).toList();

    // Impute
    if (_imputationMethod == 'mean') {
      _imputedData = Imputer.meanImputation(_dataWithMissing);
    } else {
      _imputedData = Imputer.knnImputation(_dataWithMissing, _kNeighbors);
    }

    // Calculate error
    _imputationError = 0;
    int count = 0;
    for (var i = 0; i < _originalData.length; i++) {
      for (var j = 0; j < _originalData[i].length; j++) {
        if (_dataWithMissing[i][j] == null) {
          _imputationError += pow(
            _originalData[i][j]! - _imputedData[i][j]!,
            2,
          ).toDouble();
          count++;
        }
      }
    }
    _imputationError = count > 0 ? sqrt(_imputationError / count) : 0;
  }

  @override
  Widget build(BuildContext context) {
    final missingCount = _dataWithMissing
        .expand((row) => row)
        .where((val) => val == null)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildControls(),
        const SizedBox(height: 16),
        _buildMetrics(missingCount),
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
              'MACHINE LEARNING Â· ML-6',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Missing Data Imputation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Handle missing values in datasets using different imputation strategies.',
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
              'Imputation Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Missing data: $_missingPercent%'),
            Slider(
              value: _missingPercent.toDouble(),
              min: 10,
              max: 50,
              divisions: 8,
              onChanged: (val) => setState(() {
                _missingPercent = val.toInt();
                _regenerateData();
              }),
            ),
            const SizedBox(height: 16),
            const Text('Imputation Method'),
            DropdownButton<String>(
              value: _imputationMethod,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'mean', child: Text('Mean Imputation')),
                DropdownMenuItem(value: 'knn', child: Text('KNN Imputation')),
              ],
              onChanged: (val) => setState(() {
                _imputationMethod = val!;
                _regenerateData();
              }),
            ),
            if (_imputationMethod == 'knn') ...[
              const SizedBox(height: 16),
              Text('K Neighbors: $_kNeighbors'),
              Slider(
                value: _kNeighbors.toDouble(),
                min: 3,
                max: 10,
                divisions: 7,
                onChanged: (val) => setState(() {
                  _kNeighbors = val.toInt();
                  _regenerateData();
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics(int missingCount) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Imputation Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Missing Values',
                    '$missingCount',
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'RMSE',
                    _imputationError.toStringAsFixed(3),
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Complete Rate',
                    '${(100 - _missingPercent)}%',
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
              'Data Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: CustomPaint(
                painter: _ImputationPainter(
                  original: _originalData,
                  withMissing: _dataWithMissing,
                  imputed: _imputedData,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Original | Red: Missing (shows imputed) | Green: Complete',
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
              'About Imputation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Missing data is common in real-world datasets. Mean imputation replaces missing values with column means. KNN imputation uses k-nearest neighbors to estimate missing values based on similar complete samples.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ImputationPainter extends CustomPainter {
  final List<List<double?>> original;
  final List<List<double?>> withMissing;
  final List<List<double?>> imputed;

  _ImputationPainter({
    required this.original,
    required this.withMissing,
    required this.imputed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x / 10) * plotWidth;
    double toY(double y) => size.height - padding - (y / 15) * plotHeight;

    // Draw original (blue, small)
    for (var row in original) {
      canvas.drawCircle(
        Offset(toX(row[0]!), toY(row[1]!)),
        2,
        Paint()..color = Colors.blue.withOpacity(0.3),
      );
    }

    // Draw imputed for missing values (red)
    for (var i = 0; i < withMissing.length; i++) {
      if (withMissing[i][0] == null || withMissing[i][1] == null) {
        canvas.drawCircle(
          Offset(toX(imputed[i][0]!), toY(imputed[i][1]!)),
          4,
          Paint()..color = Colors.red,
        );
      }
    }

    // Draw complete values (green)
    for (var i = 0; i < withMissing.length; i++) {
      if (withMissing[i][0] != null && withMissing[i][1] != null) {
        canvas.drawCircle(
          Offset(toX(withMissing[i][0]!), toY(withMissing[i][1]!)),
          3,
          Paint()..color = Colors.green,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
