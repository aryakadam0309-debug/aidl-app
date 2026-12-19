import 'dart:async';
import 'package:flutter/material.dart';
import '../../utils/ml_algorithms.dart';

/// ML-3: K-Means Clustering Simulation
/// 
/// Interactive visualization of the K-Means clustering algorithm showing
/// centroid initialization, cluster assignment, and iterative updates.
class Ml3Sim extends StatefulWidget {
  const Ml3Sim({super.key});

  @override
  State<Ml3Sim> createState() => _Ml3SimState();
}

class _Ml3SimState extends State<Ml3Sim> {
  late List<Point2D> _data;
  late KMeans _kmeans;
  
  int _k = 3;
  String _initMethod = 'random';
  int _currentIteration = 0;
  bool _isAnimating = false;
  Timer? _animationTimer;
  
  final List<Color> _clusterColors = [
    Colors.blue.shade700,
    Colors.red.shade700,
    Colors.green.shade700,
    Colors.orange.shade700,
    Colors.purple.shade700,
    Colors.teal.shade700,
  ];

  @override
  void initState() {
    super.initState();
    _generateData();
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  void _generateData() {
    final generator = DatasetGenerator(seed: 42);
    _data = generator.generateClusters(4, 25, 0.8);
    _kmeans = KMeans(_k, maxIterations: 50, seed: 123);
    setState(() {
      _currentIteration = 0;
    });
  }

  void _runKMeans() {
    setState(() {
      _kmeans = KMeans(_k, maxIterations: 50, seed: 123);
      _kmeans.fit(_data, initMethod: _initMethod);
      _currentIteration = _kmeans.inertiaHistory.length;
    });
  }

  void _stepAnimation() {
    if (_currentIteration >= _kmeans.inertiaHistory.length) {
      return;
    }
    setState(() {
      _currentIteration++;
    });
  }

  void _startAnimation() {
    if (_isAnimating) return;
    
    // Reset and fit
    _kmeans = KMeans(_k, maxIterations: 50, seed: 123);
    _kmeans.fit(_data, initMethod: _initMethod);
    
    setState(() {
      _isAnimating = true;
      _currentIteration = 0;
    });

    _animationTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_currentIteration >= _kmeans.inertiaHistory.length) {
        timer.cancel();
        setState(() => _isAnimating = false);
        return;
      }
      setState(() => _currentIteration++);
    });
  }

  void _stopAnimation() {
    _animationTimer?.cancel();
    setState(() => _isAnimating = false);
  }

  void _reset() {
    _animationTimer?.cancel();
    setState(() {
      _isAnimating = false;
      _currentIteration = 0;
      _kmeans = KMeans(_k, maxIterations: 50, seed: 123);
    });
  }

  @override
  Widget build(BuildContext context) {
    final showCentroids = _currentIteration > 0;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML-3: K-Means Clustering'),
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
                      'MACHINE LEARNING · ML-3',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF388E3C),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'K-Means Clustering',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Step through centroid assignment and updates, compare initialization strategies, and inspect clustering quality.',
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

              // K clusters slider
              Row(
                children: [
                  const SizedBox(width: 120, child: Text('K clusters:')),
                  Expanded(
                    child: Slider(
                      value: _k.toDouble(),
                      min: 2,
                      max: 6,
                      divisions: 4,
                      activeColor: const Color(0xFF388E3C),
                      label: _k.toString(),
                      onChanged: _isAnimating ? null : (value) {
                        setState(() {
                          _k = value.toInt();
                          _reset();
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

              // Initialization method
              Row(
                children: [
                  const SizedBox(width: 120, child: Text('Initialization:')),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Random'),
                          selected: _initMethod == 'random',
                          onSelected: _isAnimating ? null : (selected) {
                            if (selected) {
                              setState(() {
                                _initMethod = 'random';
                                _reset();
                              });
                            }
                          },
                          selectedColor: const Color(0xFF388E3C),
                          labelStyle: TextStyle(
                            color: _initMethod == 'random' ? Colors.white : Colors.black87,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('K-Means++'),
                          selected: _initMethod == 'kmeans++',
                          onSelected: _isAnimating ? null : (selected) {
                            if (selected) {
                              setState(() {
                                _initMethod = 'kmeans++';
                                _reset();
                              });
                            }
                          },
                          selectedColor: const Color(0xFF388E3C),
                          labelStyle: TextStyle(
                            color: _initMethod == 'kmeans++' ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Control Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? null : _startAnimation,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Animate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF388E3C),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? _stopAnimation : null,
                    icon: const Icon(Icons.pause, size: 18),
                    label: const Text('Pause'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? null : _stepAnimation,
                    icon: const Icon(Icons.skip_next, size: 18),
                    label: const Text('Step'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? null : _runKMeans,
                    icon: const Icon(Icons.fast_forward, size: 18),
                    label: const Text('Run All'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isAnimating ? null : _reset,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Iteration counter
              if (showCentroids)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.refresh, color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Iteration: $_currentIteration / ${_kmeans.inertiaHistory.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Clustering Visualization
              const Text(
                'Clustering Visualization',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                height: 400,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: CustomPaint(
                  painter: KMeansPlotPainter(
                    data: _data,
                    kmeans: _kmeans,
                    currentIteration: _currentIteration,
                    clusterColors: _clusterColors,
                  ),
                  size: const Size(double.infinity, 400),
                ),
              ),
              const SizedBox(height: 16),

              // Legend
              if (showCentroids) ...[
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: List.generate(_k, (i) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _clusterColors[i % _clusterColors.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('Cluster ${i + 1}', style: const TextStyle(fontSize: 12)),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: 24),
              ],

              // Inertia Chart
              if (_kmeans.inertiaHistory.isNotEmpty) ...[
                const Text(
                  'Inertia Over Iterations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inertia measures within-cluster sum of squared distances. Lower is better.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: CustomPaint(
                    painter: InertiaChartPainter(
                      inertiaHistory: _kmeans.inertiaHistory,
                      currentIteration: _currentIteration,
                    ),
                    size: const Size(double.infinity, 200),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Initial Inertia', style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            _kmeans.inertiaHistory.first.toStringAsFixed(2),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Final Inertia', style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            _kmeans.inertiaHistory.last.toStringAsFixed(2),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF388E3C)),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Iterations', style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_kmeans.inertiaHistory.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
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
                          'How K-Means Works',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Initialize K centroids (randomly or with K-Means++)\n'
                      '2. Assign each point to its nearest centroid\n'
                      '3. Update centroids to the mean of assigned points\n'
                      '4. Repeat steps 2-3 until convergence',
                      style: TextStyle(fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '💡 Initialization Methods:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Random: Select K random points as initial centroids\n'
                      '• K-Means++: Choose centroids that are far apart (usually better)',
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

class KMeansPlotPainter extends CustomPainter {
  final List<Point2D> data;
  final KMeans kmeans;
  final int currentIteration;
  final List<Color> clusterColors;

  KMeansPlotPainter({
    required this.data,
    required this.kmeans,
    required this.currentIteration,
    required this.clusterColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    // Data bounds
    final minX = data.map((p) => p.x).reduce((a, b) => a < b ? a : b) - 0.5;
    final maxX = data.map((p) => p.x).reduce((a, b) => a > b ? a : b) + 0.5;
    final minY = data.map((p) => p.y).reduce((a, b) => a < b ? a : b) - 0.5;
    final maxY = data.map((p) => p.y).reduce((a, b) => a > b ? a : b) + 0.5;

    Offset toCanvas(double x, double y) {
      final canvasX = padding + ((x - minX) / (maxX - minX)) * plotWidth;
      final canvasY = padding + ((maxY - y) / (maxY - minY)) * plotHeight;
      return Offset(canvasX, canvasY);
    }

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    for (var i = 0; i < 5; i++) {
      final x = minX + (maxX - minX) * i / 4;
      final pos = toCanvas(x, 0);
      canvas.drawLine(
        Offset(pos.dx, padding),
        Offset(pos.dx, size.height - padding),
        gridPaint,
      );

      final y = minY + (maxY - minY) * i / 4;
      final posY = toCanvas(0, y);
      canvas.drawLine(
        Offset(padding, posY.dy),
        Offset(size.width - padding, posY.dy),
        gridPaint,
      );
    }

    // Draw data points
    final showAssignments = currentIteration > 0 && kmeans.assignments.isNotEmpty;
    
    for (var i = 0; i < data.length; i++) {
      final point = data[i];
      final pos = toCanvas(point.x, point.y);
      
      final color = showAssignments
          ? clusterColors[kmeans.assignments[i] % clusterColors.length]
          : Colors.grey.shade600;
      
      final paint = Paint()
        ..color = color.withOpacity(0.7)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(pos, 5, paint);
      
      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pos, 5, borderPaint);
    }

    // Draw centroids
    if (currentIteration > 0 && kmeans.centroids.isNotEmpty) {
      for (var i = 0; i < kmeans.centroids.length; i++) {
        final centroid = kmeans.centroids[i];
        final pos = toCanvas(centroid.x, centroid.y);
        final color = clusterColors[i % clusterColors.length];
        
        // Outer glow
        final glowPaint = Paint()
          ..color = color.withOpacity(0.3)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pos, 15, glowPaint);
        
        // Centroid marker (X shape)
        final markerPaint = Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy - 8),
          Offset(pos.dx + 8, pos.dy + 8),
          markerPaint,
        );
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy + 8),
          Offset(pos.dx + 8, pos.dy - 8),
          markerPaint,
        );
        
        // White border
        final borderPaint = Paint()
          ..color = Colors.white
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy - 8),
          Offset(pos.dx + 8, pos.dy + 8),
          borderPaint,
        );
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy + 8),
          Offset(pos.dx + 8, pos.dy - 8),
          borderPaint,
        );
        
        // Draw again on top
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy - 8),
          Offset(pos.dx + 8, pos.dy + 8),
          markerPaint,
        );
        canvas.drawLine(
          Offset(pos.dx - 8, pos.dy + 8),
          Offset(pos.dx + 8, pos.dy - 8),
          markerPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(KMeansPlotPainter oldDelegate) {
    return oldDelegate.currentIteration != currentIteration;
  }
}

class InertiaChartPainter extends CustomPainter {
  final List<double> inertiaHistory;
  final int currentIteration;

  InertiaChartPainter({
    required this.inertiaHistory,
    required this.currentIteration,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (inertiaHistory.isEmpty) return;

    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    final minInertia = inertiaHistory.reduce((a, b) => a < b ? a : b);
    final maxInertia = inertiaHistory.reduce((a, b) => a > b ? a : b);
    final inertiaRange = maxInertia - minInertia;

    Offset toCanvas(int iteration, double inertia) {
      final x = padding + (iteration / (inertiaHistory.length - 1)) * plotWidth;
      final y = padding + ((maxInertia - inertia) / inertiaRange) * plotHeight;
      return Offset(x, y);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw line
    final linePaint = Paint()
      ..color = const Color(0xFF388E3C)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final visibleIterations = currentIteration.clamp(0, inertiaHistory.length);
    
    if (visibleIterations > 1) {
      final path = Path();
      for (var i = 0; i < visibleIterations; i++) {
        final point = toCanvas(i, inertiaHistory[i]);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, linePaint);

      // Draw points
      for (var i = 0; i < visibleIterations; i++) {
        final point = toCanvas(i, inertiaHistory[i]);
        final pointPaint = Paint()
          ..color = const Color(0xFF388E3C)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(point, 3, pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(InertiaChartPainter oldDelegate) {
    return oldDelegate.currentIteration != currentIteration ||
        oldDelegate.inertiaHistory != inertiaHistory;
  }
}
