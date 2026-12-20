import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../utils/decision_tree.dart';

class Ml1Sim extends StatefulWidget {
  const Ml1Sim({super.key});

  @override
  State<Ml1Sim> createState() => _Ml1SimState();
}

class _Ml1SimState extends State<Ml1Sim> {
  int _maxDepth = 4;
  int _minSamplesLeaf = 3;
  Criterion _criterion = Criterion.gini;
  double _noise = 0.2;

  late List<Sample> _samples;
  late List<Sample> _train;
  late List<Sample> _test;
  late Set<int> _testIds;
  late TreeNode _tree;
  late double _trainAccuracy;
  late double _testAccuracy;
  late List<Map<String, dynamic>> _depthResults;

  @override
  void initState() {
    super.initState();
    _regenerateModel();
  }

  void _regenerateModel() {
    _samples = DatasetGenerator.createTwoMoons(_noise, 431);
    final split = DatasetGenerator.splitDataset(_samples);
    _train = split['train']!;
    _test = split['test']!;
    _testIds = _test.map((s) => s.id).toSet();

    _tree = DecisionTreeClassifier.train(
      _train,
      _maxDepth,
      _minSamplesLeaf,
      _criterion,
    );
    _trainAccuracy = DecisionTreeClassifier.accuracy(_tree, _train);
    _testAccuracy = DecisionTreeClassifier.accuracy(_tree, _test);

    _depthResults = List.generate(8, (i) {
      final depth = i + 1;
      final depthTree = DecisionTreeClassifier.train(
        _train,
        depth,
        _minSamplesLeaf,
        _criterion,
      );
      return {
        'depth': depth,
        'train': DecisionTreeClassifier.accuracy(depthTree, _train),
        'test': DecisionTreeClassifier.accuracy(depthTree, _test),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final nodeCount = DecisionTreeClassifier.countNodes(_tree);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildControls(),
        const SizedBox(height: 16),
        _buildMetrics(nodeCount),
        const SizedBox(height: 16),
        _buildDecisionBoundary(),
        const SizedBox(height: 16),
        _buildAccuracyChart(),
        const SizedBox(height: 16),
        _buildTreeVisualization(),
        const SizedBox(height: 16),
        _buildLearningNote(),
      ],
    );
  }

  Widget _buildHeader() {
    return Card(
      color: const Color(0xFF3d7191),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MACHINE LEARNING Â· ML-1',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Decision Tree Visualization\nand Overfitting',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Train a decision tree on a reproducible two-moons dataset\nand see how model complexity affects predictions on unseen data.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Beginner Â· Runs in browser',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Model controls',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Every adjustment retrains the model and refreshes the plots.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Text(
                  '160 generated samples Â· 75/25 split',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSlider(
              label: 'Maximum tree depth',
              value: _maxDepth.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              onChanged: (val) {
                setState(() {
                  _maxDepth = val.toInt();
                  _regenerateModel();
                });
              },
              description: 'Shallow trees are simpler; deeper trees can fit finer patterns.',
            ),
            const SizedBox(height: 16),
            _buildSlider(
              label: 'Minimum samples per leaf',
              value: _minSamplesLeaf.toDouble(),
              min: 1,
              max: 12,
              divisions: 11,
              onChanged: (val) {
                setState(() {
                  _minSamplesLeaf = val.toInt();
                  _regenerateModel();
                });
              },
              description: 'Each terminal region must contain at least this many training samples.',
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Splitting criterion',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<Criterion>(
                  value: _criterion,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: Criterion.gini,
                      child: Text('Gini impurity'),
                    ),
                    DropdownMenuItem(
                      value: Criterion.entropy,
                      child: Text('Entropy'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _criterion = val;
                        _regenerateModel();
                      });
                    }
                  },
                ),
                const SizedBox(height: 4),
                const Text(
                  'Both criteria choose the feature and threshold that most reduce class impurity.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSlider(
              label: 'Dataset noise',
              value: _noise,
              min: 0,
              max: 0.45,
              divisions: 9,
              onChanged: (val) {
                setState(() {
                  _noise = val;
                  _regenerateModel();
                });
              },
              description: 'More noise makes the two classes overlap and adds harder examples.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Function(double) onChanged,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              value % 1 == 0
                  ? value.toInt().toString()
                  : value.toStringAsFixed(2),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
        Text(
          description,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildMetrics(int nodeCount) {
    return Row(
      children: [
        Expanded(
          child: Card(
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Training accuracy',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(_trainAccuracy * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_train.length} samples used to fit the tree',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Card(
            color: Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Test accuracy',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(_testAccuracy * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_test.length} held-out samples, not used for fitting',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Card(
            color: Colors.purple[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Tree size', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    '$nodeCount nodes',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Maximum depth $_maxDepth Â· ${_criterion == Criterion.gini ? "Gini" : "Entropy"}',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecisionBoundary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Decision boundary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Background color shows each region predicted by the trained tree.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '2 features',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.4,
              child: CustomPaint(
                painter: _DecisionBoundaryPainter(
                  tree: _tree,
                  samples: _samples,
                  testIds: _testIds,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem(const Color(0xFF3d7191), 'Class 0'),
                _buildLegendItem(const Color(0xFFa24d64), 'Class 1'),
                _buildLegendItem(
                  Colors.grey,
                  'Training sample',
                  isFilled: true,
                ),
                _buildLegendItem(Colors.grey, 'Test sample', isFilled: false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, {bool isFilled = true}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: isFilled ? color : Colors.white,
            border: Border.all(color: color, width: 2),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAccuracyChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Accuracy versus tree depth',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Each depth is trained on the same training samples\nand checked on the same held-out test set.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Selected depth: $_maxDepth',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: true,
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Maximum tree depth'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value >= 1 && value <= 8) {
                            return Text(value.toInt().toString());
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('Accuracy'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) {
                          return Text('${(value * 100).toInt()}%');
                        },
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
                  minX: 1,
                  maxX: 8,
                  minY: 0,
                  maxY: 1,
                  lineBarsData: [
                    LineChartBarData(
                      spots: _depthResults
                          .map(
                            (r) => FlSpot(
                              r['depth'].toDouble(),
                              r['train'] as double,
                            ),
                          )
                          .toList(),
                      isCurved: false,
                      color: const Color(0xFF3d7191),
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                    LineChartBarData(
                      spots: _depthResults
                          .map(
                            (r) => FlSpot(
                              r['depth'].toDouble(),
                              r['test'] as double,
                            ),
                          )
                          .toList(),
                      isCurved: false,
                      color: const Color(0xFFa24d64),
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                  extraLinesData: ExtraLinesData(
                    verticalLines: [
                      VerticalLine(
                        x: _maxDepth.toDouble(),
                        color: Colors.amber,
                        strokeWidth: 2,
                        dashArray: [5, 5],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildLegendItem(const Color(0xFF3d7191), 'Training accuracy'),
                const SizedBox(width: 16),
                _buildLegendItem(const Color(0xFFa24d64), 'Test accuracy'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'A widening gap is a clue that the tree is fitting training details that do not generalize. More depth does not guarantee better test accuracy.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreeVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trained decision tree',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Each split tests one feature; leaves predict a class.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${DecisionTreeClassifier.countNodes(_tree)} nodes',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: max(
                  400,
                  DecisionTreeClassifier.countLeaves(_tree) * 120.0,
                ),
                height: (DecisionTreeClassifier.getTreeDepth(_tree) + 1) * 90.0,
                child: CustomPaint(painter: _TreePainter(tree: _tree)),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem(Colors.grey[400]!, 'Split rule'),
                _buildLegendItem(const Color(0xFFe8f0f5), 'Class 0 leaf'),
                _buildLegendItem(const Color(0xFFf4e7eb), 'Class 1 leaf'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningNote() {
    return Card(
      color: Colors.indigo[50],
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What to observe',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Increase the depth and compare both accuracy lines. A complex tree can keep improving its fit to the training set while test accuracy levels off or falls: that is overfitting. Increasing the minimum leaf size or reducing dataset noise can change the shape of the boundary and the size of the trainâ€“test gap.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecisionBoundaryPainter extends CustomPainter {
  final TreeNode tree;
  final List<Sample> samples;
  final Set<int> testIds;

  static const xMin = -2.5;
  static const xMax = 3.5;
  static const yMin = -2.0;
  static const yMax = 2.5;

  _DecisionBoundaryPainter({
    required this.tree,
    required this.samples,
    required this.testIds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    double toX(double x) => padding + ((x - xMin) / (xMax - xMin)) * plotWidth;
    double toY(double y) => padding + ((yMax - y) / (yMax - yMin)) * plotHeight;

    // Draw background grid
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    for (var i = -2; i <= 3; i++) {
      canvas.drawLine(
        Offset(toX(i.toDouble()), padding),
        Offset(toX(i.toDouble()), size.height - padding),
        gridPaint,
      );
    }

    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(
        Offset(padding, toY(i.toDouble())),
        Offset(size.width - padding, toY(i.toDouble())),
        gridPaint,
      );
    }

    // Draw decision boundary cells
    const cellsX = 48;
    const cellsY = 36;

    for (var row = 0; row < cellsY; row++) {
      for (var col = 0; col < cellsX; col++) {
        final x = xMin + ((col + 0.5) / cellsX) * (xMax - xMin);
        final y = yMax - ((row + 0.5) / cellsY) * (yMax - yMin);
        final predicted = DecisionTreeClassifier.predict(tree, x, y);

        final paint = Paint()
          ..color = predicted == 0
              ? const Color(0xFFe8f0f5)
              : const Color(0xFFf4e7eb);

        canvas.drawRect(
          Rect.fromLTWH(
            toX(xMin + (col / cellsX) * (xMax - xMin)),
            toY(yMax - (row / cellsY) * (yMax - yMin)),
            plotWidth / cellsX,
            plotHeight / cellsY,
          ),
          paint,
        );
      }
    }

    // Draw samples
    for (final sample in samples) {
      final isTest = testIds.contains(sample.id);
      final color = sample.label == 0
          ? const Color(0xFF3d7191)
          : const Color(0xFFa24d64);

      final paint = Paint()..color = color;

      if (isTest) {
        // Test sample: hollow circle
        canvas.drawCircle(
          Offset(toX(sample.x), toY(sample.y)),
          5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset(toX(sample.x), toY(sample.y)),
          5,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      } else {
        // Training sample: filled circle
        canvas.drawCircle(Offset(toX(sample.x), toY(sample.y)), 3.5, paint);
      }
    }

    // Draw axis labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = -2; i <= 3; i++) {
      textPainter.text = TextSpan(
        text: i.toString(),
        style: const TextStyle(color: Colors.black, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          toX(i.toDouble()) - textPainter.width / 2,
          size.height - padding + 10,
        ),
      );
    }

    for (var i = -2; i <= 2; i++) {
      textPainter.text = TextSpan(
        text: i.toString(),
        style: const TextStyle(color: Colors.black, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(padding - textPainter.width - 8, toY(i.toDouble()) - 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _TreePainter extends CustomPainter {
  final TreeNode tree;

  _TreePainter({required this.tree});

  @override
  void paint(Canvas canvas, Size size) {
    final leafCount = DecisionTreeClassifier.countLeaves(tree);
    final width = size.width;
    final verticalSpacing = 90.0;

    var leafIndex = 0;

    double visit(TreeNode node, double parentX, double parentY, String id) {
      final y = 40 + node.depth * verticalSpacing;

      if (node.isLeaf) {
        final x = leafCount == 1
            ? width / 2
            : 60 + leafIndex * (width - 120) / (leafCount - 1);
        leafIndex++;

        // Draw connection from parent
        if (parentY >= 0) {
          canvas.drawLine(
            Offset(parentX, parentY + 26),
            Offset(x, y - 26),
            Paint()
              ..color = Colors.grey[400]!
              ..strokeWidth = 2,
          );
        }

        // Draw leaf node
        final color = node.predictedClass == 0
            ? const Color(0xFFe8f0f5)
            : const Color(0xFFf4e7eb);

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 100, height: 50),
            const Radius.circular(8),
          ),
          Paint()..color = color,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 100, height: 50),
            const Radius.circular(8),
          ),
          Paint()
            ..color = Colors.grey[600]!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );

        final textPainter = TextPainter(textDirection: TextDirection.ltr);
        textPainter.text = TextSpan(
          text: 'Class ${node.predictedClass}',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - 10));

        textPainter.text = TextSpan(
          text: 'n = ${node.sampleCount}',
          style: const TextStyle(color: Colors.black54, fontSize: 11),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, y + 5));

        return x;
      }

      // Visit children first to get their positions
      final leftX = visit(node.left!, parentX, y, '$id-l');
      final rightX = visit(node.right!, parentX, y, '$id-r');
      final currentX = (leftX + rightX) / 2;

      // Draw split node
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(currentX, y), width: 100, height: 50),
          const Radius.circular(8),
        ),
        Paint()..color = Colors.grey[200]!,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(currentX, y), width: 100, height: 50),
          const Radius.circular(8),
        ),
        Paint()
          ..color = Colors.grey[600]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text:
            'x${node.feature == 0 ? "1" : "2"} â‰¤ ${node.threshold!.toStringAsFixed(2)}',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(currentX - textPainter.width / 2, y - 10),
      );

      textPainter.text = TextSpan(
        text: 'n = ${node.sampleCount}',
        style: const TextStyle(color: Colors.black54, fontSize: 10),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(currentX - textPainter.width / 2, y + 5),
      );

      // Draw connections
      if (parentY >= 0) {
        canvas.drawLine(
          Offset(parentX, parentY + 26),
          Offset(currentX, y - 26),
          Paint()
            ..color = Colors.grey[400]!
            ..strokeWidth = 2,
        );
      }

      canvas.drawLine(
        Offset(currentX, y + 26),
        Offset(leftX, y + verticalSpacing - 26),
        Paint()
          ..color = Colors.grey[400]!
          ..strokeWidth = 2,
      );

      canvas.drawLine(
        Offset(currentX, y + 26),
        Offset(rightX, y + verticalSpacing - 26),
        Paint()
          ..color = Colors.grey[400]!
          ..strokeWidth = 2,
      );

      return currentX;
    }

    visit(tree, -1, -1, 'root');
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
