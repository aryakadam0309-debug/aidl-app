import 'package:flutter/material.dart';

import 'dart:math' as math;

/// AI-6: Optical Character Recognition (OCR)
///
/// Simulated OCR system demonstrating digit recognition concepts.
/// Shows feature extraction, pattern matching, and confidence scores.
class Ai6OcrSim extends StatefulWidget {
  const Ai6OcrSim({super.key});

  @override
  State<Ai6OcrSim> createState() => _Ai6OcrSimState();
}

class _Ai6OcrSimState extends State<Ai6OcrSim> {
  // Drawing canvas
  List<Offset> _points = [];
  bool _isDrawing = false;

  // Recognition results
  String? _recognizedDigit;
  Map<String, double> _confidenceScores = {};
  bool _isProcessing = false;

  // Template patterns (simplified digit representations)
  final Map<String, List<List<int>>> _digitTemplates = {
    '0': [
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [1, 0, 0, 0, 1],
      [1, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
    ],
    '1': [
      [0, 0, 1, 0, 0],
      [0, 1, 1, 0, 0],
      [0, 0, 1, 0, 0],
      [0, 0, 1, 0, 0],
      [0, 1, 1, 1, 0],
    ],
    '2': [
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [0, 0, 1, 1, 0],
      [0, 1, 0, 0, 0],
      [1, 1, 1, 1, 1],
    ],
    '3': [
      [1, 1, 1, 1, 0],
      [0, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
      [0, 0, 0, 0, 1],
      [1, 1, 1, 1, 0],
    ],
    '4': [
      [1, 0, 0, 1, 0],
      [1, 0, 0, 1, 0],
      [1, 1, 1, 1, 1],
      [0, 0, 0, 1, 0],
      [0, 0, 0, 1, 0],
    ],
    '5': [
      [1, 1, 1, 1, 1],
      [1, 0, 0, 0, 0],
      [1, 1, 1, 1, 0],
      [0, 0, 0, 0, 1],
      [1, 1, 1, 1, 0],
    ],
    '6': [
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 0],
      [1, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
    ],
    '7': [
      [1, 1, 1, 1, 1],
      [0, 0, 0, 0, 1],
      [0, 0, 0, 1, 0],
      [0, 0, 1, 0, 0],
      [0, 1, 0, 0, 0],
    ],
    '8': [
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
    ],
    '9': [
      [0, 1, 1, 1, 0],
      [1, 0, 0, 0, 1],
      [0, 1, 1, 1, 1],
      [0, 0, 0, 0, 1],
      [0, 1, 1, 1, 0],
    ],
  };

  void _startDrawing(Offset point) {
    setState(() {
      _isDrawing = true;
      _points = [point];
      _recognizedDigit = null;
      _confidenceScores.clear();
    });
  }

  void _continueDrawing(Offset point) {
    if (_isDrawing) {
      setState(() => _points.add(point));
    }
  }

  void _endDrawing() {
    setState(() => _isDrawing = false);
  }

  void _clearCanvas() {
    setState(() {
      _points.clear();
      _recognizedDigit = null;
      _confidenceScores.clear();
    });
  }

  Future<void> _recognizeDigit() async {
    if (_points.isEmpty) return;

    setState(() => _isProcessing = true);

    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Convert drawing to grid
    final grid = _convertToGrid();

    // Calculate similarity with templates
    final scores = <String, double>{};
    for (var entry in _digitTemplates.entries) {
      scores[entry.key] = _calculateSimilarity(grid, entry.value);
    }

    // Normalize scores to confidence percentages
    final total = scores.values.reduce((a, b) => a + b);
    final confidences = scores.map((k, v) => MapEntry(k, (v / total) * 100));

    // Find best match
    final bestMatch = scores.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );

    setState(() {
      _confidenceScores = confidences;
      _recognizedDigit = bestMatch.key;
      _isProcessing = false;
    });
  }

  List<List<int>> _convertToGrid() {
    if (_points.isEmpty) return [];

    // Create 5x5 grid
    final grid = List.generate(5, (_) => List.filled(5, 0));

    // Find bounding box
    double minX = _points.first.dx;
    double maxX = _points.first.dx;
    double minY = _points.first.dy;
    double maxY = _points.first.dy;

    for (var point in _points) {
      minX = math.min(minX, point.dx);
      maxX = math.max(maxX, point.dx);
      minY = math.min(minY, point.dy);
      maxY = math.max(maxY, point.dy);
    }

    final width = maxX - minX;
    final height = maxY - minY;
    if (width == 0 || height == 0) return grid;

    // Map points to grid
    for (var point in _points) {
      final gridX = ((point.dx - minX) / width * 4).floor().clamp(0, 4);
      final gridY = ((point.dy - minY) / height * 4).floor().clamp(0, 4);
      grid[gridY][gridX] = 1;
    }

    return grid;
  }

  double _calculateSimilarity(List<List<int>> grid1, List<List<int>> grid2) {
    if (grid1.isEmpty || grid2.length != 5) return 0;

    int matches = 0;
    int total = 25;

    for (int i = 0; i < 5; i++) {
      for (int j = 0; j < 5; j++) {
        final val1 = i < grid1.length && j < grid1[i].length ? grid1[i][j] : 0;
        final val2 = grid2[i][j];
        if (val1 == val2) matches++;
      }
    }

    return matches / total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildDrawingCanvas(),
              const SizedBox(height: 16),
              _buildControls(),
              const SizedBox(height: 24),
              if (_recognizedDigit != null) _buildResults(),
              const SizedBox(height: 24),
              _buildDigitTemplates(),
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
        color: const Color(0xFFFF7043).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPERIMENT AI-6 Â· COMPUTER VISION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE64A19),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Optical Character Recognition (OCR)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Draw a digit (0-9) and watch the OCR system recognize it using pattern matching and feature extraction.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingCanvas() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: const Text(
              'DRAW A DIGIT (0-9)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
              ),
            ),
          ),
          GestureDetector(
            onPanStart: (details) => _startDrawing(details.localPosition),
            onPanUpdate: (details) => _continueDrawing(details.localPosition),
            onPanEnd: (_) => _endDrawing(),
            child: Container(
              width: double.infinity,
              height: 300,
              color: Colors.grey.shade100,
              child: CustomPaint(painter: _DrawingPainter(_points)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isProcessing || _points.isEmpty
                ? null
                : _recognizeDigit,
            icon: _isProcessing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.search),
            label: Text(_isProcessing ? 'Processing...' : 'Recognize'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE64A19),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: _clearCanvas,
          icon: const Icon(Icons.clear),
          label: const Text('Clear'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade300, width: 2),
          ),
          child: Column(
            children: [
              const Text(
                'RECOGNIZED DIGIT',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _recognizedDigit!,
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE64A19),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Confidence: ${_confidenceScores[_recognizedDigit]!.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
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
                'CONFIDENCE SCORES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              ..._confidenceScores.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: entry.key == _recognizedDigit
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: entry.value / 100,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(
                            entry.key == _recognizedDigit
                                ? Colors.green
                                : Colors.blue.shade300,
                          ),
                          minHeight: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 50,
                        child: Text(
                          '${entry.value.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDigitTemplates() {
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
            'DIGIT TEMPLATES (Pattern Matching)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _digitTemplates.entries.map((entry) {
              return Column(
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 50,
                    height: 50,
                    child: CustomPaint(painter: _TemplatePainter(entry.value)),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          const Text(
            'The system compares your drawing with these 5Ã—5 templates to find the best match.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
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
            'OCR THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Optical Character Recognition converts images of text into machine-readable format. '
            'This simulation uses template matching, but modern OCR systems employ deep learning models like CNNs.',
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
                  'OCR Pipeline:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text('1. Preprocessing: Normalization, noise reduction'),
                Text('2. Feature Extraction: Edge detection, contours'),
                Text('3. Recognition: Template matching or neural network'),
                Text('4. Post-processing: Context-based correction'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<Offset> points;

  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _TemplatePainter extends CustomPainter {
  final List<List<int>> template;

  _TemplatePainter(this.template);

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 5;

    for (int i = 0; i < 5; i++) {
      for (int j = 0; j < 5; j++) {
        if (template[i][j] == 1) {
          final rect = Rect.fromLTWH(
            j * cellSize,
            i * cellSize,
            cellSize,
            cellSize,
          );
          canvas.drawRect(rect, Paint()..color = Colors.black87);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
