import 'dart:async';

import 'package:flutter/material.dart';

/// SC-1: MP-Neuron and Logic Gates Building
///
/// Interactive simulation of the McCulloch-Pitts Neuron model and logic gate implementation.
/// Users can configure inputs, weights, and threshold to build AND, OR, NOT, NAND, NOR gates.
class Sc1Sim extends StatefulWidget {
  const Sc1Sim({super.key});

  @override
  State<Sc1Sim> createState() => _Sc1SimState();
}

class _Sc1SimState extends State<Sc1Sim> {
  String _mode = 'manual'; // 'manual' or 'gate'
  String _selectedGate = 'AND';
  int _numInputs = 2;
  List<int> _inputs = [0, 0];
  List<double> _weights = [1.0, 1.0];
  double _threshold = 2.0;

  // Animation state
  bool _isAnimating = false;
  int _animationStage =
      0; // 0: idle, 1: inputs, 2: weights, 3: sum, 4: threshold, 5: output
  int _animatingConnection = -1;
  bool _isPaused = false;
  Timer? _animationTimer;

  // Auto test state
  bool _autoRunning = false;
  int _currentTestIndex = 0;
  List<Map<String, dynamic>> _autoResults = [];

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  int _calculateOutput() {
    double weightedSum = 0;
    for (var i = 0; i < _inputs.length; i++) {
      weightedSum += _inputs[i] * _weights[i];
    }
    return weightedSum >= _threshold ? 1 : 0;
  }

  void _applyGateConfig(String gate) {
    setState(() {
      _selectedGate = gate;
      switch (gate) {
        case 'AND':
          _threshold = 2.0;
          _weights = [1.0, 1.0];
          _numInputs = 2;
          _inputs = [0, 0];
          break;
        case 'OR':
          _threshold = 1.0;
          _weights = [1.0, 1.0];
          _numInputs = 2;
          _inputs = [0, 0];
          break;
        case 'NOT':
          _threshold = 0.5;
          _weights = [-1.0];
          _numInputs = 1;
          _inputs = [0];
          break;
        case 'NAND':
          _threshold = 2.0;
          _weights = [-1.0, -1.0];
          _numInputs = 2;
          _inputs = [0, 0];
          break;
        case 'NOR':
          _threshold = 1.0;
          _weights = [-1.0, -1.0];
          _numInputs = 2;
          _inputs = [0, 0];
          break;
        case 'XOR':
          _threshold = 1.5;
          _weights = [1.0, 1.0];
          _numInputs = 2;
          _inputs = [0, 0];
          break;
      }
    });
  }

  List<Map<String, dynamic>> _generateTruthTable() {
    final rows = <Map<String, dynamic>>[];
    final combinations = 1 << _numInputs; // 2^numInputs

    for (var i = 0; i < combinations; i++) {
      final inputPattern = <int>[];
      for (var j = _numInputs - 1; j >= 0; j--) {
        inputPattern.add((i >> j) & 1);
      }

      double sum = 0;
      for (var idx = 0; idx < inputPattern.length; idx++) {
        sum += inputPattern[idx] * _weights[idx];
      }
      final output = sum >= _threshold ? 1 : 0;

      rows.add({'inputs': inputPattern, 'sum': sum, 'output': output});
    }
    return rows;
  }

  int _getExpectedGateOutput(List<int> inputs, String gate) {
    switch (gate) {
      case 'AND':
        return inputs.every((i) => i == 1) ? 1 : 0;
      case 'OR':
        return inputs.any((i) => i == 1) ? 1 : 0;
      case 'NOT':
        return inputs[0] == 0 ? 1 : 0;
      case 'NAND':
        return inputs.every((i) => i == 1) ? 0 : 1;
      case 'NOR':
        return inputs.any((i) => i == 1) ? 0 : 1;
      case 'XOR':
        return inputs.where((i) => i == 1).length % 2 == 1 ? 1 : 0;
      default:
        return 0;
    }
  }

  void _runAutomaticTest() {
    final truthTable = _generateTruthTable();
    final results = <Map<String, dynamic>>[];

    for (var row in truthTable) {
      final expected = _getExpectedGateOutput(
        row['inputs'] as List<int>,
        _selectedGate,
      );
      final correct = row['output'] == expected;
      results.add({
        'inputs': row['inputs'],
        'expected': expected,
        'actual': row['output'],
        'correct': correct,
      });
    }

    setState(() {
      _autoResults = results;
      _autoRunning = true;
      _currentTestIndex = 0;
    });

    // Animate through results
    int index = 0;
    Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (index >= truthTable.length) {
        timer.cancel();
        setState(() => _autoRunning = false);
        return;
      }
      setState(() {
        _currentTestIndex = index;
        _inputs = List<int>.from(truthTable[index]['inputs']);
      });
      index++;
    });
  }

  void _startAnimation() {
    if (_isAnimating) return;
    setState(() {
      _isAnimating = true;
      _animationStage = 1;
      _animatingConnection = -1;
      _isPaused = false;
    });
    _runAnimationStage();
  }

  void _runAnimationStage() {
    if (!_isAnimating || _isPaused) return;

    _animationTimer?.cancel();

    if (_animationStage == 1) {
      _animationTimer = Timer(const Duration(milliseconds: 800), () {
        setState(() => _animationStage = 2);
        _runAnimationStage();
      });
    } else if (_animationStage == 2) {
      if (_animatingConnection < _numInputs - 1) {
        _animationTimer = Timer(const Duration(milliseconds: 600), () {
          setState(() => _animatingConnection++);
          _runAnimationStage();
        });
      } else {
        _animationTimer = Timer(const Duration(milliseconds: 600), () {
          setState(() {
            _animatingConnection = -1;
            _animationStage = 3;
          });
          _runAnimationStage();
        });
      }
    } else if (_animationStage == 3) {
      _animationTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() => _animationStage = 4);
        _runAnimationStage();
      });
    } else if (_animationStage == 4) {
      _animationTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() => _animationStage = 5);
        _runAnimationStage();
      });
    } else if (_animationStage == 5) {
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

  void _resetAnimation() {
    _animationTimer?.cancel();
    setState(() {
      _isAnimating = false;
      _animationStage = 0;
      _animatingConnection = -1;
      _isPaused = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final truthTable = _generateTruthTable();
    final output = _calculateOutput();

    return Scaffold(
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
                  color: const Color(0xFF26A69A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SOFT COMPUTING Â· SC-1',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF00695C),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'MP-Neuron and Logic Gates Building',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Mode Selection
              const Text(
                'Mode Selection',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _mode = 'manual'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _mode == 'manual'
                            ? const Color(0xFF00695C)
                            : Colors.grey.shade300,
                        foregroundColor: _mode == 'manual'
                            ? Colors.white
                            : Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Manual Configuration'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _mode = 'gate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _mode == 'gate'
                            ? const Color(0xFF00695C)
                            : Colors.grey.shade300,
                        foregroundColor: _mode == 'gate'
                            ? Colors.white
                            : Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Logic Gate Builder'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Gate Selection (Gate mode only)
              if (_mode == 'gate') ...[
                const Text(
                  'Select Logic Gate',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['AND', 'OR', 'NOT', 'NAND', 'NOR', 'XOR'].map((
                    gate,
                  ) {
                    final isSelected = gate == _selectedGate;
                    return ChoiceChip(
                      label: Text(gate),
                      selected: isSelected,
                      onSelected: (selected) => _applyGateConfig(gate),
                      selectedColor: const Color(0xFF00695C),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Note: XOR is not linearly separable with a single MP-Neuron',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.orange.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Number of Inputs (Manual mode only)
              if (_mode == 'manual') ...[
                Text(
                  'Number of Inputs: $_numInputs',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Slider(
                  value: _numInputs.toDouble(),
                  min: 1,
                  max: 4,
                  divisions: 3,
                  activeColor: const Color(0xFF00695C),
                  label: _numInputs.toString(),
                  onChanged: (value) {
                    setState(() {
                      _numInputs = value.toInt();
                      _inputs = List<int>.filled(_numInputs, 0);
                      _weights = List<double>.filled(_numInputs, 1.0);
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Inputs
              const Text(
                'Inputs',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...List.generate(_numInputs, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(width: 80, child: Text('Input x${i + 1}:')),
                      Expanded(
                        child: Slider(
                          value: _inputs[i].toDouble(),
                          min: 0,
                          max: 1,
                          divisions: 1,
                          activeColor: const Color(0xFF00695C),
                          label: _inputs[i].toString(),
                          onChanged: (value) {
                            setState(() => _inputs[i] = value.toInt());
                          },
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          _inputs[i].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Weights
              const Text(
                'Weights',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...List.generate(_numInputs, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(width: 80, child: Text('Weight w${i + 1}:')),
                      Expanded(
                        child: Slider(
                          value: _weights[i],
                          min: -2.0,
                          max: 2.0,
                          divisions: 40,
                          activeColor: const Color(0xFF00695C),
                          label: _weights[i].toStringAsFixed(1),
                          onChanged: (value) {
                            setState(() => _weights[i] = value);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 50,
                        child: Text(
                          _weights[i].toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Threshold
              const Text(
                'Threshold (Î¸)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _threshold,
                      min: 0.0,
                      max: 4.0,
                      divisions: 40,
                      activeColor: const Color(0xFF00695C),
                      label: _threshold.toStringAsFixed(1),
                      onChanged: (value) => setState(() => _threshold = value),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: Text(
                      _threshold.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Animation Controls
              const Text(
                'MP-Neuron Network Visualization',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? null : _startAnimation,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Run'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00695C),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: (_isAnimating && !_isPaused)
                        ? _pauseAnimation
                        : (_isAnimating ? _resumeAnimation : null),
                    icon: Icon(
                      _isPaused ? Icons.play_arrow : Icons.pause,
                      size: 18,
                    ),
                    label: Text(_isPaused ? 'Resume' : 'Pause'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _resetAnimation,
                    icon: const Icon(Icons.stop, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Network Diagram
              Container(
                height: 350,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: CustomPaint(
                  painter: MPNeuronNetworkPainter(
                    numInputs: _numInputs,
                    inputs: _inputs,
                    weights: _weights,
                    threshold: _threshold,
                    output: output,
                    animationStage: _animationStage,
                    animatingConnection: _animatingConnection,
                  ),
                  size: const Size(double.infinity, 350),
                ),
              ),
              const SizedBox(height: 16),

              // Animation Stage Indicator
              if (_isAnimating)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getAnimationStageText(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 24),

              // Computation Steps
              const Text(
                'Computation Steps',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weighted Sum: Î£ = ${_inputs.asMap().entries.map((e) => '(${e.value} Ã— ${_weights[e.key].toStringAsFixed(1)})').join(' + ')}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Î£ = ${_inputs.asMap().entries.fold<double>(0, (sum, e) => sum + e.value * _weights[e.key]).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Activation: f(Î£) = {1 if Î£ â‰¥ Î¸, 0 otherwise}',
                      style: TextStyle(fontSize: 14, fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'f(${_inputs.asMap().entries.fold<double>(0, (sum, e) => sum + e.value * _weights[e.key]).toStringAsFixed(2)}) = $output',
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00695C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Automatic Gate Testing (Gate mode only)
              if (_mode == 'gate') ...[
                const Text(
                  'Automatic Gate Testing',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _autoRunning ? null : _runAutomaticTest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                      ),
                      child: Text(
                        _autoRunning ? 'Testing...' : 'Run All Tests',
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _autoRunning = false;
                          _currentTestIndex = 0;
                          _autoResults = [];
                          _inputs = List<int>.filled(_numInputs, 0);
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                if (_autoResults.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _autoResults.every((r) => r['correct'])
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _autoResults.every((r) => r['correct'])
                            ? Colors.green.shade300
                            : Colors.orange.shade300,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Test Results:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Passed: ${_autoResults.where((r) => r['correct']).length} / ${_autoResults.length}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        if (!_autoResults.every((r) => r['correct'])) ...[
                          const SizedBox(height: 8),
                          Text(
                            'âš  $_selectedGate gate implementation is incorrect!',
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_selectedGate == 'XOR') ...[
                            const SizedBox(height: 8),
                            Text(
                              'ðŸ’¡ XOR cannot be implemented with a single MP-Neuron because it is not linearly separable. It requires a multi-layer perceptron.',
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],

              // Truth Table
              const Text(
                'Truth Table',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(
                    const Color(0xFF26A69A).withOpacity(0.2),
                  ),
                  columns: [
                    ...List.generate(
                      _numInputs,
                      (i) => DataColumn(
                        label: Text(
                          'x${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const DataColumn(
                      label: Text(
                        'Î£',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const DataColumn(
                      label: Text(
                        'Output',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows: truthTable.asMap().entries.map((entry) {
                    final i = entry.key;
                    final row = entry.value;
                    final isCurrentTest =
                        _autoRunning && i == _currentTestIndex;
                    final hasError =
                        _autoResults.isNotEmpty &&
                        !_autoRunning &&
                        i < _autoResults.length &&
                        !_autoResults[i]['correct'];

                    return DataRow(
                      color: MaterialStateProperty.all(
                        isCurrentTest
                            ? Colors.blue.shade50
                            : hasError
                            ? Colors.red.shade50
                            : null,
                      ),
                      cells: [
                        ...List.generate(
                          _numInputs,
                          (j) => DataCell(Text(row['inputs'][j].toString())),
                        ),
                        DataCell(Text(row['sum'].toStringAsFixed(2))),
                        DataCell(
                          Row(
                            children: [
                              Text(
                                row['output'].toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: row['output'] == 1
                                      ? const Color(0xFF00695C)
                                      : null,
                                ),
                              ),
                              if (isCurrentTest)
                                const Text(
                                  ' â† Current',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                  ),
                                ),
                              if (hasError)
                                Text(
                                  ' âœ— (Expected: ${_autoResults[i]['expected']})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Observations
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
                        Icon(
                          Icons.lightbulb_outline,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'MP-Neuron Characteristics',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'â€¢ Binary inputs: each input is either 0 or 1',
                      style: TextStyle(height: 1.5),
                    ),
                    const Text(
                      'â€¢ Weighted sum: Î£ = wâ‚xâ‚ + wâ‚‚xâ‚‚ + ... + wâ‚™xâ‚™',
                      style: TextStyle(height: 1.5),
                    ),
                    const Text(
                      'â€¢ Threshold activation: output = 1 if Î£ â‰¥ Î¸, else 0',
                      style: TextStyle(height: 1.5),
                    ),
                    const Text(
                      'â€¢ Can implement linearly separable logic functions',
                      style: TextStyle(height: 1.5),
                    ),
                    const Text(
                      'â€¢ XOR cannot be implemented with a single MP-Neuron (not linearly separable)',
                      style: TextStyle(height: 1.5),
                    ),
                    if (_mode == 'gate') ...[
                      const SizedBox(height: 12),
                      Text(
                        'Current Gate: $_selectedGate',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'This configuration implements the $_selectedGate logic gate using the MP-Neuron model.',
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getAnimationStageText() {
    switch (_animationStage) {
      case 1:
        return 'Step 1: Input values';
      case 2:
        return 'Step 2: Transmitting through connections (${_animatingConnection + 1}/$_numInputs)';
      case 3:
        return 'Step 3: Computing weighted sum Î£';
      case 4:
        return 'Step 4: Comparing with threshold Î¸';
      case 5:
        return 'Step 5: Output generated';
      default:
        return '';
    }
  }
}

class MPNeuronNetworkPainter extends CustomPainter {
  final int numInputs;
  final List<int> inputs;
  final List<double> weights;
  final double threshold;
  final int output;
  final int animationStage;
  final int animatingConnection;

  MPNeuronNetworkPainter({
    required this.numInputs,
    required this.inputs,
    required this.weights,
    required this.threshold,
    required this.output,
    required this.animationStage,
    required this.animatingConnection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final inputX = size.width * 0.15;
    final neuronX = size.width * 0.55;
    final outputX = size.width * 0.85;
    final centerY = size.height / 2;

    // Draw connections
    for (var i = 0; i < numInputs; i++) {
      final startY = centerY - (numInputs - 1) * 30 + i * 60;
      final isAnimating = animatingConnection == i;
      final hasAnimated =
          animationStage >= 3 ||
          (animationStage == 2 && animatingConnection > i);

      final paint = Paint()
        ..color = isAnimating || hasAnimated
            ? const Color(0xFF00695C)
            : Colors.grey.shade400
        ..strokeWidth = isAnimating ? 3 : 2
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(inputX + 25, startY),
        Offset(neuronX - 45, centerY),
        paint,
      );

      // Weight label
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'w${i + 1}=${weights[i].toStringAsFixed(1)}',
          style: TextStyle(
            color: isAnimating ? const Color(0xFF00695C) : Colors.black87,
            fontSize: 11,
            fontWeight: isAnimating ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      final labelX = (inputX + neuronX) / 2 - textPainter.width / 2;
      final labelY = (startY + centerY) / 2 - textPainter.height / 2;

      // Background for label
      final bgPaint = Paint()..color = Colors.white;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            labelX - 4,
            labelY - 2,
            textPainter.width + 8,
            textPainter.height + 4,
          ),
          const Radius.circular(4),
        ),
        bgPaint,
      );

      textPainter.paint(canvas, Offset(labelX, labelY));
    }

    // Draw input neurons
    for (var i = 0; i < numInputs; i++) {
      final y = centerY - (numInputs - 1) * 30 + i * 60;
      final isActive = inputs[i] == 1;
      final isHighlighted = animationStage >= 1;

      final paint = Paint()
        ..color = isActive ? const Color(0xFF00695C) : Colors.grey.shade300
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = isHighlighted ? const Color(0xFF00695C) : Colors.grey.shade600
        ..strokeWidth = isHighlighted ? 3 : 2
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(Offset(inputX, y), 22, paint);
      canvas.drawCircle(Offset(inputX, y), 22, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: 'x${i + 1}\n${inputs[i]}',
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(inputX - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw MP Neuron
    final neuronPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final neuronBorderPaint = Paint()
      ..color = animationStage >= 3
          ? const Color(0xFF800000)
          : Colors.grey.shade600
      ..strokeWidth = animationStage >= 3 ? 4 : 2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(neuronX, centerY), 45, neuronPaint);
    canvas.drawCircle(Offset(neuronX, centerY), 45, neuronBorderPaint);

    // Sigma symbol
    final sigmaPainter = TextPainter(
      text: const TextSpan(
        text: 'Î£',
        style: TextStyle(
          color: Color(0xFF800000),
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    sigmaPainter.layout();
    sigmaPainter.paint(
      canvas,
      Offset(neuronX - sigmaPainter.width / 2, centerY - 25),
    );

    // Sum value
    if (animationStage >= 3) {
      final sum = inputs.asMap().entries.fold<double>(
        0,
        (s, e) => s + e.value * weights[e.key],
      );
      final sumPainter = TextPainter(
        text: TextSpan(
          text: sum.toStringAsFixed(2),
          style: const TextStyle(
            color: Color(0xFF800000),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      sumPainter.layout();
      sumPainter.paint(
        canvas,
        Offset(neuronX - sumPainter.width / 2, centerY + 5),
      );
    }

    // Threshold comparison
    if (animationStage >= 4) {
      final sum = inputs.asMap().entries.fold<double>(
        0,
        (s, e) => s + e.value * weights[e.key],
      );
      final comparisonPainter = TextPainter(
        text: TextSpan(
          text:
              '${sum >= threshold ? "â‰¥" : "<"} Î¸=${threshold.toStringAsFixed(1)}',
          style: const TextStyle(color: Colors.black87, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      );
      comparisonPainter.layout();
      comparisonPainter.paint(
        canvas,
        Offset(neuronX - comparisonPainter.width / 2, centerY + 25),
      );
    }

    // Output connection
    final outputLinePaint = Paint()
      ..color = animationStage >= 5
          ? const Color(0xFF00695C)
          : Colors.grey.shade400
      ..strokeWidth = animationStage >= 5 ? 3 : 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(neuronX + 45, centerY),
      Offset(outputX - 25, centerY),
      outputLinePaint,
    );

    // Output neuron
    final outputPaint = Paint()
      ..color = animationStage >= 5 && output == 1
          ? const Color(0xFF00695C)
          : Colors.grey.shade300
      ..style = PaintingStyle.fill;

    final outputBorderPaint = Paint()
      ..color = animationStage >= 5
          ? const Color(0xFF00695C)
          : Colors.grey.shade600
      ..strokeWidth = animationStage >= 5 ? 3 : 2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(outputX, centerY), 25, outputPaint);
    canvas.drawCircle(Offset(outputX, centerY), 25, outputBorderPaint);

    final outputTextPainter = TextPainter(
      text: TextSpan(
        text: 'Out\n${animationStage >= 5 ? output : "?"}',
        style: TextStyle(
          color: animationStage >= 5 && output == 1
              ? Colors.white
              : Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    outputTextPainter.layout();
    outputTextPainter.paint(
      canvas,
      Offset(
        outputX - outputTextPainter.width / 2,
        centerY - outputTextPainter.height / 2,
      ),
    );

    // Labels
    final labelPainter = TextPainter(textDirection: TextDirection.ltr);

    labelPainter.text = const TextSpan(
      text: 'Input Layer',
      style: TextStyle(
        color: Color(0xFF800000),
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(inputX - labelPainter.width / 2, 15));

    labelPainter.text = const TextSpan(
      text: 'MP Neuron',
      style: TextStyle(
        color: Color(0xFF800000),
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(neuronX - labelPainter.width / 2, 15));

    labelPainter.text = const TextSpan(
      text: 'Output',
      style: TextStyle(
        color: Color(0xFF800000),
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(outputX - labelPainter.width / 2, 15));
  }

  @override
  bool shouldRepaint(MPNeuronNetworkPainter oldDelegate) {
    return oldDelegate.inputs != inputs ||
        oldDelegate.weights != weights ||
        oldDelegate.threshold != threshold ||
        oldDelegate.output != output ||
        oldDelegate.animationStage != animationStage ||
        oldDelegate.animatingConnection != animatingConnection;
  }
}
