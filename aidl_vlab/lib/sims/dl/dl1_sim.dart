import 'dart:math' as math;
import 'package:flutter/material.dart';

/// DL-1: Activation Function Explorer
/// 
/// Interactive simulation exploring different activation functions used in neural networks.
/// Users can select various activation functions and adjust input values to see how they transform data.
class Dl1Sim extends StatefulWidget {
  const Dl1Sim({super.key});

  @override
  State<Dl1Sim> createState() => _Dl1SimState();
}

class _Dl1SimState extends State<Dl1Sim> {
  String _selectedActivation = 'ReLU';
  double _inputValue = 1.0;

  final List<ActivationFunction> _activations = [
    ActivationFunction(
      name: 'Step',
      formula: 'f(x) = 0 if x < 0, otherwise 1',
      description: 'Produces either 0 or 1 depending on whether the input is negative or non-negative. It is a simple threshold function.',
    ),
    ActivationFunction(
      name: 'Linear',
      formula: 'f(x) = x',
      description: 'Returns the input unchanged. It is commonly used in the output layer of regression models.',
    ),
    ActivationFunction(
      name: 'Sigmoid',
      formula: 'f(x) = 1 / (1 + e⁻ˣ)',
      description: 'Maps every input to a value between 0 and 1. It is commonly used for binary classification outputs.',
    ),
    ActivationFunction(
      name: 'Tanh',
      formula: 'f(x) = tanh(x)',
      description: 'Maps inputs between -1 and 1. Its output is centered around zero.',
    ),
    ActivationFunction(
      name: 'ReLU',
      formula: 'f(x) = max(0, x)',
      description: 'Returns zero for negative inputs and the input itself for positive values. It is widely used in hidden neural-network layers.',
    ),
    ActivationFunction(
      name: 'Leaky ReLU',
      formula: 'f(x) = max(0.01x, x)',
      description: 'Allows a small negative output for negative inputs instead of setting every negative value to zero.',
    ),
    ActivationFunction(
      name: 'PReLU',
      formula: 'f(x) = x if x > 0, otherwise 0.25x',
      description: 'Parametric ReLU uses a configurable negative slope. This example uses alpha = 0.25.',
    ),
    ActivationFunction(
      name: 'ELU',
      formula: 'f(x) = x if x > 0, otherwise α(eˣ − 1)',
      description: 'Uses a smooth exponential curve for negative inputs and a linear output for positive inputs. This example uses alpha = 1.',
    ),
    ActivationFunction(
      name: 'SELU',
      formula: 'f(x) = λx if x > 0, otherwise λα(eˣ − 1)',
      description: 'Scaled ELU uses fixed scaling constants and is designed to support self-normalizing neural networks.',
    ),
    ActivationFunction(
      name: 'Softplus',
      formula: 'f(x) = ln(1 + eˣ)',
      description: 'A smooth approximation of ReLU. It produces positive outputs without a sharp corner at zero.',
    ),
    ActivationFunction(
      name: 'Swish',
      formula: 'f(x) = x × sigmoid(x)',
      description: 'A smooth activation function that multiplies the input by its sigmoid value. It is used in several deep learning architectures.',
    ),
    ActivationFunction(
      name: 'GELU',
      formula: 'f(x) ≈ 0.5x(1 + tanh(√(2/π)(x + 0.044715x³)))',
      description: 'Gaussian Error Linear Unit smoothly scales inputs according to their value. It is commonly used in Transformer models.',
    ),
  ];

  double _activate(String name, double x) {
    const alpha = 1.0;
    const preluAlpha = 0.25;

    switch (name) {
      case 'Step':
        return x < 0 ? 0 : 1;
      case 'Linear':
        return x;
      case 'Sigmoid':
        return _sigmoid(x);
      case 'Tanh':
        return _tanh(x);
      case 'ReLU':
        return math.max(0, x);
      case 'Leaky ReLU':
        return x >= 0 ? x : 0.01 * x;
      case 'PReLU':
        return x >= 0 ? x : preluAlpha * x;
      case 'ELU':
        return x >= 0 ? x : alpha * (math.exp(x) - 1);
      case 'SELU':
        const lambda = 1.0507;
        const seluAlpha = 1.67326;
        return x >= 0 ? lambda * x : lambda * seluAlpha * (math.exp(x) - 1);
      case 'Softplus':
        return math.log(1 + math.exp(x));
      case 'Swish':
        return x * _sigmoid(x);
      case 'GELU':
        const coefficient = 0.7978845608; // sqrt(2/pi)
        final inner = coefficient * (x + 0.044715 * math.pow(x, 3));
        return 0.5 * x * (1 + _tanh(inner));
      default:
        return x;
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

  String _formatNumber(double value) {
    return value.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final selectedFunction = _activations.firstWhere(
      (f) => f.name == _selectedActivation,
      orElse: () => _activations[4],
    );
    final output = _activate(_selectedActivation, _inputValue);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DL-1: Activation Function Explorer'),
        backgroundColor: const Color(0xFF6A1B9A),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFAB47BC).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DEEP LEARNING · DL-1',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6A1B9A),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Activation Function Explorer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore how different activation functions transform neural network inputs.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 1. Choose Activation Function
              const Text(
                '1. Choose an activation function',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _activations.map((func) {
                  final isSelected = func.name == _selectedActivation;
                  return FilterChip(
                    label: Text(func.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedActivation = func.name);
                    },
                    backgroundColor: Colors.white,
                    selectedColor: const Color(0xFF6A1B9A).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF6A1B9A),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF6A1B9A) : Colors.black87,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Selected Function Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SELECTED FUNCTION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      selectedFunction.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        selectedFunction.formula,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      selectedFunction.description,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Input Slider
              const Text(
                '2. Change the input value (x)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _inputValue,
                      min: -5.0,
                      max: 5.0,
                      divisions: 100,
                      activeColor: const Color(0xFF6A1B9A),
                      label: _formatNumber(_inputValue),
                      onChanged: (value) => setState(() => _inputValue = value),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      _formatNumber(_inputValue),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6A1B9A),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('-5', style: TextStyle(color: Colors.grey.shade600)),
                  Text('0', style: TextStyle(color: Colors.grey.shade600)),
                  Text('5', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
              const SizedBox(height: 24),

              // Output Result
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF6A1B9A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF6A1B9A).withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OUTPUT VALUE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'f(${_formatNumber(_inputValue)})',
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          '=',
                          style: TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _formatNumber(output),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6A1B9A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 3. Function Graph
              const Text(
                '3. Function graph',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'The curve updates when you select a function.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: CustomPaint(
                  painter: ActivationGraphPainter(
                    activationName: _selectedActivation,
                    activateFunction: _activate,
                    currentInput: _inputValue,
                    currentOutput: output,
                  ),
                  size: const Size(double.infinity, 300),
                ),
              ),
              const SizedBox(height: 16),

              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 3,
                    color: const Color(0xFF6A1B9A),
                  ),
                  const SizedBox(width: 8),
                  const Text('Activation curve', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 24),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Current input', style: TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 24),

              // Learning Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'What to observe',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Try both negative and positive input values. Notice how each activation function produces a different output. Activation functions help neural networks learn non-linear patterns.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActivationFunction {
  final String name;
  final String formula;
  final String description;

  ActivationFunction({
    required this.name,
    required this.formula,
    required this.description,
  });
}

class ActivationGraphPainter extends CustomPainter {
  final String activationName;
  final double Function(String, double) activateFunction;
  final double currentInput;
  final double currentOutput;

  ActivationGraphPainter({
    required this.activationName,
    required this.activateFunction,
    required this.currentInput,
    required this.currentOutput,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final graphWidth = size.width - 2 * padding;
    final graphHeight = size.height - 2 * padding;

    // Calculate graph points
    final points = <Offset>[];
    var minY = 0.0;
    var maxY = 1.0;

    for (var i = 0; i <= 200; i++) {
      final x = -5 + i * 0.05;
      final y = activateFunction(activationName, x);
      points.add(Offset(x, y));
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }

    // Add padding to y-range
    if (maxY - minY < 0.001) {
      minY -= 1;
      maxY += 1;
    }
    final yPadding = (maxY - minY) * 0.08;
    minY -= yPadding;
    maxY += yPadding;

    // Transform functions
    double toCanvasX(double x) => padding + ((x + 5) / 10) * graphWidth;
    double toCanvasY(double y) => padding + ((maxY - y) / (maxY - minY)) * graphHeight;

    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    for (var value in [-5.0, -2.5, 0.0, 2.5, 5.0]) {
      final x = toCanvasX(value);
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        gridPaint,
      );
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    // X-axis
    final zeroY = toCanvasY(0);
    canvas.drawLine(
      Offset(padding, zeroY),
      Offset(size.width - padding, zeroY),
      axisPaint,
    );

    // Y-axis
    final zeroX = toCanvasX(0);
    canvas.drawLine(
      Offset(zeroX, padding),
      Offset(zeroX, size.height - padding),
      axisPaint,
    );

    // Draw axis labels
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (var value in [-5.0, 0.0, 5.0]) {
      textPainter.text = TextSpan(
        text: value.toStringAsFixed(value == value.toInt() ? 0 : 1),
        style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(toCanvasX(value) - textPainter.width / 2, size.height - padding + 8),
      );
    }

    // Draw activation curve
    final curvePaint = Paint()
      ..color = const Color(0xFF6A1B9A)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final canvasPoint = Offset(toCanvasX(point.dx), toCanvasY(point.dy));
      if (i == 0) {
        path.moveTo(canvasPoint.dx, canvasPoint.dy);
      } else {
        path.lineTo(canvasPoint.dx, canvasPoint.dy);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Draw current input marker line
    final markerLinePaint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final inputX = toCanvasX(currentInput);
    canvas.drawLine(
      Offset(inputX, padding),
      Offset(inputX, size.height - padding),
      markerLinePaint,
    );

    // Draw current point
    final pointPaint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(toCanvasX(currentInput), toCanvasY(currentOutput)),
      6,
      pointPaint,
    );

    // Draw point border
    final pointBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(
      Offset(toCanvasX(currentInput), toCanvasY(currentOutput)),
      6,
      pointBorderPaint,
    );
  }

  @override
  bool shouldRepaint(ActivationGraphPainter oldDelegate) {
    return oldDelegate.activationName != activationName ||
        oldDelegate.currentInput != currentInput ||
        oldDelegate.currentOutput != currentOutput;
  }
}
