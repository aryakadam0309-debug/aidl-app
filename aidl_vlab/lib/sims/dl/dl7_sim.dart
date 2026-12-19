import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Dl7Sim extends StatefulWidget {
  const Dl7Sim({super.key});

  @override
  State<Dl7Sim> createState() => _Dl7SimState();
}

class _Dl7SimState extends State<Dl7Sim> {
  final List<Offset?> _points = [];
  final Map<int, List<String>> _savedDrawings = {};
  int _currentDigit = 0;
  int _totalDrawings = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrawings();
  }

  Future<void> _loadDrawings() async {
    final prefs = await SharedPreferences.getInstance();
    
    for (int digit = 0; digit <= 9; digit++) {
      final key = 'digit_$digit';
      final drawings = prefs.getStringList(key) ?? [];
      _savedDrawings[digit] = drawings;
      _totalDrawings += drawings.length;
    }
    
    setState(() {
      _isLoading = false;
      _updateSuggestedDigit();
    });
  }

  Future<void> _saveDrawing() async {
    if (_points.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please draw something first!')),
      );
      return;
    }

    // Convert points to JSON string for storage
    final drawingData = _points.map((p) {
      if (p == null) return null;
      return {'x': p.dx, 'y': p.dy};
    }).toList();
    
    final drawingJson = jsonEncode(drawingData);
    
    final prefs = await SharedPreferences.getInstance();
    final key = 'digit_$_currentDigit';
    final drawings = _savedDrawings[_currentDigit] ?? [];
    drawings.add(drawingJson);
    _savedDrawings[_currentDigit] = drawings;
    
    await prefs.setStringList(key, drawings);
    
    setState(() {
      _totalDrawings++;
      _points.clear();
      _updateSuggestedDigit();
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Digit $_currentDigit saved! Total: $_totalDrawings drawings'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _updateSuggestedDigit() {
    // Suggest the digit with the fewest samples
    int minCount = 999999;
    int suggestedDigit = 0;
    
    for (int digit = 0; digit <= 9; digit++) {
      final count = _savedDrawings[digit]?.length ?? 0;
      if (count < minCount) {
        minCount = count;
        suggestedDigit = digit;
      }
    }
    
    _currentDigit = suggestedDigit;
  }

  Future<void> _undoLast() async {
    if (_savedDrawings[_currentDigit]?.isEmpty ?? true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No drawings of digit $_currentDigit to undo')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final key = 'digit_$_currentDigit';
    final drawings = _savedDrawings[_currentDigit]!;
    drawings.removeLast();
    
    await prefs.setStringList(key, drawings);
    
    setState(() {
      _totalDrawings--;
      _updateSuggestedDigit();
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Last drawing removed')),
      );
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This will delete all saved drawings. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final prefs = await SharedPreferences.getInstance();
    for (int digit = 0; digit <= 9; digit++) {
      await prefs.remove('digit_$digit');
      _savedDrawings[digit] = [];
    }
    
    setState(() {
      _totalDrawings = 0;
      _points.clear();
      _currentDigit = 0;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All drawings cleared')),
      );
    }
  }

  int _getDigitCount(int digit) => _savedDrawings[digit]?.length ?? 0;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hand-Drawn Digit Collector'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Clear All Data',
            onPressed: _clearAll,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      '📝 Draw the digit shown below',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Draw large and centered. Try different writing styles for diversity.',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Current digit to draw
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Draw this digit:',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_currentDigit',
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Text(
                      'You have ${_getDigitCount(_currentDigit)} samples',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Drawing canvas
            Card(
              clipBehavior: Clip.antiAlias,
              child: AspectRatio(
                aspectRatio: 1,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _points.add(_localPosition(details.localPosition));
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _points.add(_localPosition(details.localPosition));
                    });
                  },
                  onPanEnd: (details) {
                    setState(() {
                      _points.add(null); // Add separator for stroke
                    });
                  },
                  child: Container(
                    color: Colors.black,
                    child: CustomPaint(
                      painter: _DrawingPainter(_points),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Control buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _points.clear();
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveDrawing,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Drawing'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _undoLast,
              icon: const Icon(Icons.undo),
              label: const Text('Undo Last Drawing'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            // Statistics
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dataset Statistics',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Total Drawings: $_totalDrawings',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Per-digit counts
                    ...List.generate(10, (digit) {
                      final count = _getDigitCount(digit);
                      final isCurrentDigit = digit == _currentDigit;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              child: Text(
                                'Digit $digit:',
                                style: TextStyle(
                                  fontWeight: isCurrentDigit 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                  color: isCurrentDigit 
                                      ? Colors.blue 
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: count / max(_totalDrawings / 10, 1),
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isCurrentDigit ? Colors.blue : Colors.green,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 30,
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontWeight: isCurrentDigit 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    
                    // Balance indicator
                    if (_totalDrawings > 0) ...[
                      const Divider(),
                      const SizedBox(height: 8),
                      _buildBalanceIndicator(),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tips
            Card(
              color: Colors.amber[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.amber[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Tips for Better Data',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('• Draw each digit large and centered'),
                    const Text('• Try different writing styles (print, cursive)'),
                    const Text('• Aim for 30+ samples per digit'),
                    const Text('• Ask friends to contribute for more diversity'),
                    const Text('• Keep roughly equal counts for all digits'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceIndicator() {
    final counts = List.generate(10, (i) => _getDigitCount(i));
    final minCount = counts.reduce(min);
    final maxCount = counts.reduce(max);
    final avgCount = _totalDrawings / 10;
    
    final isBalanced = maxCount - minCount <= avgCount * 0.3;
    
    return Row(
      children: [
        Icon(
          isBalanced ? Icons.check_circle : Icons.warning,
          color: isBalanced ? Colors.green : Colors.orange,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            isBalanced
                ? 'Dataset is well balanced!'
                : 'Dataset is imbalanced. Draw more of the suggested digit.',
            style: TextStyle(
              color: isBalanced ? Colors.green[700] : Colors.orange[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Offset _localPosition(Offset position) {
    // Normalize to 0-280 range (matching canvas size)
    return position;
  }
}

class _DrawingPainter extends CustomPainter {
  final List<Offset?> points;

  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DrawingPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
