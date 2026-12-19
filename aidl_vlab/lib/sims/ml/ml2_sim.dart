import 'package:flutter/material.dart';
import '../../utils/ml_algorithms.dart';

/// ML-2: K-Nearest Neighbors (KNN) Simulation
/// 
/// Interactive visualization of the KNN algorithm showing how points are classified
/// based on their k nearest neighbors.
class Ml2Sim extends StatefulWidget {
  const Ml2Sim({super.key});

  @override
  State<Ml2Sim> createState() => _Ml2SimState();
}

class _Ml2SimState extends State<Ml2Sim> {
  late List<Point2D> _allData;
  late List<Point2D> _trainData;
  late List<Point2D> _testData;
  
  int _k = 3;
  String _metric = 'euclidean';
  String _dataset = 'moons';
  Point2D? _queryPoint;
  ClassificationResult? _queryResult;
  
  double _trainAccuracy = 0.0;
  double _testAccuracy = 0.0;

  @override
  void initState() {
    super.initState();
    _generateData();
  }

  void _generateData() {
    final generator = DatasetGenerator(seed: 42);
    
    switch (_dataset) {
      case 'moons':
        _allData = generator.generateMoons(45, 0.3);
        break;
      case 'circles':
        _allData = generator.generateCircles(40, 0.2);
        break;
      case 'linear':
        _allData = generator.generateLinear(50, 0.3);
        break;
      default:
        _allData = generator.generateMoons(45, 0.3);
    }

    // Split into train/test
    final splitter = DataSplitter(seed: 123);
    final split = splitter.trainTestSplit(_allData, 0.7);
    _trainData = split['train']!;
    _testData = split['test']!;

    _calculateAccuracies();
  }

  void _calculateAccuracies() {
    final knn = KNN(_trainData, _k, metric: _metric);
    _trainAccuracy = knn.accuracy(_trainData);
    _testAccuracy = knn.accuracy(_testData);
  }

  void _classifyQuery(Point2D point) {
    final knn = KNN(_trainData, _k, metric: _metric);
    setState(() {
      _queryPoint = point;
      _queryResult = knn.classify(point);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML-2: K-Nearest Neighbors'),
        backgroundColor: const Color(0xFF388E3C),
      ),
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
                  color: const Color(0xFF66BB6A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MACHINE LEARNING · ML-2',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF388E3C),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'K-Nearest Neighbors (KNN)',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Classify points by their nearest examples and explore how distance, voting, and k shape predictions.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Controls
              const Text(
                'Configuration',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // K value slider
              Row(
                children: [
                  const SizedBox(width: 100, child: Text('K value:')),
                  Expanded(
                    child: Slider(
                      value: _k.toDouble(),
                      min: 1,
                      max: 15,
                      divisions: 14,
                      activeColor: const Color(0xFF388E3C),
                      label: _k.toString(),
                      onChanged: (value) {
                        setState(() {
                          _k = value.toInt();
                          _calculateAccuracies();
                          if (_queryPoint != null) {
                            _classifyQuery(_queryPoint!);
                          }
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      _k.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),

              // Distance metric
              Row(
                children: [
                  const SizedBox(width: 100, child: Text('Distance:')),
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'euclidean', label: Text('Euclidean')),
                        ButtonSegment(value: 'manhattan', label: Text('Manhattan')),
                      ],
                      selected: {_metric},
                      onSelectionChanged: (Set<String> selected) {
                        setState(() {
                          _metric = selected.first;
                          _calculateAccuracies();
                          if (_queryPoint != null) {
                            _classifyQuery(_queryPoint!);
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Dataset selection
              Row(
                children: [
                  const SizedBox(width: 100, child: Text('Dataset:')),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children: ['moons', 'circles', 'linear'].map((ds) {
                        return ChoiceChip(
                          label: Text(ds[0].toUpperCase() + ds.substring(1)),
                          selected: _dataset == ds,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _dataset = ds;
                                _queryPoint = null;
                                _queryResult = null;
                                _generateData();
                              });
                            }
                          },
                          selectedColor: const Color(0xFF388E3C),
                          labelStyle: TextStyle(
                            color: _dataset == ds ? Colors.white : Colors.black87,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Accuracies
              Row(
                children: [
                  Expanded(
                    child: _AccuracyCard(
                      'Training Accuracy',
                      _trainAccuracy,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AccuracyCard(
                      'Test Accuracy',
                      _testAccuracy,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Interactive Plot
              const Text(
                'Interactive Plot',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap anywhere to classify a new point',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              Container(
                height: 400,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: GestureDetector(
                  onTapDown: (details) {
                    final RenderBox box = context.findRenderObject() as RenderBox;
                    final localPosition = box.globalToLocal(details.globalPosition);
                    
                    // Convert to data coordinates (approximate)
                    // This is simplified - in real implementation, need proper coordinate mapping
                    final dataX = (localPosition.dx / box.size.width - 0.5) * 4;
                    final dataY = (0.5 - localPosition.dy / box.size.height) * 4;
                    
                    _classifyQuery(Point2D(dataX, dataY));
                  },
                  child: CustomPaint(
                    painter: KNNPlotPainter(
                      trainData: _trainData,
                      testData: _testData,
                      queryPoint: _queryPoint,
                      queryResult: _queryResult,
                      k: _k,
                    ),
                    size: const Size(double.infinity, 400),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Legend
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _LegendItem(Colors.blue.shade700, 'Class 0 (Train)'),
                  _LegendItem(Colors.red.shade700, 'Class 1 (Train)'),
                  _LegendItem(Colors.blue.shade300, 'Class 0 (Test)'),
                  _LegendItem(Colors.red.shade300, 'Class 1 (Test)'),
                  if (_queryPoint != null)
                    _LegendItem(Colors.purple, 'Query Point'),
                  if (_queryResult != null && _queryResult!.neighbors.isNotEmpty)
                    _LegendItem(Colors.orange, 'K-Nearest Neighbors'),
                ],
              ),
              const SizedBox(height: 24),

              // Query Results
              if (_queryPoint != null && _queryResult != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology, color: Colors.purple.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Query Point Classification',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Position: (${_queryPoint!.x.toStringAsFixed(2)}, ${_queryPoint!.y.toStringAsFixed(2)})'),
                      const SizedBox(height: 8),
                      Text(
                        'Predicted Class: ${_queryResult!.label}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _queryResult!.label == 0 ? Colors.blue.shade700 : Colors.red.shade700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Based on $_k nearest neighbors'),
                      const SizedBox(height: 8),
                      Text(
                        'Neighbors: ${_queryResult!.neighbors.where((n) => n.label == 0).length} × Class 0, '
                        '${_queryResult!.neighbors.where((n) => n.label == 1).length} × Class 1',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // How It Works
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
                        Icon(Icons.lightbulb_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'How KNN Works',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Calculate distance from query point to all training points\n'
                      '2. Find the K nearest neighbors\n'
                      '3. Take a majority vote among neighbors\n'
                      '4. Assign the most common class to the query point',
                      style: TextStyle(fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '💡 Tips:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Small K: more sensitive to noise, complex boundaries\n'
                      '• Large K: smoother boundaries, less sensitive to noise\n'
                      '• Euclidean: straight-line distance\n'
                      '• Manhattan: grid-like distance (city blocks)',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccuracyCard extends StatelessWidget {
  final String label;
  final double accuracy;
  final Color color;

  const _AccuracyCard(this.label, this.accuracy, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            '${(accuracy * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem(this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class KNNPlotPainter extends CustomPainter {
  final List<Point2D> trainData;
  final List<Point2D> testData;
  final Point2D? queryPoint;
  final ClassificationResult? queryResult;
  final int k;

  KNNPlotPainter({
    required this.trainData,
    required this.testData,
    this.queryPoint,
    this.queryResult,
    required this.k,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    // Data bounds
    const minX = -2.5;
    const maxX = 2.5;
    const minY = -2.0;
    const maxY = 2.0;

    Offset toCanvas(double x, double y) {
      final canvasX = padding + ((x - minX) / (maxX - minX)) * plotWidth;
      final canvasY = padding + ((maxY - y) / (maxY - minY)) * plotHeight;
      return Offset(canvasX, canvasY);
    }

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    for (var i = -2; i <= 2; i++) {
      final x = toCanvas(i.toDouble(), 0);
      canvas.drawLine(
        Offset(x.dx, padding),
        Offset(x.dx, size.height - padding),
        gridPaint,
      );
      
      final y = toCanvas(0, i.toDouble());
      canvas.drawLine(
        Offset(padding, y.dy),
        Offset(size.width - padding, y.dy),
        gridPaint,
      );
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    final origin = toCanvas(0, 0);
    canvas.drawLine(
      Offset(padding, origin.dy),
      Offset(size.width - padding, origin.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(origin.dx, padding),
      Offset(origin.dx, size.height - padding),
      axisPaint,
    );

    // Draw connections to neighbors
    if (queryPoint != null && queryResult != null) {
      final linePaint = Paint()
        ..color = Colors.orange.withOpacity(0.3)
        ..strokeWidth = 1.5;

      final queryPos = toCanvas(queryPoint!.x, queryPoint!.y);
      for (var neighbor in queryResult!.neighbors) {
        final neighborPos = toCanvas(neighbor.x, neighbor.y);
        canvas.drawLine(queryPos, neighborPos, linePaint);
      }
    }

    // Draw training data
    for (var point in trainData) {
      final pos = toCanvas(point.x, point.y);
      final paint = Paint()
        ..color = point.label == 0 ? Colors.blue.shade700 : Colors.red.shade700
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(pos, 5, paint);
      
      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pos, 5, borderPaint);
    }

    // Draw test data
    for (var point in testData) {
      final pos = toCanvas(point.x, point.y);
      final paint = Paint()
        ..color = point.label == 0 ? Colors.blue.shade300 : Colors.red.shade300
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(pos, 4, paint);
    }

    // Draw neighbors (highlight)
    if (queryResult != null) {
      for (var neighbor in queryResult!.neighbors) {
        final pos = toCanvas(neighbor.x, neighbor.y);
        final highlightPaint = Paint()
          ..color = Colors.orange
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(pos, 8, highlightPaint);
      }
    }

    // Draw query point
    if (queryPoint != null) {
      final pos = toCanvas(queryPoint!.x, queryPoint!.y);
      
      // Outer glow
      final glowPaint = Paint()
        ..color = Colors.purple.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 12, glowPaint);
      
      // Main point
      final paint = Paint()
        ..color = Colors.purple
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 7, paint);
      
      // Border
      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pos, 7, borderPaint);
    }
  }

  @override
  bool shouldRepaint(KNNPlotPainter oldDelegate) {
    return oldDelegate.queryPoint != queryPoint ||
        oldDelegate.queryResult != queryResult ||
        oldDelegate.k != k;
  }
}
