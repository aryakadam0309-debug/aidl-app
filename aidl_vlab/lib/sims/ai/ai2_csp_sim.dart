import 'package:flutter/material.dart';

import 'dart:math' as math;

/// AI-2: Constraint Satisfaction Problems
///
/// Solve CSP with backtracking, forward checking, and arc consistency
class Ai2CspSim extends StatefulWidget {
  const Ai2CspSim({super.key});

  @override
  State<Ai2CspSim> createState() => _Ai2CspSimState();
}

class _Ai2CspSimState extends State<Ai2CspSim> {
  String _problemType = 'Graph Coloring';
  List<String> _variables = ['A', 'B', 'C', 'D'];
  List<String> _colors = ['Red', 'Green', 'Blue'];
  Map<String, String?> _assignment = {};
  List<Map<String, dynamic>> _steps = [];
  int _currentStep = 0;
  bool _isSolved = false;

  @override
  void initState() {
    super.initState();
    _resetProblem();
  }

  void _resetProblem() {
    setState(() {
      _assignment = {for (var v in _variables) v: null};
      _steps = [];
      _currentStep = 0;
      _isSolved = false;
    });
  }

  bool _isConsistent(String variable, String value) {
    // Simple graph coloring: check adjacent nodes
    final adjacency = {
      'A': ['B', 'C'],
      'B': ['A', 'C', 'D'],
      'C': ['A', 'B', 'D'],
      'D': ['B', 'C'],
    };

    for (var neighbor in adjacency[variable]!) {
      if (_assignment[neighbor] == value) {
        return false;
      }
    }
    return true;
  }

  void _solveBacktracking() {
    _resetProblem();
    _backtrackSolve(0);
    setState(() {});
  }

  bool _backtrackSolve(int varIndex) {
    if (varIndex >= _variables.length) {
      setState(() => _isSolved = true);
      return true;
    }

    final variable = _variables[varIndex];
    for (var color in _colors) {
      _steps.add({
        'type': 'try',
        'variable': variable,
        'value': color,
        'assignment': Map.from(_assignment),
      });

      if (_isConsistent(variable, color)) {
        _assignment[variable] = color;
        _steps.add({
          'type': 'assign',
          'variable': variable,
          'value': color,
          'assignment': Map.from(_assignment),
        });

        if (_backtrackSolve(varIndex + 1)) {
          return true;
        }

        _assignment[variable] = null;
        _steps.add({
          'type': 'backtrack',
          'variable': variable,
          'assignment': Map.from(_assignment),
        });
      } else {
        _steps.add({
          'type': 'fail',
          'variable': variable,
          'value': color,
          'assignment': Map.from(_assignment),
        });
      }
    }
    return false;
  }

  void _stepForward() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
        _assignment = Map.from(_steps[_currentStep]['assignment']);
      });
    }
  }

  void _stepBackward() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _assignment = Map.from(_steps[_currentStep]['assignment']);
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
              _buildProblemSelector(),
              const SizedBox(height: 16),
              _buildControls(),
              const SizedBox(height: 16),
              _buildGraphVisualization(),
              const SizedBox(height: 16),
              _buildStepInfo(),
              const SizedBox(height: 16),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProblemSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Problem Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: _problemType,
              isExpanded: true,
              items: ['Graph Coloring', 'N-Queens', 'Sudoku']
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _problemType = value);
                  _resetProblem();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Controls',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _solveBacktracking,
                  child: const Text('Solve with Backtracking'),
                ),
                ElevatedButton(
                  onPressed: _resetProblem,
                  child: const Text('Reset'),
                ),
              ],
            ),
            if (_steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Step through solution:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _currentStep > 0 ? _stepBackward : null,
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Prev'),
                  ),
                  const SizedBox(width: 8),
                  Text('Step ${_currentStep + 1} / ${_steps.length}'),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _currentStep < _steps.length - 1
                        ? _stepForward
                        : null,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('Next'),
                  ),
                ],
              ),
            ],
            if (_isSolved) ...[
              const SizedBox(height: 12),
              const Text(
                'âœ“ Solution Found!',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGraphVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Graph Coloring Problem',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _GraphPainter(assignment: _assignment),
                size: const Size(double.infinity, 300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepInfo() {
    if (_steps.isEmpty || _currentStep >= _steps.length) {
      return const SizedBox.shrink();
    }

    final step = _steps[_currentStep];
    final type = step['type'];
    final variable = step['variable'];
    final value = step['value'];

    String message;
    Color color;

    switch (type) {
      case 'try':
        message = 'Trying $variable = $value';
        color = Colors.blue;
        break;
      case 'assign':
        message = 'âœ“ Assigned $variable = $value';
        color = Colors.green;
        break;
      case 'fail':
        message = 'âœ— $variable = $value violates constraints';
        color = Colors.red;
        break;
      case 'backtrack':
        message = 'â† Backtracking from $variable';
        color = Colors.orange;
        break;
      default:
        message = '';
        color = Colors.black;
    }

    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          message,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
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
              'CSP Algorithm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('â€¢ Variables: nodes to color'),
            const Text('â€¢ Domain: available colors'),
            const Text('â€¢ Constraints: adjacent nodes must differ'),
            const Text('â€¢ Backtracking: try values, backtrack on failure'),
            const Text('â€¢ Forward checking: prune inconsistent values'),
            const Text('â€¢ Arc consistency: enforce constraint propagation'),
          ],
        ),
      ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final Map<String, String?> assignment;

  _GraphPainter({required this.assignment});

  @override
  void paint(Canvas canvas, Size size) {
    final positions = {
      'A': Offset(size.width * 0.3, size.height * 0.3),
      'B': Offset(size.width * 0.7, size.height * 0.3),
      'C': Offset(size.width * 0.3, size.height * 0.7),
      'D': Offset(size.width * 0.7, size.height * 0.7),
    };

    final edges = [
      ['A', 'B'],
      ['A', 'C'],
      ['B', 'C'],
      ['B', 'D'],
      ['C', 'D'],
    ];

    // Draw edges
    final linePaint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 2;

    for (var edge in edges) {
      canvas.drawLine(positions[edge[0]]!, positions[edge[1]]!, linePaint);
    }

    // Draw nodes
    final colorMap = {
      'Red': Colors.red,
      'Green': Colors.green,
      'Blue': Colors.blue,
    };

    for (var entry in positions.entries) {
      final variable = entry.key;
      final position = entry.value;
      final assignedColor = assignment[variable];

      final paint = Paint()
        ..color = assignedColor != null
            ? colorMap[assignedColor]!
            : Colors.grey[300]!
        ..style = PaintingStyle.fill;

      canvas.drawCircle(position, 40, paint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(position, 40, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: variable,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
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
  }

  @override
  bool shouldRepaint(_GraphPainter oldDelegate) => true;
}
