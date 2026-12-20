import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/neural_network.dart';

// DL-6: Batch Normalization
class Dl6Sim extends StatefulWidget {
  const Dl6Sim({super.key});

  @override
  State<Dl6Sim> createState() => _Dl6SimState();
}

class _Dl6SimState extends State<Dl6Sim> {
  bool _useBatchNorm = true;
  int _batchSize = 32;
  final _batchNorm = BatchNorm();

  late List<double> _inputDist;
  late List<double> _normalizedDist;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    final random = Random(42);

    // Generate skewed input distribution
    _inputDist = List.generate(100, (i) {
      return random.nextGaussian() * 2 + 5;
    });

    // Apply batch normalization
    if (_useBatchNorm) {
      _normalizedDist = _batchNorm.forward(_inputDist, training: true);
    } else {
      _normalizedDist = _inputDist;
    }
  }

  double _mean(List<double> values) {
    return values.reduce((a, b) => a + b) / values.length;
  }

  double _std(List<double> values) {
    final mean = _mean(values);
    final variance =
        values.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) /
        values.length;
    return sqrt(variance);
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
        _buildDistributionVisualization(),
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
              'DEEP LEARNING Â· DL-6',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Batch Normalization',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Normalize layer inputs to stabilize and accelerate training.',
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
              'Batch Normalization Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Use Batch Normalization'),
              subtitle: const Text('Normalize activations per mini-batch'),
              value: _useBatchNorm,
              onChanged: (val) => setState(() {
                _useBatchNorm = val!;
                _regenerateData();
              }),
            ),
            const SizedBox(height: 16),
            Text('Batch Size: $_batchSize'),
            Slider(
              value: _batchSize.toDouble(),
              min: 16,
              max: 128,
              divisions: 7,
              onChanged: (val) => setState(() => _batchSize = val.toInt()),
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
              'Distribution Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Before BatchNorm',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _buildStatCard(
                        'Mean',
                        _mean(_inputDist).toStringAsFixed(2),
                      ),
                      _buildStatCard(
                        'Std Dev',
                        _std(_inputDist).toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 32),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'After BatchNorm',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _buildStatCard(
                        'Mean',
                        _mean(_normalizedDist).toStringAsFixed(2),
                      ),
                      _buildStatCard(
                        'Std Dev',
                        _std(_normalizedDist).toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Card(
      color: Colors.blue.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activation Distribution',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: CustomPaint(
                painter: _DistributionPainter(
                  inputDist: _inputDist,
                  normalizedDist: _normalizedDist,
                  useBatchNorm: _useBatchNorm,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Before BatchNorm | Green: After BatchNorm',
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
              'About Batch Normalization',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Batch Normalization normalizes layer inputs to have mean=0 and std=1 for each mini-batch.\n\n'
              'Benefits:\n'
              'â€¢ Faster training convergence\n'
              'â€¢ Allows higher learning rates\n'
              'â€¢ Reduces sensitivity to initialization\n'
              'â€¢ Acts as regularization\n'
              'â€¢ Reduces internal covariate shift\n\n'
              'The technique applies: BN(x) = Î³ * (x - Î¼) / Ïƒ + Î²\n'
              'where Î¼ and Ïƒ are batch statistics, and Î³ and Î² are learned parameters.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _DistributionPainter extends CustomPainter {
  final List<double> inputDist;
  final List<double> normalizedDist;
  final bool useBatchNorm;

  _DistributionPainter({
    required this.inputDist,
    required this.normalizedDist,
    required this.useBatchNorm,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    // Create histogram
    final bins = 20;
    final inputHist = _createHistogram(inputDist, bins);
    final normHist = _createHistogram(normalizedDist, bins);

    final maxCount = [
      ...inputHist.values,
      ...normHist.values,
    ].reduce(max).toDouble();

    double toX(double bin) => padding + (bin / bins) * plotWidth;
    double toY(double count) =>
        size.height - padding - (count / maxCount) * plotHeight;

    // Draw input distribution
    final inputPaint = Paint()
      ..color = Colors.blue.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    inputHist.forEach((bin, count) {
      final x = toX(bin.toDouble());
      final width = plotWidth / bins;
      canvas.drawRect(
        Rect.fromLTWH(
          x,
          toY(count.toDouble()),
          width,
          plotHeight - toY(count.toDouble()) + padding,
        ),
        inputPaint,
      );
    });

    // Draw normalized distribution
    if (useBatchNorm) {
      final normPaint = Paint()
        ..color = Colors.green.withOpacity(0.5)
        ..style = PaintingStyle.fill;

      normHist.forEach((bin, count) {
        final x = toX(bin.toDouble());
        final width = plotWidth / bins;
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            toY(count.toDouble()),
            width,
            plotHeight - toY(count.toDouble()) + padding,
          ),
          normPaint,
        );
      });
    }
  }

  Map<int, int> _createHistogram(List<double> data, int bins) {
    final minVal = data.reduce(min);
    final maxVal = data.reduce(max);
    final binWidth = (maxVal - minVal) / bins;

    final histogram = <int, int>{};

    for (final value in data) {
      final bin = ((value - minVal) / binWidth).floor().clamp(0, bins - 1);
      histogram[bin] = (histogram[bin] ?? 0) + 1;
    }

    return histogram;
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
