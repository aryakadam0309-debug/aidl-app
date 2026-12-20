import 'dart:math';

import 'package:flutter/material.dart';

// DL-9: Recurrent Neural Networks (RNN) Concepts
class Dl9Sim extends StatefulWidget {
  const Dl9Sim({super.key});

  @override
  State<Dl9Sim> createState() => _Dl9SimState();
}

class _Dl9SimState extends State<Dl9Sim> with SingleTickerProviderStateMixin {
  int _sequenceLength = 10;
  int _hiddenSize = 16;
  bool _isAnimating = false;
  int _currentStep = 0;

  late List<double> _inputSequence;
  late List<double> _hiddenStates;
  late List<double> _outputs;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _regenerateSequence();
    _animationController =
        AnimationController(
          vsync: this,
          duration: Duration(milliseconds: _sequenceLength * 400),
        )..addListener(() {
          setState(() {
            _currentStep = (_animationController.value * _sequenceLength)
                .floor();
          });
        });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _regenerateSequence() {
    final random = Random(42);

    // Generate sine wave sequence
    _inputSequence = List.generate(
      _sequenceLength,
      (i) => sin(2 * pi * i / _sequenceLength),
    );

    // Simulate RNN hidden states and outputs
    _hiddenStates = [];
    _outputs = [];

    double h = 0.0; // Initial hidden state

    for (var i = 0; i < _sequenceLength; i++) {
      // h_t = tanh(W_hh * h_{t-1} + W_xh * x_t + b_h)
      h = (0.9 * h + 0.5 * _inputSequence[i]).clamp(-1, 1);
      _hiddenStates.add(h);

      // y_t = W_hy * h_t + b_y
      final output = h * 0.8;
      _outputs.add(output);
    }
  }

  void _toggleAnimation() {
    if (_isAnimating) {
      _animationController.stop();
    } else {
      if (_currentStep >= _sequenceLength - 1) {
        _currentStep = 0;
        _animationController.reset();
      }
      _animationController.forward();
    }
    setState(() => _isAnimating = !_isAnimating);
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
        _buildRNNVisualization(),
        const SizedBox(height: 16),
        _buildSequenceChart(),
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
              'DEEP LEARNING Â· DL-9',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Recurrent Neural Networks',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Process sequential data with memory and temporal dependencies.',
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
              'RNN Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Sequence Length: $_sequenceLength'),
            Slider(
              value: _sequenceLength.toDouble(),
              min: 5,
              max: 20,
              divisions: 15,
              onChanged: (val) => setState(() {
                _sequenceLength = val.toInt();
                _regenerateSequence();
                _animationController.duration = Duration(
                  milliseconds: _sequenceLength * 400,
                );
                _currentStep = 0;
              }),
            ),
            const SizedBox(height: 16),
            Text('Hidden Size: $_hiddenSize'),
            Slider(
              value: _hiddenSize.toDouble(),
              min: 8,
              max: 32,
              divisions: 3,
              onChanged: (val) => setState(() => _hiddenSize = val.toInt()),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isAnimating
                          ? Colors.orange
                          : const Color(0xFF667eea),
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(_isAnimating ? Icons.pause : Icons.play_arrow),
                    label: Text(_isAnimating ? 'Pause' : 'Animate'),
                    onPressed: _toggleAnimation,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    onPressed: () => setState(() {
                      _currentStep = 0;
                      _animationController.reset();
                      _isAnimating = false;
                    }),
                  ),
                ),
              ],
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
              'RNN State',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Time Step',
                    '$_currentStep / ${_sequenceLength - 1}',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Input',
                    _currentStep < _inputSequence.length
                        ? _inputSequence[_currentStep].toStringAsFixed(3)
                        : '0.000',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Hidden',
                    _currentStep < _hiddenStates.length
                        ? _hiddenStates[_currentStep].toStringAsFixed(3)
                        : '0.000',
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Output',
                    _currentStep < _outputs.length
                        ? _outputs[_currentStep].toStringAsFixed(3)
                        : '0.000',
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
            Text(label, style: const TextStyle(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRNNVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RNN Unrolled Through Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: CustomPaint(
                painter: _RNNPainter(
                  sequenceLength: min(_sequenceLength, 5),
                  currentStep: _currentStep,
                  inputSequence: _inputSequence,
                  hiddenStates: _hiddenStates,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Blue: Input | Purple: Hidden state | Green: Output | Yellow: Current step',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSequenceChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sequence Processing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 2,
              child: CustomPaint(
                painter: _SequenceChartPainter(
                  inputSequence: _inputSequence,
                  hiddenStates: _hiddenStates,
                  outputs: _outputs,
                  currentStep: _currentStep,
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
              'About RNNs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Recurrent Neural Networks process sequences by maintaining hidden states:\n\n'
              'â€¢ h_t = f(W_hh * h_{t-1} + W_xh * x_t + b_h)\n'
              'â€¢ y_t = W_hy * h_t + b_y\n\n'
              'Key features:\n'
              'â€¢ Memory: Hidden state carries information from previous steps\n'
              'â€¢ Parameter sharing: Same weights used at each time step\n'
              'â€¢ Variable length: Can process sequences of any length\n\n'
              'Applications: Language modeling, machine translation, speech recognition, time series prediction.\n\n'
              'Variants: LSTM and GRU solve the vanishing gradient problem in long sequences.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _RNNPainter extends CustomPainter {
  final int sequenceLength;
  final int currentStep;
  final List<double> inputSequence;
  final List<double> hiddenStates;

  _RNNPainter({
    required this.sequenceLength,
    required this.currentStep,
    required this.inputSequence,
    required this.hiddenStates,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / sequenceLength;
    final cellHeight = size.height / 3;

    for (var t = 0; t < sequenceLength; t++) {
      final x = t * cellWidth + cellWidth / 2;
      final isCurrent = t == currentStep;

      // Draw input
      _drawNode(
        canvas,
        Offset(x, cellHeight * 0.5),
        20,
        isCurrent ? Colors.yellow : Colors.blue,
      );

      // Draw hidden state
      _drawNode(
        canvas,
        Offset(x, cellHeight * 1.5),
        25,
        isCurrent ? Colors.yellow : Colors.purple,
      );

      // Draw output
      _drawNode(
        canvas,
        Offset(x, cellHeight * 2.5),
        20,
        isCurrent ? Colors.yellow : Colors.green,
      );

      // Draw connections
      _drawConnection(
        canvas,
        Offset(x, cellHeight * 0.5),
        Offset(x, cellHeight * 1.5),
      );
      _drawConnection(
        canvas,
        Offset(x, cellHeight * 1.5),
        Offset(x, cellHeight * 2.5),
      );

      // Draw recurrent connection
      if (t < sequenceLength - 1) {
        _drawConnection(
          canvas,
          Offset(x, cellHeight * 1.5),
          Offset(x + cellWidth, cellHeight * 1.5),
          dashed: true,
        );
      }
    }
  }

  void _drawNode(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  void _drawConnection(
    Canvas canvas,
    Offset start,
    Offset end, {
    bool dashed = false,
  }) {
    final paint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 2;

    if (dashed) {
      _drawDashedLine(canvas, start, end, paint);
    } else {
      canvas.drawLine(start, end, paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5;
    const dashSpace = 3;
    final distance = (end - start).distance;
    final dx = (end.dx - start.dx) / distance;
    final dy = (end.dy - start.dy) / distance;

    var currentDistance = 0.0;
    while (currentDistance < distance) {
      final dashEnd = min(currentDistance + dashWidth, distance);
      canvas.drawLine(
        Offset(
          start.dx + dx * currentDistance,
          start.dy + dy * currentDistance,
        ),
        Offset(start.dx + dx * dashEnd, start.dy + dy * dashEnd),
        paint,
      );
      currentDistance += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _SequenceChartPainter extends CustomPainter {
  final List<double> inputSequence;
  final List<double> hiddenStates;
  final List<double> outputs;
  final int currentStep;

  _SequenceChartPainter({
    required this.inputSequence,
    required this.hiddenStates,
    required this.outputs,
    required this.currentStep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(int t) => padding + (t / inputSequence.length) * plotWidth;
    double toY(double val) =>
        size.height - padding - ((val + 1) / 2) * plotHeight;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    for (var i = 0; i <= inputSequence.length; i += 5) {
      final x = toX(i);
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        gridPaint,
      );
    }

    // Draw sequences
    _drawSequence(canvas, inputSequence, toX, toY, Colors.blue);
    _drawSequence(canvas, hiddenStates, toX, toY, Colors.purple);
    _drawSequence(canvas, outputs, toX, toY, Colors.green);

    // Draw current step marker
    if (currentStep < inputSequence.length) {
      canvas.drawLine(
        Offset(toX(currentStep), padding),
        Offset(toX(currentStep), size.height - padding),
        Paint()
          ..color = Colors.yellow
          ..strokeWidth = 3,
      );
    }
  }

  void _drawSequence(
    Canvas canvas,
    List<double> sequence,
    double Function(int) toX,
    double Function(double) toY,
    Color color,
  ) {
    if (sequence.isEmpty) return;

    final path = Path();
    path.moveTo(toX(0), toY(sequence[0]));

    for (var i = 1; i < sequence.length; i++) {
      path.lineTo(toX(i), toY(sequence[i]));
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
