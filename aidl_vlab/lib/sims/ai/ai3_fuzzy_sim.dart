import 'package:flutter/material.dart';

import 'dart:math' as math;

/// AI-3: Fuzzy Logic Simulator
///
/// Fuzzy logic system with membership functions and defuzzification
class Ai3FuzzySim extends StatefulWidget {
  const Ai3FuzzySim({super.key});

  @override
  State<Ai3FuzzySim> createState() => _Ai3FuzzySimState();
}

class _Ai3FuzzySimState extends State<Ai3FuzzySim> {
  double _temperature = 20.0;
  double _fanSpeed = 0.0;

  // Membership functions for temperature
  double _cold(double temp) {
    if (temp <= 10) return 1.0;
    if (temp >= 20) return 0.0;
    return (20 - temp) / 10;
  }

  double _medium(double temp) {
    if (temp <= 15 || temp >= 25) return 0.0;
    if (temp == 20) return 1.0;
    if (temp < 20) return (temp - 15) / 5;
    return (25 - temp) / 5;
  }

  double _hot(double temp) {
    if (temp <= 20) return 0.0;
    if (temp >= 30) return 1.0;
    return (temp - 20) / 10;
  }

  void _computeFuzzyOutput() {
    final coldDegree = _cold(_temperature);
    final mediumDegree = _medium(_temperature);
    final hotDegree = _hot(_temperature);

    // Rule-based inference
    final lowSpeed = coldDegree;
    final mediumSpeed = mediumDegree;
    final highSpeed = hotDegree;

    // Defuzzification (weighted average)
    final numerator = lowSpeed * 20 + mediumSpeed * 50 + highSpeed * 80;
    final denominator = lowSpeed + mediumSpeed + highSpeed;

    setState(() {
      _fanSpeed = denominator > 0 ? numerator / denominator : 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _computeFuzzyOutput();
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
              _buildInputControl(),
              const SizedBox(height: 16),
              _buildMembershipPlot(),
              const SizedBox(height: 16),
              _buildOutput(),
              const SizedBox(height: 16),
              _buildRules(),
              const SizedBox(height: 16),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputControl() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Input Temperature',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Temperature: ${_temperature.toStringAsFixed(1)}Â°C'),
            Slider(
              value: _temperature,
              min: 0,
              max: 40,
              divisions: 40,
              onChanged: (value) {
                setState(() => _temperature = value);
                _computeFuzzyOutput();
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Cold: ${_cold(_temperature).toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.blue),
            ),
            Text(
              'Medium: ${_medium(_temperature).toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.orange),
            ),
            Text(
              'Hot: ${_hot(_temperature).toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipPlot() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Membership Functions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: CustomPaint(
                painter: _MembershipPainter(
                  temperature: _temperature,
                  cold: _cold,
                  medium: _medium,
                  hot: _hot,
                ),
                size: const Size(double.infinity, 200),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutput() {
    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fuzzy Output',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Fan Speed: ${_fanSpeed.toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _fanSpeed / 100,
              minHeight: 20,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRules() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fuzzy Rules',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('IF temperature is COLD THEN fan speed is LOW'),
            const Text('IF temperature is MEDIUM THEN fan speed is MEDIUM'),
            const Text('IF temperature is HOT THEN fan speed is HIGH'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fuzzy Logic System',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('1. Fuzzification: Convert crisp input to fuzzy values'),
            const Text('2. Rule Evaluation: Apply fuzzy rules'),
            const Text('3. Inference: Combine rule outputs'),
            const Text(
              '4. Defuzzification: Convert fuzzy output to crisp value',
            ),
            const SizedBox(height: 8),
            const Text('â€¢ Handles uncertainty and imprecision'),
            const Text('â€¢ Uses linguistic variables (cold, medium, hot)'),
            const Text('â€¢ Common in control systems'),
          ],
        ),
      ),
    );
  }
}

class _MembershipPainter extends CustomPainter {
  final double temperature;
  final double Function(double) cold;
  final double Function(double) medium;
  final double Function(double) hot;

  _MembershipPainter({
    required this.temperature,
    required this.cold,
    required this.medium,
    required this.hot,
  });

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

    // Draw membership functions
    final colors = [Colors.blue, Colors.orange, Colors.red];
    final functions = [cold, medium, hot];

    for (var i = 0; i < functions.length; i++) {
      final path = Path();
      bool started = false;

      for (var t = 0.0; t <= 40.0; t += 0.5) {
        final x = padding + (t / 40.0) * plotWidth;
        final y = size.height - padding - functions[i](t) * plotHeight;

        if (!started) {
          path.moveTo(x, y);
          started = true;
        } else {
          path.lineTo(x, y);
        }
      }

      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, paint);
    }

    // Draw current temperature marker
    final markerX = padding + (temperature / 40.0) * plotWidth;
    final markerPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(markerX, padding),
      Offset(markerX, size.height - padding),
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(_MembershipPainter oldDelegate) => true;
}
