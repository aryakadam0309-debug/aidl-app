import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-7: Design of Experiments (DOE)
///
/// Explore factorial experimental designs, main effects, and interactions.
/// Understand how to efficiently test multiple factors simultaneously.
class St7Sim extends StatefulWidget {
  const St7Sim({super.key});

  @override
  State<St7Sim> createState() => _St7SimState();
}

class _St7SimState extends State<St7Sim> {
  // Factors
  String _factorA = 'low'; // Temperature: low/high
  String _factorB = 'low'; // Pressure: low/high

  // Results storage for 2^2 factorial design
  Map<String, double?> _results = {
    'low_low': null,
    'low_high': null,
    'high_low': null,
    'high_high': null,
  };

  final _random = math.Random();

  // Simulated process parameters
  final double _baselineYield = 50.0;
  final double _tempEffect = 15.0; // Main effect of temperature
  final double _pressureEffect = 8.0; // Main effect of pressure
  final double _interactionEffect = -5.0; // Interaction effect
  final double _noise = 3.0;

  String _getKey(String factorA, String factorB) => '${factorA}_$factorB';

  double _simulateYield(String tempLevel, String pressLevel) {
    double yield = _baselineYield;

    // Main effects
    if (tempLevel == 'high') yield += _tempEffect;
    if (pressLevel == 'high') yield += _pressureEffect;

    // Interaction
    if (tempLevel == 'high' && pressLevel == 'high') {
      yield += _interactionEffect;
    }

    // Add noise
    yield += (_random.nextDouble() - 0.5) * _noise * 2;

    return yield.clamp(0, 100);
  }

  void _runExperiment() {
    setState(() {
      _results[_getKey(_factorA, _factorB)] = _simulateYield(
        _factorA,
        _factorB,
      );
    });
  }

  void _runAllExperiments() {
    setState(() {
      for (var temp in ['low', 'high']) {
        for (var press in ['low', 'high']) {
          _results[_getKey(temp, press)] = _simulateYield(temp, press);
        }
      }
    });
  }

  void _reset() {
    setState(() {
      _results = {
        'low_low': null,
        'low_high': null,
        'high_low': null,
        'high_high': null,
      };
    });
  }

  Map<String, double> _calculateEffects() {
    if (_results.values.any((v) => v == null)) {
      return {};
    }

    final lowLow = _results['low_low']!;
    final lowHigh = _results['low_high']!;
    final highLow = _results['high_low']!;
    final highHigh = _results['high_high']!;

    // Main effect of Temperature
    final mainEffectTemp =
        ((highLow + highHigh) / 2) - ((lowLow + lowHigh) / 2);

    // Main effect of Pressure
    final mainEffectPress =
        ((lowHigh + highHigh) / 2) - ((lowLow + highLow) / 2);

    // Interaction effect
    final interaction = ((highHigh - highLow) - (lowHigh - lowLow)) / 2;

    return {
      'temperature': mainEffectTemp,
      'pressure': mainEffectPress,
      'interaction': interaction,
    };
  }

  @override
  Widget build(BuildContext context) {
    final effects = _calculateEffects();
    final allRun = _results.values.every((v) => v != null);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildFactorControls(),
              const SizedBox(height: 24),
              _buildDesignTable(),
              const SizedBox(height: 24),
              if (allRun) _buildEffectsAnalysis(effects),
              const SizedBox(height: 24),
              if (allRun) _buildInteractionPlot(),
              const SizedBox(height: 24),
              _buildTheorySection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF42A5F5).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPERIMENT ST-7 Â· FACTORIAL DESIGN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1565C0),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '2Â² Factorial Design: Temperature Ã— Pressure',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Study how temperature and pressure affect yield. Identify main effects and interactions.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FACTOR SETTINGS',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Factor A: Temperature',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Low (60Â°C)'),
                        selected: _factorA == 'low',
                        onSelected: (_) => setState(() => _factorA = 'low'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('High (80Â°C)'),
                        selected: _factorA == 'high',
                        onSelected: (_) => setState(() => _factorA = 'high'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Factor B: Pressure',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Low (1 atm)'),
                        selected: _factorB == 'low',
                        onSelected: (_) => setState(() => _factorB = 'low'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('High (2 atm)'),
                        selected: _factorB == 'high',
                        onSelected: (_) => setState(() => _factorB = 'high'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _runExperiment,
              icon: const Icon(Icons.science),
              label: const Text('Run Experiment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
            ),
            OutlinedButton.icon(
              onPressed: _runAllExperiments,
              icon: const Icon(Icons.view_module),
              label: const Text('Run All 4'),
            ),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesignTable() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EXPERIMENTAL DESIGN MATRIX',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Table(
            border: TableBorder.all(color: Colors.grey.shade300),
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(3),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: Colors.grey.shade100),
                children: const [
                  _TableCell('Temperature', isHeader: true),
                  _TableCell('Pressure', isHeader: true),
                  _TableCell('Yield (%)', isHeader: true),
                ],
              ),
              _buildDataRow('Low', 'Low', _results['low_low']),
              _buildDataRow('Low', 'High', _results['low_high']),
              _buildDataRow('High', 'Low', _results['high_low']),
              _buildDataRow('High', 'High', _results['high_high']),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _buildDataRow(String temp, String press, double? yield) {
    return TableRow(
      children: [
        _TableCell(temp),
        _TableCell(press),
        _TableCell(
          yield != null ? yield.toStringAsFixed(1) : 'â€”',
          highlight: yield != null,
        ),
      ],
    );
  }

  Widget _buildEffectsAnalysis(Map<String, double> effects) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EFFECTS ANALYSIS',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildEffectRow('Main Effect: Temperature', effects['temperature']!),
          const Divider(),
          _buildEffectRow('Main Effect: Pressure', effects['pressure']!),
          const Divider(),
          _buildEffectRow(
            'Interaction (Temp Ã— Press)',
            effects['interaction']!,
          ),
          const SizedBox(height: 12),
          const Text(
            'Main effects show the average impact of changing each factor. '
            'Interaction shows whether the effect of one factor depends on the level of the other.',
            style: TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: value.abs() > 5 ? Colors.green.shade700 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionPlot() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'INTERACTION PLOT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 250,
            child: CustomPaint(
              painter: _InteractionPlotPainter(_results),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Parallel lines indicate no interaction. Crossing or diverging lines suggest interaction.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildTheorySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FACTORIAL DESIGN THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'A 2Â² factorial design tests all combinations of two factors at two levels. '
            'This efficient design reveals main effects and interactions with just 4 runs.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Effect Calculations:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text('Main Effect A = (High A avg) - (Low A avg)'),
                Text('Main Effect B = (High B avg) - (Low B avg)'),
                Text('Interaction = [(HH - HL) - (LH - LL)] / 2'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHeader;
  final bool highlight;

  const _TableCell(this.text, {this.isHeader = false, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: isHeader || highlight
              ? FontWeight.w600
              : FontWeight.normal,
          color: highlight ? const Color(0xFF1565C0) : Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _InteractionPlotPainter extends CustomPainter {
  final Map<String, double?> results;

  _InteractionPlotPainter(this.results);

  @override
  void paint(Canvas canvas, Size size) {
    final lowPressLow = results['low_low'];
    final lowPressHigh = results['low_high'];
    final highPressLow = results['high_low'];
    final highPressHigh = results['high_high'];

    if (lowPressLow == null ||
        lowPressHigh == null ||
        highPressLow == null ||
        highPressHigh == null) {
      return;
    }

    final minYield = [
      lowPressLow,
      lowPressHigh,
      highPressLow,
      highPressHigh,
    ].reduce(math.min);
    final maxYield = [
      lowPressLow,
      lowPressHigh,
      highPressLow,
      highPressHigh,
    ].reduce(math.max);
    final range = maxYield - minYield;

    // Draw axes
    canvas.drawLine(
      Offset(50, size.height - 30),
      Offset(size.width - 20, size.height - 30),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(50, 20),
      Offset(50, size.height - 30),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 2,
    );

    // Plot lines
    final lowTempX = size.width * 0.3;
    final highTempX = size.width * 0.7;

    // Low pressure line
    final lowPressLowY =
        size.height -
        50 -
        ((lowPressLow - minYield) / (range + 1)) * (size.height - 80);
    final highPressLowY =
        size.height -
        50 -
        ((highPressLow - minYield) / (range + 1)) * (size.height - 80);

    canvas.drawLine(
      Offset(lowTempX, lowPressLowY),
      Offset(highTempX, highPressLowY),
      Paint()
        ..color = Colors.blue
        ..strokeWidth = 3,
    );

    // High pressure line
    final lowPressHighY =
        size.height -
        50 -
        ((lowPressHigh - minYield) / (range + 1)) * (size.height - 80);
    final highPressHighY =
        size.height -
        50 -
        ((highPressHigh - minYield) / (range + 1)) * (size.height - 80);

    canvas.drawLine(
      Offset(lowTempX, lowPressHighY),
      Offset(highTempX, highPressHighY),
      Paint()
        ..color = Colors.orange
        ..strokeWidth = 3,
    );

    // Draw points
    _drawPoint(canvas, lowTempX, lowPressLowY, Colors.blue);
    _drawPoint(canvas, highTempX, highPressLowY, Colors.blue);
    _drawPoint(canvas, lowTempX, lowPressHighY, Colors.orange);
    _drawPoint(canvas, highTempX, highPressHighY, Colors.orange);

    // Labels
    _drawText(canvas, 'Low Temp', lowTempX, size.height - 10);
    _drawText(canvas, 'High Temp', highTempX, size.height - 10);
    _drawText(canvas, 'Yield', 10, size.height / 2);
  }

  void _drawPoint(Canvas canvas, double x, double y, Color color) {
    canvas.drawCircle(Offset(x, y), 5, Paint()..color = color);
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.black87, fontSize: 12),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(x - textPainter.width / 2, y));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
