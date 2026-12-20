import 'dart:math';

import 'package:flutter/material.dart';

// DL-5: Transfer Learning Concept
class Dl5Sim extends StatefulWidget {
  const Dl5Sim({super.key});

  @override
  State<Dl5Sim> createState() => _Dl5SimState();
}

class _Dl5SimState extends State<Dl5Sim> {
  bool _usePretraining = true;
  int _frozenLayers = 2;
  int _epochs = 50;

  late List<double> _scratchAcc;
  late List<double> _transferAcc;

  @override
  void initState() {
    super.initState();
    _regenerateResults();
  }

  void _regenerateResults() {
    final random = Random(42);

    // Training from scratch - slow convergence
    _scratchAcc = List.generate(_epochs, (i) {
      return 0.1 + 0.7 * (1 - exp(-i / 30.0)) + random.nextDouble() * 0.05;
    });

    // Transfer learning - fast convergence
    _transferAcc = List.generate(_epochs, (i) {
      final frozenBoost = _frozenLayers / 4.0;
      return 0.5 +
          frozenBoost * 0.2 +
          0.4 * (1 - exp(-i / 10.0)) +
          random.nextDouble() * 0.03;
    });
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
        _buildArchitectureComparison(),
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
              'DEEP LEARNING Â· DL-5',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Transfer Learning',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Leverage pre-trained models to solve new tasks faster.',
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
              'Transfer Learning Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Use Pre-trained Weights'),
              subtitle: const Text('Start from ImageNet pre-trained model'),
              value: _usePretraining,
              onChanged: (val) => setState(() => _usePretraining = val!),
            ),
            const SizedBox(height: 16),
            Text('Frozen Layers: $_frozenLayers'),
            const Text(
              'Lock early layers to retain learned features',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Slider(
              value: _frozenLayers.toDouble(),
              min: 0,
              max: 4,
              divisions: 4,
              onChanged: (val) => setState(() {
                _frozenLayers = val.toInt();
                _regenerateResults();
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
              'Performance Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'From Scratch',
                    '${(_scratchAcc.last * 100).toStringAsFixed(1)}%',
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Transfer Learning',
                    '${(_transferAcc.last * 100).toStringAsFixed(1)}%',
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Time Saved',
                    '~${((1 - 10.0 / 30.0) * 100).toStringAsFixed(0)}%',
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

  Widget _buildVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Learning Curves',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: CustomPaint(
                painter: _LearningCurvePainter(
                  scratchAcc: _scratchAcc,
                  transferAcc: _transferAcc,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendItem(color: Colors.red, label: 'From Scratch'),
                SizedBox(width: 24),
                _LegendItem(color: Colors.green, label: 'Transfer Learning'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArchitectureComparison() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Model Architecture',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildArchitectureDiagram('From Scratch', [
                    'Input',
                    'Conv1',
                    'Conv2',
                    'Conv3',
                    'Conv4',
                    'Dense',
                    'Output',
                  ], List.filled(7, true)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildArchitectureDiagram(
                    'Transfer Learning',
                    [
                      'Input',
                      'Conv1',
                      'Conv2',
                      'Conv3',
                      'Conv4',
                      'Dense',
                      'Output',
                    ],
                    [false, false, false, true, true, true, true],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Trainable layers | Gray: Frozen layers (pre-trained)',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArchitectureDiagram(
    String title,
    List<String> layers,
    List<bool> trainable,
  ) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...layers.asMap().entries.map((entry) {
          final i = entry.key;
          final layer = entry.value;
          final isTrainable = trainable[i];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: isTrainable
                    ? Colors.blue.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isTrainable ? Colors.blue : Colors.grey,
                  width: 2,
                ),
              ),
              child: Text(
                layer,
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }),
      ],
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
              'About Transfer Learning',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Transfer learning uses knowledge from a pre-trained model (e.g., trained on ImageNet with millions of images) and adapts it to a new task with limited data.\n\n'
              'â€¢ Early layers learn general features (edges, textures)\n'
              'â€¢ Later layers learn task-specific features\n'
              'â€¢ Freezing layers preserves learned features\n'
              'â€¢ Fine-tuning adapts the model to new data\n\n'
              'Benefits: Faster training, better performance with less data, reduced computational cost.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 20, height: 3, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _LearningCurvePainter extends CustomPainter {
  final List<double> scratchAcc;
  final List<double> transferAcc;

  _LearningCurvePainter({required this.scratchAcc, required this.transferAcc});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double epoch) =>
        padding + (epoch / scratchAcc.length) * plotWidth;
    double toY(double acc) => size.height - padding - acc * plotHeight;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    for (var i = 0; i <= 5; i++) {
      final y = toY(i / 5);
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }

    // Draw scratch curve
    final scratchPath = Path();
    scratchPath.moveTo(toX(0), toY(scratchAcc[0]));
    for (var i = 1; i < scratchAcc.length; i++) {
      scratchPath.lineTo(toX(i.toDouble()), toY(scratchAcc[i]));
    }
    canvas.drawPath(
      scratchPath,
      Paint()
        ..color = Colors.red
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Draw transfer curve
    final transferPath = Path();
    transferPath.moveTo(toX(0), toY(transferAcc[0]));
    for (var i = 1; i < transferAcc.length; i++) {
      transferPath.lineTo(toX(i.toDouble()), toY(transferAcc[i]));
    }
    canvas.drawPath(
      transferPath,
      Paint()
        ..color = Colors.green
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Draw axes labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    textPainter.text = const TextSpan(
      text: 'Accuracy',
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(5, padding));

    textPainter.text = const TextSpan(
      text: 'Epoch',
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(size.width - padding, size.height - padding + 20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
