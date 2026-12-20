import 'dart:math';

import 'package:flutter/material.dart';

// DL-8: Convolutional Neural Networks (CNN) Concepts
class Dl8Sim extends StatefulWidget {
  const Dl8Sim({super.key});

  @override
  State<Dl8Sim> createState() => _Dl8SimState();
}

class _Dl8SimState extends State<Dl8Sim> {
  String _selectedOperation = 'convolution';
  int _kernelSize = 3;
  int _stride = 1;
  int _padding = 0;

  final List<List<double>> _inputImage = [];
  late List<List<double>> _outputFeatureMap;

  // Sample 3x3 kernels
  final Map<String, List<List<double>>> _kernels = {
    'edge_vertical': [
      [-1, 0, 1],
      [-2, 0, 2],
      [-1, 0, 1],
    ],
    'edge_horizontal': [
      [-1, -2, -1],
      [0, 0, 0],
      [1, 2, 1],
    ],
    'sharpen': [
      [0, -1, 0],
      [-1, 5, -1],
      [0, -1, 0],
    ],
    'blur': [
      [1 / 9, 1 / 9, 1 / 9],
      [1 / 9, 1 / 9, 1 / 9],
      [1 / 9, 1 / 9, 1 / 9],
    ],
  };

  String _selectedKernel = 'edge_vertical';

  @override
  void initState() {
    super.initState();
    _generateInput();
    _applyConvolution();
  }

  void _generateInput() {
    final random = Random(42);
    for (var i = 0; i < 8; i++) {
      final row = <double>[];
      for (var j = 0; j < 8; j++) {
        // Create a simple pattern
        row.add((i + j) % 2 == 0 ? 1.0 : 0.0);
      }
      _inputImage.add(row);
    }
  }

  void _applyConvolution() {
    if (_selectedOperation == 'pooling') {
      _outputFeatureMap = _maxPooling(_inputImage, _kernelSize, _stride);
    } else {
      _outputFeatureMap = _convolve(
        _inputImage,
        _kernels[_selectedKernel]!,
        _stride,
        _padding,
      );
    }
  }

  List<List<double>> _convolve(
    List<List<double>> input,
    List<List<double>> kernel,
    int stride,
    int padding,
  ) {
    final inputH = input.length;
    final inputW = input[0].length;
    final kernelH = kernel.length;
    final kernelW = kernel[0].length;

    final outputH = ((inputH + 2 * padding - kernelH) / stride).floor() + 1;
    final outputW = ((inputW + 2 * padding - kernelW) / stride).floor() + 1;

    final output = List.generate(outputH, (_) => List.filled(outputW, 0.0));

    for (var i = 0; i < outputH; i++) {
      for (var j = 0; j < outputW; j++) {
        double sum = 0;
        for (var ki = 0; ki < kernelH; ki++) {
          for (var kj = 0; kj < kernelW; kj++) {
            final row = i * stride + ki - padding;
            final col = j * stride + kj - padding;

            if (row >= 0 && row < inputH && col >= 0 && col < inputW) {
              sum += input[row][col] * kernel[ki][kj];
            }
          }
        }
        output[i][j] = sum;
      }
    }

    return output;
  }

  List<List<double>> _maxPooling(
    List<List<double>> input,
    int poolSize,
    int stride,
  ) {
    final inputH = input.length;
    final inputW = input[0].length;

    final outputH = ((inputH - poolSize) / stride).floor() + 1;
    final outputW = ((inputW - poolSize) / stride).floor() + 1;

    final output = List.generate(outputH, (_) => List.filled(outputW, 0.0));

    for (var i = 0; i < outputH; i++) {
      for (var j = 0; j < outputW; j++) {
        double maxVal = double.negativeInfinity;
        for (var pi = 0; pi < poolSize; pi++) {
          for (var pj = 0; pj < poolSize; pj++) {
            final row = i * stride + pi;
            final col = j * stride + pj;
            if (row < inputH && col < inputW) {
              maxVal = max(maxVal, input[row][col]);
            }
          }
        }
        output[i][j] = maxVal;
      }
    }

    return output;
  }

  int _calculateOutputSize(
    int inputSize,
    int kernelSize,
    int stride,
    int padding,
  ) {
    return ((inputSize + 2 * padding - kernelSize) / stride).floor() + 1;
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
              'DEEP LEARNING Â· DL-8',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Convolutional Neural Networks',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Understand convolution, pooling, and feature extraction.',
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
              'CNN Operation Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Operation Type'),
            DropdownButton<String>(
              value: _selectedOperation,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: 'convolution',
                  child: Text('Convolution'),
                ),
                DropdownMenuItem(value: 'pooling', child: Text('Max Pooling')),
              ],
              onChanged: (val) => setState(() {
                _selectedOperation = val!;
                _applyConvolution();
              }),
            ),
            if (_selectedOperation == 'convolution') ...[
              const SizedBox(height: 16),
              const Text('Kernel Type'),
              DropdownButton<String>(
                value: _selectedKernel,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'edge_vertical',
                    child: Text('Vertical Edge'),
                  ),
                  DropdownMenuItem(
                    value: 'edge_horizontal',
                    child: Text('Horizontal Edge'),
                  ),
                  DropdownMenuItem(value: 'sharpen', child: Text('Sharpen')),
                  DropdownMenuItem(value: 'blur', child: Text('Blur')),
                ],
                onChanged: (val) => setState(() {
                  _selectedKernel = val!;
                  _applyConvolution();
                }),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '${_selectedOperation == "pooling" ? "Pool" : "Kernel"} Size: $_kernelSize',
            ),
            Slider(
              value: _kernelSize.toDouble(),
              min: 2,
              max: 4,
              divisions: 2,
              onChanged: (val) => setState(() {
                _kernelSize = val.toInt();
                _applyConvolution();
              }),
            ),
            const SizedBox(height: 16),
            Text('Stride: $_stride'),
            Slider(
              value: _stride.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              onChanged: (val) => setState(() {
                _stride = val.toInt();
                _applyConvolution();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    final outputSize = _calculateOutputSize(8, _kernelSize, _stride, _padding);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Layer Dimensions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDimensionCard('Input', '8 Ã— 8', Colors.blue),
                ),
                const Icon(Icons.arrow_forward),
                Expanded(
                  child: _buildDimensionCard(
                    _selectedOperation == 'pooling' ? 'Pooled' : 'Conv',
                    '$outputSize Ã— $outputSize',
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Formula: Output = âŒŠ(Input + 2Ã—Padding - Kernel) / StrideâŒ‹ + 1\n'
              'Result: âŒŠ(8 + 2Ã—$_padding - $_kernelSize) / $_strideâŒ‹ + 1 = $outputSize',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDimensionCard(String label, String dimension, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              dimension,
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
            Text(
              _selectedOperation == 'pooling'
                  ? 'Max Pooling Visualization'
                  : 'Convolution Visualization',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Input',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      AspectRatio(
                        aspectRatio: 1,
                        child: _buildGrid(_inputImage, Colors.blue),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 32),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Output',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      AspectRatio(
                        aspectRatio: 1,
                        child: _buildGrid(_outputFeatureMap, Colors.green),
                      ),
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

  Widget _buildGrid(List<List<double>> grid, Color baseColor) {
    if (grid.isEmpty) return Container();

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: grid[0].length,
      ),
      itemCount: grid.length * grid[0].length,
      itemBuilder: (context, index) {
        final row = index ~/ grid[0].length;
        final col = index % grid[0].length;
        final value = grid[row][col];

        // Normalize value for visualization
        final normalizedValue = (value + 1) / 2; // Assuming value in [-1, 1]

        return Container(
          decoration: BoxDecoration(
            color: baseColor.withOpacity(normalizedValue.clamp(0, 1)),
            border: Border.all(color: Colors.white, width: 0.5),
          ),
        );
      },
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
              'About CNNs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Convolutional Neural Networks use:\n\n'
              'â€¢ Convolution: Applies filters (kernels) to detect features like edges, textures\n'
              'â€¢ Pooling: Downsamples feature maps to reduce dimensions and computation\n'
              'â€¢ Stride: Controls how much the filter moves\n'
              'â€¢ Padding: Adds borders to maintain spatial dimensions\n\n'
              'CNNs excel at computer vision tasks: image classification, object detection, segmentation.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
