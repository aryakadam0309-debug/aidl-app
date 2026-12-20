import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// SC-3: Neural Network Training: Perceptron vs ADALINE
///
/// Compare Perceptron and ADALINE learning algorithms with visualization
/// of decision boundaries, training process, and convergence.
class Sc3Sim extends StatefulWidget {
  const Sc3Sim({super.key});

  @override
  State<Sc3Sim> createState() => _Sc3SimState();
}

class DataPoint {
  final double x1;
  final double x2;
  final int label; // 1 or -1

  DataPoint(this.x1, this.x2, this.label);
}

enum Algorithm { perceptron, adaline }

class _Sc3SimState extends State<Sc3Sim> {
  Algorithm _algorithm = Algorithm.perceptron;
  double _learningRate = 0.1;
  List<double> _weights = [0.5, 0.5, 0.0]; // w1, w2, bias
  int _epoch = 0;
  int _maxEpochs = 50;
  bool _isTraining = false;
  List<Map<String, dynamic>> _trainingHistory = [];

  // Animation state
  bool _isAnimating = false;
  int _animationStage = 0;
  int _currentPointIndex = 0;
  bool _isPaused = false;
  Timer? _animationTimer;

  // Dataset: Linearly separable points
  final List<DataPoint> _dataset = [
    DataPoint(0.5, 1.5, 1),
    DataPoint(1.0, 2.0, 1),
    DataPoint(1.5, 1.0, 1),
    DataPoint(2.0, 2.5, 1),
    DataPoint(0.5, 0.5, -1),
    DataPoint(1.0, 0.3, -1),
    DataPoint(1.5, 0.2, -1),
    DataPoint(2.0, 0.5, -1),
  ];

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  double _activationFunction(double x) {
    return _algorithm == Algorithm.perceptron ? (x >= 0 ? 1.0 : -1.0) : x;
  }

  double _predict(double x1, double x2) {
    final net = _weights[0] * x1 + _weights[1] * x2 + _weights[2];
    return _activationFunction(net);
  }

  void _trainOneEpoch() {
    var newWeights = List<double>.from(_weights);
    double totalError = 0;

    for (var point in _dataset) {
      final net =
          newWeights[0] * point.x1 + newWeights[1] * point.x2 + newWeights[2];
      final output = _activationFunction(net);
      final error = point.label - output;

      if (_algorithm == Algorithm.perceptron) {
        if (error != 0) {
          newWeights[0] += _learningRate * error * point.x1;
          newWeights[1] += _learningRate * error * point.x2;
          newWeights[2] += _learningRate * error;
        }
      } else {
        // ADALINE updates on every sample
        newWeights[0] += _learningRate * error * point.x1;
        newWeights[1] += _learningRate * error * point.x2;
        newWeights[2] += _learningRate * error;
      }

      totalError += error.abs();
    }

    setState(() {
      _weights = newWeights;
      _epoch++;
      _trainingHistory.add({
        'epoch': _epoch,
        'weights': List<double>.from(_weights),
        'error': totalError,
      });
    });

    if (totalError == 0 || _epoch >= _maxEpochs) {
      setState(() => _isTraining = false);
    }
  }

  void _startTraining() {
    setState(() => _isTraining = true);
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isTraining || _epoch >= _maxEpochs) {
        timer.cancel();
        return;
      }
      _trainOneEpoch();
    });
  }

  void _reset() {
    _animationTimer?.cancel();
    setState(() {
      _weights = [0.5, 0.5, 0.0];
      _epoch = 0;
      _trainingHistory.clear();
      _isTraining = false;
      _isAnimating = false;
      _animationStage = 0;
      _currentPointIndex = 0;
      _isPaused = false;
    });
  }

  void _startAnimation() {
    if (_isAnimating) return;
    setState(() {
      _isAnimating = true;
      _animationStage = 1;
      _currentPointIndex = 0;
      _isPaused = false;
    });
    _runAnimationStage();
  }

  void _runAnimationStage() {
    _animationTimer?.cancel();
    if (!_isAnimating || _isPaused) return;

    if (_animationStage < 6) {
      _animationTimer = Timer(const Duration(milliseconds: 800), () {
        setState(() => _animationStage++);
        _runAnimationStage();
      });
    } else {
      // Update weights and move to next point
      final point = _dataset[_currentPointIndex];
      final net = _weights[0] * point.x1 + _weights[1] * point.x2 + _weights[2];
      final output = _activationFunction(net);
      final error = point.label - output;

      if ((_algorithm == Algorithm.perceptron && error != 0) ||
          _algorithm == Algorithm.adaline) {
        setState(() {
          _weights[0] += _learningRate * error * point.x1;
          _weights[1] += _learningRate * error * point.x2;
          _weights[2] += _learningRate * error;
        });
      }

      _animationTimer = Timer(const Duration(milliseconds: 800), () {
        if (_currentPointIndex < _dataset.length - 1) {
          setState(() {
            _currentPointIndex++;
            _animationStage = 1;
          });
          _runAnimationStage();
        } else {
          setState(() {
            _epoch++;
            _isAnimating = false;
            _animationStage = 0;
          });
        }
      });
    }
  }

  void _pauseAnimation() {
    setState(() => _isPaused = true);
    _animationTimer?.cancel();
  }

  void _resumeAnimation() {
    setState(() => _isPaused = false);
    _runAnimationStage();
  }

  void _stepAnimation() {
    if (_animationStage < 6) {
      setState(() => _animationStage++);
    }
  }

  void _resetAnimation() {
    _animationTimer?.cancel();
    setState(() {
      _isAnimating = false;
      _animationStage = 0;
      _currentPointIndex = 0;
      _isPaused = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAlgorithmSelector(),
              const SizedBox(height: 16),
              _buildParameters(),
              const SizedBox(height: 16),
              _buildWeightsDisplay(),
              const SizedBox(height: 16),
              _buildTrainingControls(),
              const SizedBox(height: 16),
              _buildAlgorithmDetails(),
              const SizedBox(height: 24),
              _buildAnimationControls(),
              const SizedBox(height: 16),
              _buildNetworkVisualization(),
              const SizedBox(height: 24),
              _buildDecisionBoundaryPlot(),
              const SizedBox(height: 16),
              _buildTrainingProgress(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlgorithmSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Algorithm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Perceptron'),
                    selected: _algorithm == Algorithm.perceptron,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _algorithm = Algorithm.perceptron);
                        _reset();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('ADALINE'),
                    selected: _algorithm == Algorithm.adaline,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _algorithm = Algorithm.adaline);
                        _reset();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParameters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Parameters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Learning Rate (Î·): ${_learningRate.toStringAsFixed(2)}'),
            Slider(
              value: _learningRate,
              min: 0.01,
              max: 0.5,
              divisions: 49,
              onChanged: (value) => setState(() => _learningRate = value),
            ),
            Text('Max Epochs: $_maxEpochs'),
            Slider(
              value: _maxEpochs.toDouble(),
              min: 10,
              max: 100,
              divisions: 9,
              onChanged: (value) => setState(() => _maxEpochs = value.toInt()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightsDisplay() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Weights',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'wâ‚ = ${_weights[0].toStringAsFixed(3)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              'wâ‚‚ = ${_weights[1].toStringAsFixed(3)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              'bias = ${_weights[2].toStringAsFixed(3)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingControls() {
    final lastError = _trainingHistory.isNotEmpty
        ? _trainingHistory.last['error'] as double
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Training Controls',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isTraining ? null : _startTraining,
                    child: Text(_isTraining ? 'Training...' : 'Train All'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Epoch: $_epoch / $_maxEpochs',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              'Total Error: ${lastError.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlgorithmDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Algorithm Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_algorithm == Algorithm.perceptron) ...[
              const Text(
                'Perceptron Learning Rule:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text('â€¢ Binary classification: {-1, +1}'),
              const Text('â€¢ Step activation function'),
              const Text('â€¢ Updates only on misclassification'),
              const Text('â€¢ Î”w = Î· Ã— error Ã— input'),
              const Text('â€¢ error = target - output'),
            ] else ...[
              const Text(
                'ADALINE (Widrow-Hoff Rule):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text('â€¢ Adaptive Linear Neuron'),
              const Text('â€¢ Linear activation (no threshold)'),
              const Text('â€¢ Updates on every sample'),
              const Text('â€¢ Minimizes squared error'),
              const Text('â€¢ Î”w = Î· Ã— (target - net) Ã— input'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnimationControls() {
    return Card(
      color: Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Single Sample Training Animation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isAnimating ? null : _startAnimation,
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Run Sample'),
                ),
                ElevatedButton.icon(
                  onPressed: !_isAnimating || _animationStage == 0
                      ? null
                      : (_isPaused ? _resumeAnimation : _pauseAnimation),
                  icon: Icon(
                    _isPaused ? Icons.play_arrow : Icons.pause,
                    size: 18,
                  ),
                  label: Text(_isPaused ? 'Resume' : 'Pause'),
                ),
                ElevatedButton.icon(
                  onPressed: !_isPaused || _animationStage >= 6
                      ? null
                      : _stepAnimation,
                  icon: const Icon(Icons.skip_next, size: 18),
                  label: const Text('Step'),
                ),
                ElevatedButton.icon(
                  onPressed: _resetAnimation,
                  icon: const Icon(Icons.stop, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
            if (_isAnimating) ...[
              const SizedBox(height: 8),
              Text(
                _getAnimationStageText(),
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getAnimationStageText() {
    switch (_animationStage) {
      case 1:
        return 'Step 1: Input values';
      case 2:
        return 'Step 2: Multiply by weights';
      case 3:
        return 'Step 3: Compute weighted sum';
      case 4:
        return 'Step 4: Apply activation function';
      case 5:
        return 'Step 5: Calculate error';
      case 6:
        return 'Step 6: Update weights';
      default:
        return '';
    }
  }

  Widget _buildNetworkVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Network Architecture',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _NetworkPainter(
                  weights: _weights,
                  animationStage: _animationStage,
                  currentPoint: _isAnimating
                      ? _dataset[_currentPointIndex]
                      : null,
                  algorithm: _algorithm,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionBoundaryPlot() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Decision Boundary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _DecisionBoundaryPainter(
                  dataset: _dataset,
                  weights: _weights,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingProgress() {
    if (_trainingHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Training History',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _trainingHistory.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          (entry.value['error'] as double),
                        );
                      }).toList(),
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkPainter extends CustomPainter {
  final List<double> weights;
  final int animationStage;
  final DataPoint? currentPoint;
  final Algorithm algorithm;

  _NetworkPainter({
    required this.weights,
    required this.animationStage,
    this.currentPoint,
    required this.algorithm,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Input nodes
    final input1Center = Offset(size.width * 0.15, size.height * 0.35);
    final input2Center = Offset(size.width * 0.15, size.height * 0.65);

    paint.color = animationStage >= 1
        ? const Color(0xFF28734B)
        : Colors.grey[300]!;
    strokePaint.color = animationStage >= 1
        ? const Color(0xFF28734B)
        : Colors.grey[600]!;

    canvas.drawCircle(input1Center, 35, paint);
    canvas.drawCircle(input1Center, 35, strokePaint);
    canvas.drawCircle(input2Center, 35, paint);
    canvas.drawCircle(input2Center, 35, strokePaint);

    _drawText(
      canvas,
      'xâ‚',
      input1Center.translate(0, -8),
      animationStage >= 1,
    );
    if (currentPoint != null && animationStage >= 1) {
      _drawText(
        canvas,
        currentPoint!.x1.toStringAsFixed(1),
        input1Center.translate(0, 8),
        true,
      );
      _drawText(
        canvas,
        currentPoint!.x2.toStringAsFixed(1),
        input2Center.translate(0, 8),
        true,
      );
    }
    _drawText(
      canvas,
      'xâ‚‚',
      input2Center.translate(0, -8),
      animationStage >= 1,
    );

    // Connections
    final neuronCenter = Offset(size.width * 0.5, size.height * 0.5);
    strokePaint.color = animationStage >= 2
        ? const Color(0xFF28734B)
        : Colors.grey[400]!;
    strokePaint.strokeWidth = animationStage >= 2 ? 3 : 2;

    canvas.drawLine(
      input1Center.translate(35, 0),
      neuronCenter.translate(-50, 0),
      strokePaint,
    );
    canvas.drawLine(
      input2Center.translate(35, 0),
      neuronCenter.translate(-50, 0),
      strokePaint,
    );

    // Weight labels
    _drawWeightLabel(
      canvas,
      'wâ‚=${weights[0].toStringAsFixed(2)}',
      Offset(size.width * 0.3, size.height * 0.4),
      animationStage >= 2,
    );
    _drawWeightLabel(
      canvas,
      'wâ‚‚=${weights[1].toStringAsFixed(2)}',
      Offset(size.width * 0.3, size.height * 0.6),
      animationStage >= 2,
    );

    // Neuron
    paint.color = Colors.white;
    strokePaint.color = animationStage >= 3
        ? const Color(0xFF800000)
        : Colors.grey[600]!;
    strokePaint.strokeWidth = animationStage >= 3 ? 4 : 2;
    canvas.drawCircle(neuronCenter, 50, paint);
    canvas.drawCircle(neuronCenter, 50, strokePaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Î£',
        style: TextStyle(
          color: Color(0xFF800000),
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      neuronCenter.translate(-textPainter.width / 2, -textPainter.height / 2),
    );

    // Output
    final outputCenter = Offset(size.width * 0.85, size.height * 0.5);
    paint.color = animationStage >= 4
        ? const Color(0xFF28734B)
        : Colors.grey[300]!;
    strokePaint.color = animationStage >= 4
        ? const Color(0xFF28734B)
        : Colors.grey[600]!;
    strokePaint.strokeWidth = 2;
    canvas.drawCircle(outputCenter, 40, paint);
    canvas.drawCircle(outputCenter, 40, strokePaint);

    _drawText(
      canvas,
      'Output',
      outputCenter.translate(0, -10),
      animationStage >= 4,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position,
    bool highlighted,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: highlighted ? Colors.white : Colors.black87,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy - textPainter.height / 2,
      ),
    );
  }

  void _drawWeightLabel(
    Canvas canvas,
    String text,
    Offset position,
    bool highlighted,
  ) {
    final rectPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = highlighted ? const Color(0xFF28734B) : Colors.grey[400]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: position, width: 80, height: 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, rectPaint);
    canvas.drawRRect(rect, borderPaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: highlighted ? const Color(0xFF28734B) : Colors.grey[600]!,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(_NetworkPainter oldDelegate) => true;
}

class _DecisionBoundaryPainter extends CustomPainter {
  final List<DataPoint> dataset;
  final List<double> weights;

  _DecisionBoundaryPainter({required this.dataset, required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final x = padding + plotWidth * i / 4;
      final y = padding + plotHeight * i / 4;
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        gridPaint,
      );
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }

    // Draw decision boundary
    if (weights[1] != 0) {
      final x1Start = 0.0;
      final x1End = 3.0;
      final x2Start = -(weights[0] * x1Start + weights[2]) / weights[1];
      final x2End = -(weights[0] * x1End + weights[2]) / weights[1];

      final boundaryPaint = Paint()
        ..color = Colors.blue
        ..strokeWidth = 3;
      canvas.drawLine(
        Offset(
          padding + x1Start / 3.0 * plotWidth,
          size.height - padding - x2Start / 3.0 * plotHeight,
        ),
        Offset(
          padding + x1End / 3.0 * plotWidth,
          size.height - padding - x2End / 3.0 * plotHeight,
        ),
        boundaryPaint,
      );
    }

    // Draw data points
    for (var point in dataset) {
      final x = padding + (point.x1 / 3.0) * plotWidth;
      final y = size.height - padding - (point.x2 / 3.0) * plotHeight;

      final pointPaint = Paint()
        ..color = point.label == 1 ? Colors.green : Colors.red
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 8, pointPaint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(x, y), 8, borderPaint);
    }
  }

  @override
  bool shouldRepaint(_DecisionBoundaryPainter oldDelegate) => true;
}
