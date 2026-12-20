import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// SC-4: Supervised Learning: Backpropagation and RBF
///
/// Compare Backpropagation and Radial Basis Function networks
class Sc4Sim extends StatefulWidget {
  const Sc4Sim({super.key});

  @override
  State<Sc4Sim> createState() => _Sc4SimState();
}

enum NetworkType { backpropagation, rbf }

class _Sc4SimState extends State<Sc4Sim> {
  NetworkType _networkType = NetworkType.backpropagation;
  double _learningRate = 0.1;
  int _hiddenNeurons = 3;
  int _trainingEpoch = 0;
  double _error = 1.0;

  // Network state
  List<List<double>> _inputToHidden = [
    [0.5, -0.3],
    [0.4, 0.6],
    [0.2, -0.1],
  ];
  List<double> _hiddenToOutput = [0.7, -0.2, 0.5];
  List<double> _hiddenBias = [0.1, -0.1, 0.0];
  double _outputBias = 0.0;

  List<double> _inputValues = [0.8, 0.6];
  double _targetOutput = 0.9;
  List<double> _hiddenOutputs = [0, 0, 0];
  double _finalOutput = 0;
  double _currentError = 0;

  // Animation
  bool _isAnimating = false;
  int _animationStage = 0;
  bool _isPaused = false;
  Timer? _animationTimer;

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  double _sigmoid(double x) => 1 / (1 + math.exp(-x));
  double _sigmoidDerivative(double x) {
    final s = _sigmoid(x);
    return s * (1 - s);
  }

  void _forwardPass() {
    // Hidden layer
    final hidden = List<double>.generate(_hiddenNeurons, (i) {
      final net =
          _inputValues[0] * _inputToHidden[i][0] +
          _inputValues[1] * _inputToHidden[i][1] +
          _hiddenBias[i];
      return _sigmoid(net);
    });

    setState(() => _hiddenOutputs = hidden);

    // Output layer
    final outputNet =
        hidden.asMap().entries.fold(
          0.0,
          (sum, entry) => sum + entry.value * _hiddenToOutput[entry.key],
        ) +
        _outputBias;
    final output = _sigmoid(outputNet);

    setState(() {
      _finalOutput = output;
      _currentError = _targetOutput - output;
    });
  }

  void _backwardPass() {
    _forwardPass();

    // Output gradient
    final outputGradient = _currentError * _sigmoidDerivative(_finalOutput);

    // Hidden gradients
    final hiddenGradients = List<double>.generate(_hiddenNeurons, (i) {
      return outputGradient *
          _hiddenToOutput[i] *
          _sigmoidDerivative(_hiddenOutputs[i]);
    });

    // Update weights
    setState(() {
      // Hidden to output
      _hiddenToOutput = List<double>.generate(
        _hiddenNeurons,
        (i) =>
            _hiddenToOutput[i] +
            _learningRate * outputGradient * _hiddenOutputs[i],
      );
      _outputBias += _learningRate * outputGradient;

      // Input to hidden
      _inputToHidden = List<List<double>>.generate(
        _hiddenNeurons,
        (i) => [
          _inputToHidden[i][0] +
              _learningRate * hiddenGradients[i] * _inputValues[0],
          _inputToHidden[i][1] +
              _learningRate * hiddenGradients[i] * _inputValues[1],
        ],
      );
      _hiddenBias = List<double>.generate(
        _hiddenNeurons,
        (i) => _hiddenBias[i] + _learningRate * hiddenGradients[i],
      );

      _error = _currentError.abs();
      _trainingEpoch++;
    });
  }

  void _reset() {
    _animationTimer?.cancel();
    setState(() {
      _inputToHidden = [
        [0.5, -0.3],
        [0.4, 0.6],
        [0.2, -0.1],
      ];
      _hiddenToOutput = [0.7, -0.2, 0.5];
      _hiddenBias = [0.1, -0.1, 0.0];
      _outputBias = 0.0;
      _trainingEpoch = 0;
      _error = 1.0;
      _hiddenOutputs = [0, 0, 0];
      _finalOutput = 0;
      _currentError = 0;
      _isAnimating = false;
      _animationStage = 0;
      _isPaused = false;
    });
  }

  void _startAnimation() {
    if (_isAnimating) return;
    setState(() {
      _isAnimating = true;
      _animationStage = 1;
      _isPaused = false;
    });
    _runAnimationStage();
  }

  void _runAnimationStage() {
    _animationTimer?.cancel();
    if (!_isAnimating || _isPaused) return;

    if (_animationStage == 1) {
      _animationTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() => _animationStage = 2);
        _forwardPass();
        _runAnimationStage();
      });
    } else if (_animationStage == 2) {
      _animationTimer = Timer(const Duration(milliseconds: 1200), () {
        setState(() => _animationStage = 3);
        _runAnimationStage();
      });
    } else if (_animationStage == 3) {
      _animationTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() => _animationStage = 4);
        _runAnimationStage();
      });
    } else if (_animationStage == 4) {
      _animationTimer = Timer(const Duration(milliseconds: 1200), () {
        setState(() => _animationStage = 5);
        _runAnimationStage();
      });
    } else if (_animationStage == 5) {
      _animationTimer = Timer(const Duration(milliseconds: 1200), () {
        _backwardPass();
        setState(() {
          _animationStage = 0;
          _isAnimating = false;
        });
      });
    }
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
              _buildNetworkSelector(),
              const SizedBox(height: 16),
              _buildParameters(),
              const SizedBox(height: 16),
              _buildTrainingControls(),
              const SizedBox(height: 16),
              _buildAnimationControls(),
              const SizedBox(height: 16),
              _buildNetworkVisualization(),
              const SizedBox(height: 16),
              _buildDetails(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Network Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Backpropagation'),
                    selected: _networkType == NetworkType.backpropagation,
                    onSelected: (selected) {
                      if (selected) {
                        setState(
                          () => _networkType = NetworkType.backpropagation,
                        );
                        _reset();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('RBF Network'),
                    selected: _networkType == NetworkType.rbf,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _networkType = NetworkType.rbf);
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
              max: 1.0,
              divisions: 99,
              onChanged: (value) => setState(() => _learningRate = value),
            ),
            Text('Hidden Neurons: $_hiddenNeurons'),
            const SizedBox(height: 8),
            const Text(
              '(Fixed for this demonstration)',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingControls() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Training',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _backwardPass,
                    child: const Text('Train Step'),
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
              'Epoch: $_trainingEpoch',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Error: ${_error.toStringAsFixed(4)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Output: ${_finalOutput.toStringAsFixed(4)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Target: ${_targetOutput.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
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
              'Training Animation',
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
                  label: const Text('Animate'),
                ),
                ElevatedButton.icon(
                  onPressed: !_isAnimating
                      ? null
                      : () {
                          setState(() => _isPaused = !_isPaused);
                          if (!_isPaused) _runAnimationStage();
                        },
                  icon: Icon(
                    _isPaused ? Icons.play_arrow : Icons.pause,
                    size: 18,
                  ),
                  label: Text(_isPaused ? 'Resume' : 'Pause'),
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
        return 'Step 1: Input layer';
      case 2:
        return 'Step 2: Forward to hidden layer';
      case 3:
        return 'Step 3: Forward to output';
      case 4:
        return 'Step 4: Calculate error';
      case 5:
        return 'Step 5: Backpropagate and update weights';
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
            Text(
              _networkType == NetworkType.backpropagation
                  ? 'Backpropagation Network'
                  : 'RBF Network',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _NetworkVisualizationPainter(
                  inputValues: _inputValues,
                  hiddenOutputs: _hiddenOutputs,
                  finalOutput: _finalOutput,
                  animationStage: _animationStage,
                  networkType: _networkType,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _networkType == NetworkType.backpropagation
                  ? 'Backpropagation Details'
                  : 'RBF Network Details',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_networkType == NetworkType.backpropagation) ...[
              const Text('â€¢ Multi-layer feed-forward network'),
              const Text('â€¢ Gradient descent with chain rule'),
              const Text('â€¢ Error backpropagation from output to input'),
              const Text('â€¢ Sigmoid activation in hidden and output layers'),
              const Text('â€¢ Suitable for complex non-linear problems'),
            ] else ...[
              const Text('â€¢ Radial Basis Function network'),
              const Text('â€¢ Hidden layer uses RBF kernels (Gaussian)'),
              const Text('â€¢ Output is linear combination of RBFs'),
              const Text('â€¢ Fast training, good interpolation'),
              const Text('â€¢ Requires choosing centers and widths'),
            ],
          ],
        ),
      ),
    );
  }
}

class _NetworkVisualizationPainter extends CustomPainter {
  final List<double> inputValues;
  final List<double> hiddenOutputs;
  final double finalOutput;
  final int animationStage;
  final NetworkType networkType;

  _NetworkVisualizationPainter({
    required this.inputValues,
    required this.hiddenOutputs,
    required this.finalOutput,
    required this.animationStage,
    required this.networkType,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Input layer
    final inputY = [size.height * 0.35, size.height * 0.65];
    for (var i = 0; i < 2; i++) {
      paint.color = animationStage >= 1
          ? const Color(0xFF28734B)
          : Colors.grey[300]!;
      strokePaint.color = animationStage >= 1
          ? const Color(0xFF28734B)
          : Colors.grey[600]!;
      canvas.drawCircle(Offset(size.width * 0.15, inputY[i]), 25, paint);
      canvas.drawCircle(Offset(size.width * 0.15, inputY[i]), 25, strokePaint);

      _drawText(
        canvas,
        'x${i + 1}',
        Offset(size.width * 0.15, inputY[i]),
        animationStage >= 1,
      );
    }

    // Hidden layer
    final hiddenY = List.generate(3, (i) => size.height * (0.25 + i * 0.25));
    for (var i = 0; i < 3; i++) {
      paint.color = animationStage >= 2
          ? Colors.orange[200]!
          : Colors.grey[300]!;
      strokePaint.color = animationStage >= 2
          ? Colors.orange
          : Colors.grey[600]!;
      canvas.drawCircle(Offset(size.width * 0.5, hiddenY[i]), 25, paint);
      canvas.drawCircle(Offset(size.width * 0.5, hiddenY[i]), 25, strokePaint);

      _drawText(
        canvas,
        'h${i + 1}',
        Offset(size.width * 0.5, hiddenY[i]),
        animationStage >= 2,
      );
    }

    // Output layer
    paint.color = animationStage >= 3
        ? const Color(0xFF28734B)
        : Colors.grey[300]!;
    strokePaint.color = animationStage >= 3
        ? const Color(0xFF28734B)
        : Colors.grey[600]!;
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.5), 30, paint);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.5),
      30,
      strokePaint,
    );

    _drawText(
      canvas,
      'y',
      Offset(size.width * 0.85, size.height * 0.5),
      animationStage >= 3,
    );

    // Connections (simplified)
    strokePaint.color = Colors.grey[400]!;
    strokePaint.strokeWidth = 1;
    for (var i = 0; i < 2; i++) {
      for (var j = 0; j < 3; j++) {
        canvas.drawLine(
          Offset(size.width * 0.15 + 25, inputY[i]),
          Offset(size.width * 0.5 - 25, hiddenY[j]),
          strokePaint,
        );
      }
    }
    for (var j = 0; j < 3; j++) {
      canvas.drawLine(
        Offset(size.width * 0.5 + 25, hiddenY[j]),
        Offset(size.width * 0.85 - 30, size.height * 0.5),
        strokePaint,
      );
    }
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
          fontSize: 14,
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

  @override
  bool shouldRepaint(_NetworkVisualizationPainter oldDelegate) => true;
}
