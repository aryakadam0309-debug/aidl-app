import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/ml_models.dart';

class Ml5Sim extends StatefulWidget {
  const Ml5Sim({super.key});

  @override
  State<Ml5Sim> createState() => _Ml5SimState();
}

class _Ml5SimState extends State<Ml5Sim> {
  int _angle = 30;
  double _spread = 0.35;
  int _count = 100;
  bool _showProjection = true;

  late List<Point> _points;
  late PCAResult _pcaResult;
  late List<Offset> _projections;
  late double _reconstructionError;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    _points = _makeCloud(_count, _angle, _spread);
    final data = _points.map((p) => [p.x, p.y]).toList();
    _pcaResult = PCA.fit(data);

    _projections = _points.map((p) {
      final projected = PCA.transform(
        [p.x, p.y],
        _pcaResult.mean,
        _pcaResult.eigenvectors[0],
      );
      return Offset(projected[0], projected[1]);
    }).toList();

    _reconstructionError = 0;
    for (var i = 0; i < _points.length; i++) {
      final dx = _points[i].x - _projections[i].dx;
      final dy = _points[i].y - _projections[i].dy;
      _reconstructionError += dx * dx + dy * dy;
    }
    _reconstructionError /= _points.length;
  }

  List<Point> _makeCloud(int count, int angleDeg, double spreadRatio) {
    final random = Random(271);
    final angle = angleDeg * pi / 180;
    final cosine = cos(angle);
    final sine = sin(angle);

    return List.generate(count, (i) {
      final along = _normalRandom(random) * 1.45;
      final across = _normalRandom(random) * 1.45 * spreadRatio;
      return Point(
        i,
        cosine * along - sine * across,
        sine * along + cosine * across,
      );
    });
  }

  double _normalRandom(Random random) {
    final u1 = max(random.nextDouble(), 1e-10);
    final u2 = random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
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
        _buildVisualization(),
        const SizedBox(height: 16),
        _buildMetrics(),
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
              'MACHINE LEARNING Â· ML-5',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Principal Component Analysis',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Rotate and reshape a point cloud, compute its covariance eigenvectors,\nand see how a lower-dimensional projection trades detail for compactness.',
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
              'PCA Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSlider(
              'Cloud angle',
              _angle.toDouble(),
              0,
              90,
              18,
              (val) => setState(() {
                _angle = val.toInt();
                _regenerateData();
              }),
              suffix: 'Â°',
            ),
            _buildSlider(
              'Spread ratio',
              _spread,
              0.1,
              0.9,
              16,
              (val) => setState(() {
                _spread = val;
                _regenerateData();
              }),
              decimals: 2,
            ),
            _buildSlider(
              'Sample count',
              _count.toDouble(),
              30,
              200,
              17,
              (val) => setState(() {
                _count = val.toInt();
                _regenerateData();
              }),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Show first principal component projection'),
              value: _showProjection,
              onChanged: (val) => setState(() => _showProjection = val!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    int divisions,
    Function(double) onChanged, {
    String suffix = '',
    int decimals = 0,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              decimals == 0
                  ? '${value.toInt()}$suffix'
                  : '${value.toStringAsFixed(decimals)}$suffix',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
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
              'Data Visualization',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.4,
              child: CustomPaint(
                painter: _PCAPainter(
                  points: _points,
                  pcaResult: _pcaResult,
                  projections: _projections,
                  showProjection: _showProjection,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue line: First principal component (maximum variance direction)\n'
              'Red line: Second principal component (orthogonal)\n'
              'Gray lines: Projection onto PC1',
              style: TextStyle(color: Colors.grey, fontSize: 12),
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
              'PCA Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'PC1 Variance Explained',
                    '${(_pcaResult.explainedVariance[0] * 100).toStringAsFixed(1)}%',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'PC2 Variance Explained',
                    '${(_pcaResult.explainedVariance[1] * 100).toStringAsFixed(1)}%',
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Reconstruction Error',
                    _reconstructionError.toStringAsFixed(4),
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Eigenvalue Ratio',
                    (_pcaResult.eigenvalues[0] / _pcaResult.eigenvalues[1])
                        .toStringAsFixed(2),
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
            Text(
              label,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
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

  Widget _buildExplanation() {
    return Card(
      color: Colors.indigo[50],
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Understanding PCA',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'PCA finds the directions of maximum variance in your data. The first principal component captures the most variation, the second captures the second most (orthogonal to the first), and so on. By projecting data onto fewer components, you can reduce dimensionality while preserving most of the information.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class Point {
  final int id;
  final double x;
  final double y;

  Point(this.id, this.x, this.y);
}

class _PCAPainter extends CustomPainter {
  final List<Point> points;
  final PCAResult pcaResult;
  final List<Offset> projections;
  final bool showProjection;

  _PCAPainter({
    required this.points,
    required this.pcaResult,
    required this.projections,
    required this.showProjection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 4.2) / 8.4 * plotWidth;
    double toY(double y) => padding + (4.2 - y) / 8.4 * plotHeight;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(
        Offset(toX(i.toDouble()), padding),
        Offset(toX(i.toDouble()), size.height - padding),
        gridPaint,
      );
      canvas.drawLine(
        Offset(padding, toY(i.toDouble())),
        Offset(size.width - padding, toY(i.toDouble())),
        gridPaint,
      );
    }

    // Draw projection lines
    if (showProjection) {
      final projPaint = Paint()
        ..color = Colors.grey[400]!
        ..strokeWidth = 1;

      for (var i = 0; i < points.length; i++) {
        canvas.drawLine(
          Offset(toX(points[i].x), toY(points[i].y)),
          Offset(toX(projections[i].dx), toY(projections[i].dy)),
          projPaint,
        );
      }

      // Draw projected points
      for (var proj in projections) {
        canvas.drawCircle(
          Offset(toX(proj.dx), toY(proj.dy)),
          2,
          Paint()..color = Colors.grey[600]!,
        );
      }
    }

    // Draw principal components
    final axisLength = sqrt(pcaResult.eigenvalues[0]) * 2.8;
    final secondLength = sqrt(pcaResult.eigenvalues[1]) * 2.8;

    // PC1 (blue)
    canvas.drawLine(
      Offset(
        toX(pcaResult.mean[0] - pcaResult.eigenvectors[0][0] * axisLength),
        toY(pcaResult.mean[1] - pcaResult.eigenvectors[0][1] * axisLength),
      ),
      Offset(
        toX(pcaResult.mean[0] + pcaResult.eigenvectors[0][0] * axisLength),
        toY(pcaResult.mean[1] + pcaResult.eigenvectors[0][1] * axisLength),
      ),
      Paint()
        ..color = Colors.blue
        ..strokeWidth = 3,
    );

    // PC2 (red)
    canvas.drawLine(
      Offset(
        toX(pcaResult.mean[0] - pcaResult.eigenvectors[1][0] * secondLength),
        toY(pcaResult.mean[1] - pcaResult.eigenvectors[1][1] * secondLength),
      ),
      Offset(
        toX(pcaResult.mean[0] + pcaResult.eigenvectors[1][0] * secondLength),
        toY(pcaResult.mean[1] + pcaResult.eigenvectors[1][1] * secondLength),
      ),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 3,
    );

    // Draw mean
    canvas.drawCircle(
      Offset(toX(pcaResult.mean[0]), toY(pcaResult.mean[1])),
      5,
      Paint()..color = Colors.green,
    );

    // Draw points
    for (var point in points) {
      canvas.drawCircle(
        Offset(toX(point.x), toY(point.y)),
        3,
        Paint()..color = const Color(0xFF3d7191),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
