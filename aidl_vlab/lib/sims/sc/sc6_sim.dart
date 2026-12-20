import 'package:flutter/material.dart';

import 'dart:math' as math;

/// SC-6: Associative Memory Network: DHN and BAM
///
/// Discrete Hopfield Network and Bidirectional Associative Memory
class Sc6Sim extends StatefulWidget {
  const Sc6Sim({super.key});

  @override
  State<Sc6Sim> createState() => _Sc6SimState();
}

enum NetworkType { dhn, bam }

class _Sc6SimState extends State<Sc6Sim> {
  NetworkType _networkType = NetworkType.dhn;
  int _gridSize = 5;
  List<List<int>> _pattern = [];
  List<List<int>> _currentPattern = [];
  List<List<double>> _weights = [];
  int _iteration = 0;
  bool _converged = false;

  @override
  void initState() {
    super.initState();
    _initializePattern();
  }

  void _initializePattern() {
    // Initialize with random pattern
    final random = math.Random();
    _pattern = List.generate(
      _gridSize,
      (_) => List.generate(_gridSize, (_) => random.nextBool() ? 1 : -1),
    );
    _currentPattern = List.generate(_gridSize, (i) => List.from(_pattern[i]));
    _weights = List.generate(
      _gridSize * _gridSize,
      (_) => List.filled(_gridSize * _gridSize, 0.0),
    );
    _trainNetwork();
    setState(() {
      _iteration = 0;
      _converged = false;
    });
  }

  void _trainNetwork() {
    // Hebbian learning
    final size = _gridSize * _gridSize;
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        if (i != j) {
          final pi = _pattern[i ~/ _gridSize][i % _gridSize];
          final pj = _pattern[j ~/ _gridSize][j % _gridSize];
          _weights[i][j] = pi * pj.toDouble();
        }
      }
    }
  }

  void _addNoise(double noiseLevel) {
    final random = math.Random();
    for (var i = 0; i < _gridSize; i++) {
      for (var j = 0; j < _gridSize; j++) {
        if (random.nextDouble() < noiseLevel) {
          _currentPattern[i][j] *= -1;
        }
      }
    }
    setState(() {
      _iteration = 0;
      _converged = false;
    });
  }

  void _recallStep() {
    if (_converged) return;

    var changed = false;
    final List<List<int>> newPattern = List.generate(
      _gridSize,
      (i) => List<int>.from(_currentPattern[i]),
    );

    for (var i = 0; i < _gridSize; i++) {
      for (var j = 0; j < _gridSize; j++) {
        final idx = i * _gridSize + j;
        double sum = 0;

        for (var k = 0; k < _gridSize * _gridSize; k++) {
          final ki = k ~/ _gridSize;
          final kj = k % _gridSize;
          sum += _weights[idx][k] * _currentPattern[ki][kj];
        }

        final newValue = sum >= 0 ? 1 : -1;
        if (newValue != _currentPattern[i][j]) {
          newPattern[i][j] = newValue;
          changed = true;
        }
      }
    }

    setState(() {
      _currentPattern = newPattern;
      _iteration++;
      if (!changed) _converged = true;
    });
  }

  void _reset() {
    _currentPattern = List.generate(
      _gridSize,
      (i) => List<int>.from(_pattern[i]),
    );
    setState(() {
      _iteration = 0;
      _converged = false;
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
              _buildNetworkSelector(),
              const SizedBox(height: 16),
              _buildControls(),
              const SizedBox(height: 16),
              _buildPatternDisplay(),
              const SizedBox(height: 16),
              _buildInfo(),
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
                    label: const Text('Hopfield (DHN)'),
                    selected: _networkType == NetworkType.dhn,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _networkType = NetworkType.dhn);
                        _initializePattern();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('BAM'),
                    selected: _networkType == NetworkType.bam,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _networkType = NetworkType.bam);
                        _initializePattern();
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
                  onPressed: _converged ? null : _recallStep,
                  child: const Text('Recall Step'),
                ),
                ElevatedButton(onPressed: _reset, child: const Text('Reset')),
                ElevatedButton(
                  onPressed: _initializePattern,
                  child: const Text('New Pattern'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Add Noise:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => _addNoise(0.1),
                  child: const Text('10%'),
                ),
                ElevatedButton(
                  onPressed: () => _addNoise(0.2),
                  child: const Text('20%'),
                ),
                ElevatedButton(
                  onPressed: () => _addNoise(0.3),
                  child: const Text('30%'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Iteration: $_iteration',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              _converged ? 'Status: Converged âœ“' : 'Status: Recalling...',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _converged ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatternDisplay() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Original Pattern',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildGrid(_pattern),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Current Pattern',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildGrid(_currentPattern),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<List<int>> pattern) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _gridSize,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
        ),
        itemCount: _gridSize * _gridSize,
        itemBuilder: (context, index) {
          final i = index ~/ _gridSize;
          final j = index % _gridSize;
          return Container(
            color: pattern[i][j] == 1 ? Colors.black : Colors.white,
            child: const SizedBox.expand(),
          );
        },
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
            Text(
              _networkType == NetworkType.dhn
                  ? 'Discrete Hopfield Network'
                  : 'Bidirectional Associative Memory',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_networkType == NetworkType.dhn) ...[
              const Text('â€¢ Recurrent neural network'),
              const Text('â€¢ Content-addressable memory'),
              const Text('â€¢ Pattern completion and error correction'),
              const Text('â€¢ Energy function minimization'),
              const Text('â€¢ Hebbian learning: W = X^T * X'),
            ] else ...[
              const Text('â€¢ Bidirectional hetero-associative memory'),
              const Text('â€¢ Two-layer architecture'),
              const Text('â€¢ Associates patterns between layers'),
              const Text('â€¢ Iterative forward and backward passes'),
              const Text('â€¢ Useful for pattern association tasks'),
            ],
          ],
        ),
      ),
    );
  }
}
