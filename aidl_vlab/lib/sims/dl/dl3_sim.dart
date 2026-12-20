import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../utils/neural_network.dart';

// DL-3: Optimization Algorithms
class Dl3Sim extends StatefulWidget {
  const Dl3Sim({super.key});

  @override
  State<Dl3Sim> createState() => _Dl3SimState();
}

class _Dl3SimState extends State<Dl3Sim> with SingleTickerProviderStateMixin {
  String _selectedOptimizer = 'Adam';
  double _learningRate = 0.08;
  int _epochs = 100;
  bool _showComparison = true;
  int _currentStep = 0;
  bool _isAnimating = false;

  final _optimizers = ['SGD', 'Momentum', 'RMSProp', 'Adam'];
  late Map<String, List<OptimizerPoint>> _trajectories;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _regenerateTrajectories();
    _animationController =
        AnimationController(
          vsync: this,
          duration: Duration(milliseconds: _epochs * 50),
        )..addListener(() {
          setState(() {
            _currentStep = (_animationController.value * _epochs).round();
          });
        });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _regenerateTrajectories() {
    _trajectories = {};
    for (final name in _optimizers) {
      _trajectories[name] = _trainOptimizer(name, _learningRate, _epochs);
    }
  }

  List<OptimizerPoint> _trainOptimizer(
    String optimizerName,
    double lr,
    int epochs,
  ) {
    double x = -3.5;
    double y = 3.2;

    Optimizer optimizer;
    switch (optimizerName) {
      case 'SGD':
        optimizer = SGD();
        break;
      case 'Momentum':
        optimizer = Momentum();
        break;
      case 'RMSProp':
        optimizer = RMSProp();
        break;
      case 'Adam':
        optimizer = Adam();
        break;
      default:
        optimizer = SGD();
    }

    final points = <OptimizerPoint>[OptimizerPoint(x, y, _lossFunction(x, y))];

    for (var t = 0; t < epochs; t++) {
      final grad = _gradient(x, y);
      final updated = optimizer.update([x, y], [grad.$1, grad.$2], lr);

      x = max(-5, min(5, updated[0]));
      y = max(-5, min(5, updated[1]));

      points.add(OptimizerPoint(x, y, _lossFunction(x, y)));
    }

    return points;
  }

  double _lossFunction(double x, double y) {
    return 0.5 * pow(x - 2, 2) +
        0.3 * pow(y + 1, 2) +
        0.12 * sin(2 * x) * cos(2 * y);
  }

  (double, double) _gradient(double x, double y) {
    return (
      x - 2 + 0.24 * cos(2 * x) * cos(2 * y),
      0.6 * (y + 1) - 0.24 * sin(2 * x) * sin(2 * y),
    );
  }

  void _toggleAnimation() {
    if (_isAnimating) {
      _animationController.stop();
    } else {
      if (_currentStep >= _epochs) {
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
        _buildVisualization(),
        const SizedBox(height: 16),
        _buildLossChart(),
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
              'DEEP LEARNING Â· DL-3',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Optimization Algorithms',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Compare SGD, Momentum, RMSProp, and Adam optimizers on a loss landscape.',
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
              'Training Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Optimizer'),
                      DropdownButton<String>(
                        value: _selectedOptimizer,
                        isExpanded: true,
                        items: _optimizers
                            .map(
                              (opt) => DropdownMenuItem(
                                value: opt,
                                child: Text(opt),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedOptimizer = val!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      CheckboxListTile(
                        title: const Text('Show All'),
                        value: _showComparison,
                        onChanged: (val) =>
                            setState(() => _showComparison = val!),
                        dense: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Learning Rate: ${_learningRate.toStringAsFixed(3)}'),
            Slider(
              value: _learningRate,
              min: 0.01,
              max: 0.2,
              divisions: 19,
              onChanged: (val) => setState(() {
                _learningRate = val;
                _regenerateTrajectories();
                _currentStep = 0;
              }),
            ),
            const SizedBox(height: 16),
            Text('Epochs: $_epochs'),
            Slider(
              value: _epochs.toDouble(),
              min: 50,
              max: 300,
              divisions: 25,
              onChanged: (val) => setState(() {
                _epochs = val.toInt();
                _regenerateTrajectories();
                _currentStep = 0;
                _animationController.duration = Duration(
                  milliseconds: _epochs * 50,
                );
              }),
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
    final trajectory = _trajectories[_selectedOptimizer]!;
    final currentPoint = trajectory[min(_currentStep, trajectory.length - 1)];
    final finalPoint = trajectory.last;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Optimization Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Step',
                    '$_currentStep / $_epochs',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Current Loss',
                    currentPoint.loss.toStringAsFixed(4),
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    'Final Loss',
                    finalPoint.loss.toStringAsFixed(4),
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              'Loss Landscape',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Watch how different optimizers navigate the loss landscape.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: CustomPaint(
                painter: _LossLandscapePainter(
                  trajectories: _trajectories,
                  selectedOptimizer: _selectedOptimizer,
                  currentStep: _currentStep,
                  showComparison: _showComparison,
                  lossFunction: _lossFunction,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: _optimizers.map((opt) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: _getOptimizerColor(opt),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(opt, style: const TextStyle(fontSize: 12)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLossChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Loss over Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Epoch'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value % 50 == 0) {
                            return Text(value.toInt().toString());
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('Loss'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: _showComparison
                      ? _optimizers.map((opt) {
                          final trajectory = _trajectories[opt]!;
                          return LineChartBarData(
                            spots: trajectory
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(e.key.toDouble(), e.value.loss),
                                )
                                .toList(),
                            isCurved: false,
                            color: _getOptimizerColor(opt),
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          );
                        }).toList()
                      : [
                          LineChartBarData(
                            spots: _trajectories[_selectedOptimizer]!
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(e.key.toDouble(), e.value.loss),
                                )
                                .toList(),
                            isCurved: false,
                            color: _getOptimizerColor(_selectedOptimizer),
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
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

  Widget _buildExplanation() {
    return Card(
      color: Colors.indigo[50],
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About Optimizers',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'â€¢ SGD: Basic gradient descent, can be slow and get stuck\n'
              'â€¢ Momentum: Accelerates in consistent directions, smooths oscillations\n'
              'â€¢ RMSProp: Adapts learning rate per parameter, good for non-stationary objectives\n'
              'â€¢ Adam: Combines momentum and adaptive learning rates, generally most robust',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Color _getOptimizerColor(String optimizer) {
    switch (optimizer) {
      case 'SGD':
        return const Color(0xFFa34d62);
      case 'Momentum':
        return const Color(0xFFd18a45);
      case 'RMSProp':
        return const Color(0xFF528b82);
      case 'Adam':
        return const Color(0xFF6979b8);
      default:
        return Colors.blue;
    }
  }
}

class OptimizerPoint {
  final double x;
  final double y;
  final double loss;

  OptimizerPoint(this.x, this.y, this.loss);
}

class _LossLandscapePainter extends CustomPainter {
  final Map<String, List<OptimizerPoint>> trajectories;
  final String selectedOptimizer;
  final int currentStep;
  final bool showComparison;
  final double Function(double, double) lossFunction;

  _LossLandscapePainter({
    required this.trajectories,
    required this.selectedOptimizer,
    required this.currentStep,
    required this.showComparison,
    required this.lossFunction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + (x + 5) / 10 * plotWidth;
    double toY(double y) => size.height - padding - (y + 5) / 10 * plotHeight;

    // Draw contours
    _drawContours(canvas, size, toX, toY);

    // Draw trajectories
    if (showComparison) {
      for (final entry in trajectories.entries) {
        _drawTrajectory(
          canvas,
          entry.value,
          toX,
          toY,
          _getColor(entry.key),
          currentStep,
        );
      }
    } else {
      _drawTrajectory(
        canvas,
        trajectories[selectedOptimizer]!,
        toX,
        toY,
        _getColor(selectedOptimizer),
        currentStep,
      );
    }
  }

  void _drawContours(
    Canvas canvas,
    Size size,
    double Function(double) toX,
    double Function(double) toY,
  ) {
    const levels = [0.5, 1.0, 1.5, 2.0, 3.0];

    for (final level in levels) {
      final paint = Paint()
        ..color = Colors.grey.withOpacity(0.2)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;

      for (var x = -5.0; x <= 5.0; x += 0.1) {
        for (var y = -5.0; y <= 5.0; y += 0.1) {
          final loss = lossFunction(x, y);
          if ((loss - level).abs() < 0.1) {
            canvas.drawCircle(Offset(toX(x), toY(y)), 1, paint);
          }
        }
      }
    }
  }

  void _drawTrajectory(
    Canvas canvas,
    List<OptimizerPoint> points,
    double Function(double) toX,
    double Function(double) toY,
    Color color,
    int step,
  ) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    final visiblePoints = points.sublist(0, min(step + 1, points.length));

    if (visiblePoints.isEmpty) return;

    path.moveTo(toX(visiblePoints[0].x), toY(visiblePoints[0].y));

    for (var i = 1; i < visiblePoints.length; i++) {
      path.lineTo(toX(visiblePoints[i].x), toY(visiblePoints[i].y));
    }

    canvas.drawPath(path, paint);

    // Draw current position
    if (step < points.length) {
      final current = points[step];
      canvas.drawCircle(
        Offset(toX(current.x), toY(current.y)),
        5,
        Paint()..color = color,
      );
    }
  }

  Color _getColor(String optimizer) {
    switch (optimizer) {
      case 'SGD':
        return const Color(0xFFa34d62);
      case 'Momentum':
        return const Color(0xFFd18a45);
      case 'RMSProp':
        return const Color(0xFF528b82);
      case 'Adam':
        return const Color(0xFF6979b8);
      default:
        return Colors.blue;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
