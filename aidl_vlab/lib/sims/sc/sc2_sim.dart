import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// SC-2: Activation Function Explorer
///
/// Interactive exploration of neural network activation functions:
/// Step, Sigmoid, Tanh, ReLU, Leaky ReLU, and Softmax.
/// Users can compare functions, view derivatives, and explore properties.
class Sc2Sim extends StatefulWidget {
  const Sc2Sim({super.key});

  @override
  State<Sc2Sim> createState() => _Sc2SimState();
}

enum ActivationFunction {
  step(
    'Step',
    'f(x) = 0 if x < 0, otherwise 1',
    'McCulloch-Pitts neuron activation. Produces binary output based on a threshold.',
    'f\'(x) = 0 (undefined at x=0)',
  ),
  sigmoid(
    'Sigmoid',
    'f(x) = 1 / (1 + eâ»Ë£)',
    'Smooth S-shaped curve mapping inputs to (0, 1). Common in early neural networks.',
    'f\'(x) = f(x)(1 - f(x))',
  ),
  tanh(
    'Tanh',
    'f(x) = tanh(x) = (eË£ - eâ»Ë£) / (eË£ + eâ»Ë£)',
    'Maps inputs to (-1, 1). Zero-centered, often performs better than sigmoid.',
    'f\'(x) = 1 - f(x)Â²',
  ),
  relu(
    'ReLU',
    'f(x) = max(0, x)',
    'Rectified Linear Unit. Simple and efficient, widely used in modern deep networks.',
    'f\'(x) = 1 if x > 0, else 0',
  ),
  leakyRelu(
    'Leaky ReLU',
    'f(x) = max(0.01x, x)',
    'Variant of ReLU allowing small negative values. Addresses the dying ReLU problem.',
    'f\'(x) = 1 if x > 0, else 0.01',
  ),
  softmax(
    'Softmax',
    'softmax(xáµ¢) = eË£â± / Î£â±¼ eË£Ê²',
    'Converts vector of values into probability distribution. Used in multi-class classification.',
    'Complex - involves Jacobian matrix',
  );

  final String displayName;
  final String formula;
  final String description;
  final String derivative;

  const ActivationFunction(
    this.displayName,
    this.formula,
    this.description,
    this.derivative,
  );
}

class _Sc2SimState extends State<Sc2Sim> {
  ActivationFunction _selectedActivation = ActivationFunction.sigmoid;
  double _inputValue = 0.0;
  bool _showDerivative = false;
  double _xMin = -5.0;
  double _xMax = 5.0;
  bool _comparisonMode = false;
  Set<ActivationFunction> _comparedActivations = {};

  // Animation state
  bool _isAnimating = false;
  int _animationStage =
      0; // 0: idle, 1: input, 2: function, 3: output, 4: graph
  bool _isPaused = false;
  Timer? _animationTimer;

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  double _activate(ActivationFunction fn, double x) {
    switch (fn) {
      case ActivationFunction.step:
        return x >= 0 ? 1.0 : 0.0;
      case ActivationFunction.sigmoid:
        return _sigmoid(x);
      case ActivationFunction.tanh:
        return _tanh(x);
      case ActivationFunction.relu:
        return math.max(0, x);
      case ActivationFunction.leakyRelu:
        return x > 0 ? x : 0.01 * x;
      case ActivationFunction.softmax:
        return _sigmoid(x); // Approximation for visualization
    }
  }

  double _tanh(double x) {
    if (x > 20) return 1.0;
    if (x < -20) return -1.0;
    final exp2x = math.exp(2 * x);
    return (exp2x - 1) / (exp2x + 1);
  }

  double _sigmoid(double x) {
    if (x >= 0) {
      return 1 / (1 + math.exp(-x));
    }
    final expX = math.exp(x);
    return expX / (1 + expX);
  }

  double _derivative(ActivationFunction fn, double x) {
    switch (fn) {
      case ActivationFunction.step:
        return 0.0;
      case ActivationFunction.sigmoid:
        final s = _sigmoid(x);
        return s * (1 - s);
      case ActivationFunction.tanh:
        final t = _tanh(x);
        return 1 - t * t;
      case ActivationFunction.relu:
        return x > 0 ? 1.0 : 0.0;
      case ActivationFunction.leakyRelu:
        return x > 0 ? 1.0 : 0.01;
      case ActivationFunction.softmax:
        final s = _sigmoid(x);
        return s * (1 - s);
    }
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
      _animationTimer = Timer(const Duration(milliseconds: 1500), () {
        setState(() {
          _isAnimating = false;
          _animationStage = 0;
        });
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
    if (_animationStage < 4) {
      setState(() => _animationStage++);
    }
  }

  void _resetAnimation() {
    _animationTimer?.cancel();
    setState(() {
      _isAnimating = false;
      _animationStage = 0;
      _isPaused = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final output = _activate(_selectedActivation, _inputValue);
    final derivativeValue = _derivative(_selectedActivation, _inputValue);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFunctionSelector(),
              const SizedBox(height: 16),
              _buildFunctionDetails(),
              const SizedBox(height: 16),
              _buildInputControls(output, derivativeValue),
              const SizedBox(height: 16),
              _buildOptions(),
              if (_comparisonMode) ...[
                const SizedBox(height: 16),
                _buildComparisonSelector(),
              ],
              const SizedBox(height: 16),
              _buildRangeControls(),
              const SizedBox(height: 24),
              _buildAnimationControls(),
              const SizedBox(height: 16),
              _buildNetworkVisualization(output),
              const SizedBox(height: 24),
              _buildFunctionPlot(),
              const SizedBox(height: 16),
              _buildProperties(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFunctionSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Activation Function',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ActivationFunction.values.map((fn) {
                return ChoiceChip(
                  label: Text(fn.displayName),
                  selected: _selectedActivation == fn,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedActivation = fn;
                        _resetAnimation();
                      });
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFunctionDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Function Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Formula:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              _selectedActivation.formula,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text('Description:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(_selectedActivation.description),
            const SizedBox(height: 12),
            Text('Derivative:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              _selectedActivation.derivative,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputControls(double output, double derivativeValue) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Input Value (x): ${_inputValue.toFixed(2)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Slider(
              value: _inputValue,
              min: _xMin,
              max: _xMax,
              divisions: (((_xMax - _xMin) * 10).toInt()),
              onChanged: (value) {
                setState(() {
                  _inputValue = value;
                  _resetAnimation();
                });
              },
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'f(${_inputValue.toFixed(2)}) = ${output.toFixed(4)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'f\'(${_inputValue.toFixed(2)}) = ${derivativeValue.toFixed(4)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CheckboxListTile(
              title: const Text('Show Derivative'),
              value: _showDerivative,
              onChanged: (value) =>
                  setState(() => _showDerivative = value ?? false),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              title: const Text('Comparison Mode'),
              value: _comparisonMode,
              onChanged: (value) {
                setState(() {
                  _comparisonMode = value ?? false;
                  if (!_comparisonMode) _comparedActivations.clear();
                });
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Functions to Compare',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ActivationFunction.values.map((fn) {
                return FilterChip(
                  label: Text(fn.displayName),
                  selected: _comparedActivations.contains(fn),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _comparedActivations.add(fn);
                      } else {
                        _comparedActivations.remove(fn);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (_comparedActivations.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Comparing ${_comparedActivations.length} function(s): ${_comparedActivations.map((f) => f.displayName).join(", ")}',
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

  Widget _buildRangeControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plot Range',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('X Min: ${_xMin.toInt()}'),
            Slider(
              value: _xMin,
              min: -10,
              max: 0,
              divisions: 10,
              onChanged: (value) => setState(() => _xMin = value),
            ),
            Text('X Max: ${_xMax.toInt()}'),
            Slider(
              value: _xMax,
              min: 0,
              max: 10,
              divisions: 10,
              onChanged: (value) => setState(() => _xMax = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimationControls() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activation Function Execution',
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
                  label: const Text('Run'),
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
                  onPressed: !_isPaused || _animationStage >= 4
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
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkVisualization(double output) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Processing Flow',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: CustomPaint(
                painter: _ActivationFlowPainter(
                  inputValue: _inputValue,
                  output: output,
                  functionName: _selectedActivation.displayName,
                  animationStage: _animationStage,
                ),
                size: const Size(double.infinity, 200),
              ),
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
        return 'Step 1: Input value';
      case 2:
        return 'Step 2: Applying activation function';
      case 3:
        return 'Step 3: Output generated';
      case 4:
        return 'Step 4: Visualizing on graph';
      default:
        return '';
    }
  }

  Widget _buildFunctionPlot() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showDerivative ? 'Derivative Plot' : 'Function Plot',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _FunctionPlotPainter(
                  selectedFunction: _selectedActivation,
                  comparedFunctions: _comparisonMode
                      ? _comparedActivations.toList()
                      : [],
                  showDerivative: _showDerivative,
                  xMin: _xMin,
                  xMax: _xMax,
                  currentX: _inputValue,
                  activateCallback: _activate,
                  derivativeCallback: _derivative,
                  highlightPoint: _animationStage == 4,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProperties() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Key Properties',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildProperty('Range', _getRange()),
            _buildProperty('Non-linear', _isNonLinear()),
            _buildProperty('Differentiable', _isDifferentiable()),
            _buildProperty('Zero-centered', _isZeroCentered()),
            _buildProperty('Common Use', _getCommonUse()),
          ],
        ),
      ),
    );
  }

  Widget _buildProperty(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getRange() {
    switch (_selectedActivation) {
      case ActivationFunction.step:
        return '[0, 1]';
      case ActivationFunction.sigmoid:
        return '(0, 1)';
      case ActivationFunction.tanh:
        return '(-1, 1)';
      case ActivationFunction.relu:
        return '[0, âˆž)';
      case ActivationFunction.leakyRelu:
        return '(-âˆž, âˆž)';
      case ActivationFunction.softmax:
        return '[0, 1]';
    }
  }

  String _isNonLinear() {
    return _selectedActivation == ActivationFunction.step ? 'No' : 'Yes';
  }

  String _isDifferentiable() {
    return _selectedActivation == ActivationFunction.step ||
            _selectedActivation == ActivationFunction.relu
        ? 'No (at some points)'
        : 'Yes';
  }

  String _isZeroCentered() {
    return _selectedActivation == ActivationFunction.tanh ? 'Yes' : 'No';
  }

  String _getCommonUse() {
    switch (_selectedActivation) {
      case ActivationFunction.step:
        return 'Binary classification, perceptrons';
      case ActivationFunction.sigmoid:
        return 'Binary classification output';
      case ActivationFunction.tanh:
        return 'Hidden layers in RNNs';
      case ActivationFunction.relu:
        return 'Hidden layers in deep networks';
      case ActivationFunction.leakyRelu:
        return 'Hidden layers (addresses dying ReLU)';
      case ActivationFunction.softmax:
        return 'Multi-class classification output';
    }
  }
}

extension on double {
  String toFixed(int decimals) => toStringAsFixed(decimals);
}

class _ActivationFlowPainter extends CustomPainter {
  final double inputValue;
  final double output;
  final String functionName;
  final int animationStage;

  _ActivationFlowPainter({
    required this.inputValue,
    required this.output,
    required this.functionName,
    required this.animationStage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Input node
    final inputCenter = Offset(size.width * 0.15, size.height * 0.5);
    paint.color = animationStage >= 1
        ? const Color(0xFF28734B)
        : Colors.grey[300]!;
    strokePaint.color = animationStage >= 1
        ? const Color(0xFF28734B)
        : Colors.grey[600]!;
    canvas.drawCircle(inputCenter, 40, paint);
    canvas.drawCircle(inputCenter, 40, strokePaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Input\nx = ${inputValue.toStringAsFixed(2)}',
        style: TextStyle(
          color: animationStage >= 1 ? Colors.white : Colors.black87,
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
        inputCenter.dx - textPainter.width / 2,
        inputCenter.dy - textPainter.height / 2,
      ),
    );

    // Connection line
    final lineStart = Offset(inputCenter.dx + 40, inputCenter.dy);
    final lineEnd = Offset(size.width * 0.5 - 80, size.height * 0.5);
    strokePaint.color = animationStage >= 2
        ? const Color(0xFF28734B)
        : Colors.grey[400]!;
    strokePaint.strokeWidth = animationStage >= 2 ? 3 : 2;
    canvas.drawLine(lineStart, lineEnd, strokePaint);

    // Arrow
    final arrowPaint = Paint()
      ..color = animationStage >= 2
          ? const Color(0xFF28734B)
          : Colors.grey[600]!
      ..style = PaintingStyle.fill;
    final arrowPath = Path();
    arrowPath.moveTo(lineEnd.dx, lineEnd.dy);
    arrowPath.lineTo(lineEnd.dx - 10, lineEnd.dy - 5);
    arrowPath.lineTo(lineEnd.dx - 10, lineEnd.dy + 5);
    arrowPath.close();
    canvas.drawPath(arrowPath, arrowPaint);

    // Function box
    final functionRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.5),
        width: 160,
        height: 80,
      ),
      const Radius.circular(8),
    );
    paint.color = Colors.white;
    strokePaint.color = animationStage >= 2
        ? const Color(0xFF800000)
        : Colors.grey[600]!;
    strokePaint.strokeWidth = animationStage >= 2 ? 3 : 2;
    canvas.drawRRect(functionRect, paint);
    canvas.drawRRect(functionRect, strokePaint);

    final functionTextPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$functionName\n',
            style: const TextStyle(
              color: Color(0xFF800000),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const TextSpan(
            text: 'f(x)',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    functionTextPainter.paint(
      canvas,
      Offset(
        size.width * 0.5 - functionTextPainter.width / 2,
        size.height * 0.5 - functionTextPainter.height / 2,
      ),
    );

    // Output connection
    final outputLineStart = Offset(size.width * 0.5 + 80, size.height * 0.5);
    final outputLineEnd = Offset(size.width * 0.85 - 40, size.height * 0.5);
    strokePaint.color = animationStage >= 3
        ? const Color(0xFF28734B)
        : Colors.grey[400]!;
    strokePaint.strokeWidth = animationStage >= 3 ? 3 : 2;
    canvas.drawLine(outputLineStart, outputLineEnd, strokePaint);

    final outputArrowPaint = Paint()
      ..color = animationStage >= 3
          ? const Color(0xFF28734B)
          : Colors.grey[600]!
      ..style = PaintingStyle.fill;
    final outputArrowPath = Path();
    outputArrowPath.moveTo(outputLineEnd.dx, outputLineEnd.dy);
    outputArrowPath.lineTo(outputLineEnd.dx - 10, outputLineEnd.dy - 5);
    outputArrowPath.lineTo(outputLineEnd.dx - 10, outputLineEnd.dy + 5);
    outputArrowPath.close();
    canvas.drawPath(outputArrowPath, outputArrowPaint);

    // Output node
    final outputCenter = Offset(size.width * 0.85, size.height * 0.5);
    paint.color = animationStage >= 3
        ? const Color(0xFF28734B)
        : Colors.grey[300]!;
    strokePaint.color = animationStage >= 3
        ? const Color(0xFF28734B)
        : Colors.grey[600]!;
    strokePaint.strokeWidth = 2;
    canvas.drawCircle(outputCenter, 40, paint);
    canvas.drawCircle(outputCenter, 40, strokePaint);

    final outputTextPainter = TextPainter(
      text: TextSpan(
        text:
            'Output\n${animationStage >= 3 ? output.toStringAsFixed(4) : "?"}',
        style: TextStyle(
          color: animationStage >= 3 ? Colors.white : Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    outputTextPainter.paint(
      canvas,
      Offset(
        outputCenter.dx - outputTextPainter.width / 2,
        outputCenter.dy - outputTextPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(_ActivationFlowPainter oldDelegate) =>
      oldDelegate.animationStage != animationStage ||
      oldDelegate.inputValue != inputValue ||
      oldDelegate.output != output;
}

class _FunctionPlotPainter extends CustomPainter {
  final ActivationFunction selectedFunction;
  final List<ActivationFunction> comparedFunctions;
  final bool showDerivative;
  final double xMin;
  final double xMax;
  final double currentX;
  final double Function(ActivationFunction, double) activateCallback;
  final double Function(ActivationFunction, double) derivativeCallback;
  final bool highlightPoint;

  _FunctionPlotPainter({
    required this.selectedFunction,
    required this.comparedFunctions,
    required this.showDerivative,
    required this.xMin,
    required this.xMax,
    required this.currentX,
    required this.activateCallback,
    required this.derivativeCallback,
    required this.highlightPoint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    // Calculate Y range
    final points = <double>[];
    for (var x = xMin; x <= xMax; x += (xMax - xMin) / 200) {
      final y = showDerivative
          ? derivativeCallback(selectedFunction, x)
          : activateCallback(selectedFunction, x);
      points.add(y);
    }
    final yMin = points.reduce(math.min);
    final yMax = points.reduce(math.max);
    final yRange = yMax - yMin;

    double xScale(double x) =>
        padding + ((x - xMin) / (xMax - xMin)) * plotWidth;
    double yScale(double y) =>
        size.height - padding - ((y - yMin) / yRange) * plotHeight;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final x = xMin + (xMax - xMin) * i / 4;
      final xPos = xScale(x);
      canvas.drawLine(
        Offset(xPos, padding),
        Offset(xPos, size.height - padding),
        gridPaint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: x.toStringAsFixed(1),
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(xPos - textPainter.width / 2, size.height - padding + 5),
      );
    }

    for (var i = 0; i <= 4; i++) {
      final y = yMin + yRange * i / 4;
      final yPos = yScale(y);
      canvas.drawLine(
        Offset(padding, yPos),
        Offset(size.width - padding, yPos),
        gridPaint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: y.toStringAsFixed(2),
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(padding - textPainter.width - 5, yPos - textPainter.height / 2),
      );
    }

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

    // Draw function(s)
    final functionsToPlot = comparedFunctions.isEmpty
        ? [selectedFunction]
        : comparedFunctions;
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
    ];

    for (var i = 0; i < functionsToPlot.length; i++) {
      final fn = functionsToPlot[i];
      final path = Path();
      bool started = false;

      for (var x = xMin; x <= xMax; x += (xMax - xMin) / 200) {
        final y = showDerivative
            ? derivativeCallback(fn, x)
            : activateCallback(fn, x);
        final point = Offset(xScale(x), yScale(y));

        if (!started) {
          path.moveTo(point.dx, point.dy);
          started = true;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }

      final linePaint = Paint()
        ..color = colors[i % colors.length]
        ..strokeWidth = functionsToPlot.length == 1 ? 3 : 2
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, linePaint);
    }

    // Draw current point
    if (highlightPoint) {
      final y = showDerivative
          ? derivativeCallback(selectedFunction, currentX)
          : activateCallback(selectedFunction, currentX);
      final point = Offset(xScale(currentX), yScale(y));

      final pointPaint = Paint()
        ..color = Colors.red
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, 6, pointPaint);

      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(point, 6, borderPaint);
    }
  }

  @override
  bool shouldRepaint(_FunctionPlotPainter oldDelegate) => true;
}
