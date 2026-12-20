import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// SC-5: Unsupervised Learning: Self-Organizing Map (SOM)
///
/// Self-Organizing Map for clustering and visualization
class Sc5Sim extends StatefulWidget {
  const Sc5Sim({super.key});

  @override
  State<Sc5Sim> createState() => _Sc5SimState();
}

class SOMNode {
  List<double> weights;
  final int x;
  final int y;

  SOMNode(this.weights, this.x, this.y);
}

class _Sc5SimState extends State<Sc5Sim> {
  int _gridSize = 5;
  double _learningRate = 0.5;
  double _neighborhood = 2.0;
  int _iteration = 0;
  int _maxIterations = 100;
  List<List<SOMNode>> _som = [];
  Map<String, int>? _currentBMU;
  List<double>? _currentInput;
  bool _autoTrain = false;
  bool _showDetails = false;
  Timer? _trainingTimer;

  final List<List<double>> _dataPoints = [
    [0.2, 0.8],
    [0.3, 0.7],
    [0.25, 0.75],
    [0.7, 0.2],
    [0.8, 0.3],
    [0.75, 0.25],
    [0.5, 0.5],
    [0.45, 0.55],
    [0.55, 0.45],
  ];

  @override
  void initState() {
    super.initState();
    _initializeSOM();
  }

  @override
  void dispose() {
    _trainingTimer?.cancel();
    super.dispose();
  }

  void _initializeSOM() {
    final random = math.Random();
    _som = List.generate(
      _gridSize,
      (i) => List.generate(
        _gridSize,
        (j) => SOMNode([random.nextDouble(), random.nextDouble()], j, i),
      ),
    );
    setState(() {
      _iteration = 0;
      _currentBMU = null;
      _currentInput = null;
    });
  }

  Map<String, int> _findBMU(List<double> input) {
    double minDist = double.infinity;
    int bmuI = 0, bmuJ = 0;

    for (var i = 0; i < _gridSize; i++) {
      for (var j = 0; j < _gridSize; j++) {
        final dist = math.sqrt(
          math.pow(_som[i][j].weights[0] - input[0], 2) +
              math.pow(_som[i][j].weights[1] - input[1], 2),
        );
        if (dist < minDist) {
          minDist = dist;
          bmuI = i;
          bmuJ = j;
        }
      }
    }
    return {'i': bmuI, 'j': bmuJ};
  }

  void _trainStep() {
    if (_iteration >= _maxIterations || _som.isEmpty) return;

    final input = _dataPoints[_iteration % _dataPoints.length];
    setState(() => _currentInput = input);

    final bmu = _findBMU(input);
    setState(() => _currentBMU = bmu);

    final currentLR = _learningRate * (1 - _iteration / _maxIterations);
    final currentNeighborhood =
        _neighborhood * (1 - _iteration / _maxIterations);

    for (var i = 0; i < _gridSize; i++) {
      for (var j = 0; j < _gridSize; j++) {
        final dist = math.sqrt(
          math.pow(bmu['i']! - i, 2) + math.pow(bmu['j']! - j, 2),
        );

        if (dist <= currentNeighborhood) {
          final influence = math.exp(
            -(dist * dist) / (2 * currentNeighborhood * currentNeighborhood),
          );

          _som[i][j].weights[0] +=
              currentLR * influence * (input[0] - _som[i][j].weights[0]);
          _som[i][j].weights[1] +=
              currentLR * influence * (input[1] - _som[i][j].weights[1]);
        }
      }
    }

    setState(() => _iteration++);
  }

  void _startAutoTrain() {
    setState(() => _autoTrain = true);
    _trainingTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_iteration >= _maxIterations || !_autoTrain) {
        timer.cancel();
        setState(() => _autoTrain = false);
        return;
      }
      _trainStep();
    });
  }

  void _stopAutoTrain() {
    _trainingTimer?.cancel();
    setState(() => _autoTrain = false);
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
              _buildParameters(),
              const SizedBox(height: 16),
              _buildTrainingControls(),
              const SizedBox(height: 16),
              _buildSOMVisualization(),
              const SizedBox(height: 16),
              _buildDataPointsVisualization(),
              const SizedBox(height: 16),
              _buildAlgorithmInfo(),
            ],
          ),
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
              'SOM Parameters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Grid Size: ${_gridSize}x$_gridSize'),
            Slider(
              value: _gridSize.toDouble(),
              min: 3,
              max: 8,
              divisions: 5,
              onChanged: (value) {
                setState(() => _gridSize = value.toInt());
                _initializeSOM();
              },
            ),
            Text('Initial Learning Rate: ${_learningRate.toStringAsFixed(2)}'),
            Slider(
              value: _learningRate,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              onChanged: (value) => setState(() => _learningRate = value),
            ),
            Text('Initial Neighborhood: ${_neighborhood.toStringAsFixed(1)}'),
            Slider(
              value: _neighborhood,
              min: 1.0,
              max: 4.0,
              divisions: 6,
              onChanged: (value) => setState(() => _neighborhood = value),
            ),
            Text('Max Iterations: $_maxIterations'),
            Slider(
              value: _maxIterations.toDouble(),
              min: 50,
              max: 500,
              divisions: 9,
              onChanged: (value) =>
                  setState(() => _maxIterations = value.toInt()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingControls() {
    final currentLR = _learningRate * (1 - _iteration / _maxIterations);
    final currentNeighborhood =
        _neighborhood * (1 - _iteration / _maxIterations);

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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _iteration >= _maxIterations ? null : _trainStep,
                  child: const Text('Step'),
                ),
                ElevatedButton(
                  onPressed: _iteration >= _maxIterations
                      ? null
                      : () {
                          for (
                            var i = 0;
                            i < 10 && _iteration < _maxIterations;
                            i++
                          ) {
                            _trainStep();
                          }
                        },
                  child: const Text('Train 10'),
                ),
                ElevatedButton(
                  onPressed: _initializeSOM,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: const Text('Auto-Train'),
              value: _autoTrain,
              onChanged: (value) {
                if (value == true) {
                  _startAutoTrain();
                } else {
                  _stopAutoTrain();
                }
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              title: const Text('Show Step Details'),
              value: _showDetails,
              onChanged: (value) =>
                  setState(() => _showDetails = value ?? false),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            Text(
              'Iteration: $_iteration / $_maxIterations',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Learning Rate: ${currentLR.toStringAsFixed(3)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Neighborhood: ${currentNeighborhood.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (_showDetails &&
                _currentInput != null &&
                _currentBMU != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Current Step:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Input: [${_currentInput![0].toStringAsFixed(2)}, ${_currentInput![1].toStringAsFixed(2)}]',
              ),
              Text(
                'BMU Position: (${_currentBMU!['i']}, ${_currentBMU!['j']})',
              ),
              Text(
                'BMU Weights: [${_som[_currentBMU!['i']!][_currentBMU!['j']!].weights[0].toStringAsFixed(3)}, ${_som[_currentBMU!['i']!][_currentBMU!['j']!].weights[1].toStringAsFixed(3)}]',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSOMVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'SOM Grid',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _SOMGridPainter(
                  som: _som,
                  currentBMU: _currentBMU,
                  gridSize: _gridSize,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataPointsVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Input Data & Weight Space',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _DataSpacePainter(
                  dataPoints: _dataPoints,
                  som: _som,
                  currentInput: _currentInput,
                ),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlgorithmInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Algorithm Overview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Self-Organizing Map (SOM):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text('â€¢ Unsupervised learning algorithm'),
            const Text(
              'â€¢ Maps high-dimensional data to low-dimensional grid',
            ),
            const Text('â€¢ Preserves topological relationships'),
            const Text('â€¢ Competitive learning: winner-takes-all'),
            const SizedBox(height: 12),
            const Text(
              'Training Process:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text('1. Find Best Matching Unit (BMU) - closest node'),
            const Text('2. Update BMU and neighbors toward input'),
            const Text('3. Decrease learning rate and neighborhood over time'),
          ],
        ),
      ),
    );
  }
}

class _SOMGridPainter extends CustomPainter {
  final List<List<SOMNode>> som;
  final Map<String, int>? currentBMU;
  final int gridSize;

  _SOMGridPainter({required this.som, this.currentBMU, required this.gridSize});

  @override
  void paint(Canvas canvas, Size size) {
    if (som.isEmpty) return;

    final cellSize = math.min(size.width, size.height) / gridSize;
    final offsetX = (size.width - cellSize * gridSize) / 2;
    final offsetY = (size.height - cellSize * gridSize) / 2;

    // Draw connections
    final linePaint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 1.5;

    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        final centerX = offsetX + (j + 0.5) * cellSize;
        final centerY = offsetY + (i + 0.5) * cellSize;

        if (j < gridSize - 1) {
          canvas.drawLine(
            Offset(centerX, centerY),
            Offset(centerX + cellSize, centerY),
            linePaint,
          );
        }
        if (i < gridSize - 1) {
          canvas.drawLine(
            Offset(centerX, centerY),
            Offset(centerX, centerY + cellSize),
            linePaint,
          );
        }
      }
    }

    // Draw nodes
    for (var i = 0; i < gridSize; i++) {
      for (var j = 0; j < gridSize; j++) {
        final centerX = offsetX + (j + 0.5) * cellSize;
        final centerY = offsetY + (i + 0.5) * cellSize;

        final isBMU =
            currentBMU != null &&
            currentBMU!['i'] == i &&
            currentBMU!['j'] == j;

        final paint = Paint()
          ..color = Color.lerp(
            Colors.blue[200]!,
            Colors.red[200]!,
            (som[i][j].weights[0] + som[i][j].weights[1]) / 2,
          )!
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(centerX, centerY), isBMU ? 15 : 10, paint);

        if (isBMU) {
          final borderPaint = Paint()
            ..color = Colors.yellow
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3;
          canvas.drawCircle(Offset(centerX, centerY), 15, borderPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SOMGridPainter oldDelegate) => true;
}

class _DataSpacePainter extends CustomPainter {
  final List<List<double>> dataPoints;
  final List<List<SOMNode>> som;
  final List<double>? currentInput;

  _DataSpacePainter({
    required this.dataPoints,
    required this.som,
    this.currentInput,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotSize = math.min(size.width, size.height) - 2 * padding;

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(padding + plotSize, size.height - padding),
      axisPaint,
    );
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );

    // Draw data points
    for (var point in dataPoints) {
      final x = padding + point[0] * plotSize;
      final y = size.height - padding - point[1] * plotSize;

      final paint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 6, paint);
    }

    // Draw SOM weights
    if (som.isNotEmpty) {
      for (var row in som) {
        for (var node in row) {
          final x = padding + node.weights[0] * plotSize;
          final y = size.height - padding - node.weights[1] * plotSize;

          final paint = Paint()
            ..color = Colors.red[300]!
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(x, y), 4, paint);
        }
      }
    }

    // Draw current input
    if (currentInput != null) {
      final x = padding + currentInput![0] * plotSize;
      final y = size.height - padding - currentInput![1] * plotSize;

      final paint = Paint()
        ..color = Colors.green
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 8, paint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(x, y), 8, borderPaint);
    }
  }

  @override
  bool shouldRepaint(_DataSpacePainter oldDelegate) => true;
}
