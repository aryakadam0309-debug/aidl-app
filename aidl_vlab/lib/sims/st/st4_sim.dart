import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-4: Bootstrap and Permutation Testing
///
/// Demonstrates resampling methods for statistical inference without
/// parametric assumptions. Includes bootstrap confidence intervals and
/// permutation hypothesis tests.
class St4Sim extends StatefulWidget {
  const St4Sim({super.key});

  @override
  State<St4Sim> createState() => _St4SimState();
}

class _St4SimState extends State<St4Sim> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Data presets
  String _selectedDataset = 'worked';
  List<double> _groupA = [12, 15, 14, 10, 13];
  List<double> _groupB = [16, 18, 15, 17, 19];

  // Resampling settings
  String _statistic = 'mean'; // 'mean', 'median', 'trimmed'
  int _resampleCount = 1000;

  // Bootstrap results
  List<double> _bootstrapStats = [];
  double? _bootstrapCI_lower;
  double? _bootstrapCI_upper;
  bool _isBootstrapping = false;

  // Permutation test results
  List<double> _permutationStats = [];
  double? _observedDiff;
  double? _pValue;
  bool _isPermuting = false;

  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _calculateObservedDiff();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadDataset(String id) {
    setState(() {
      _selectedDataset = id;
      switch (id) {
        case 'worked':
          _groupA = [12, 15, 14, 10, 13];
          _groupB = [16, 18, 15, 17, 19];
          break;
        case 'clinical':
          _groupA = [22, 25, 23, 20, 24, 26, 21, 23];
          _groupB = [28, 30, 29, 27, 31, 28, 30, 29];
          break;
        case 'skewed':
          _groupA = [5, 8, 12, 45, 7, 9, 11, 6];
          _groupB = [15, 18, 22, 90, 16, 20, 19, 17];
          break;
      }
      _calculateObservedDiff();
      _bootstrapStats.clear();
      _permutationStats.clear();
      _bootstrapCI_lower = null;
      _bootstrapCI_upper = null;
      _pValue = null;
    });
  }

  void _calculateObservedDiff() {
    _observedDiff = _calculateStatistic(_groupB) - _calculateStatistic(_groupA);
  }

  double _calculateStatistic(List<double> data) {
    switch (_statistic) {
      case 'median':
        final sorted = List<double>.from(data)..sort();
        final mid = sorted.length ~/ 2;
        return sorted.length.isOdd
            ? sorted[mid]
            : (sorted[mid - 1] + sorted[mid]) / 2;
      case 'trimmed':
        // 20% trimmed mean
        final sorted = List<double>.from(data)..sort();
        final trim = (sorted.length * 0.2).floor();
        final trimmed = sorted.sublist(trim, sorted.length - trim);
        return trimmed.reduce((a, b) => a + b) / trimmed.length;
      default: // mean
        return data.reduce((a, b) => a + b) / data.length;
    }
  }

  Future<void> _runBootstrap() async {
    setState(() {
      _isBootstrapping = true;
      _bootstrapStats.clear();
    });

    final allData = [..._groupA, ..._groupB];

    for (int i = 0; i < _resampleCount; i++) {
      // Resample with replacement
      final resampleA = List.generate(
        _groupA.length,
        (_) => _groupA[_random.nextInt(_groupA.length)],
      );
      final resampleB = List.generate(
        _groupB.length,
        (_) => _groupB[_random.nextInt(_groupB.length)],
      );

      final diff =
          _calculateStatistic(resampleB) - _calculateStatistic(resampleA);
      _bootstrapStats.add(diff);

      if (i % 100 == 0) {
        setState(() {});
        await Future.delayed(const Duration(milliseconds: 10));
      }
    }

    // Calculate 95% confidence interval
    final sorted = List<double>.from(_bootstrapStats)..sort();
    final lowerIdx = (_resampleCount * 0.025).floor();
    final upperIdx = (_resampleCount * 0.975).floor();

    setState(() {
      _bootstrapCI_lower = sorted[lowerIdx];
      _bootstrapCI_upper = sorted[upperIdx];
      _isBootstrapping = false;
    });
  }

  Future<void> _runPermutationTest() async {
    setState(() {
      _isPermuting = true;
      _permutationStats.clear();
    });

    final combined = [..._groupA, ..._groupB];
    final nA = _groupA.length;

    for (int i = 0; i < _resampleCount; i++) {
      // Shuffle combined data
      final shuffled = List<double>.from(combined)..shuffle(_random);

      // Split back
      final permA = shuffled.sublist(0, nA);
      final permB = shuffled.sublist(nA);

      final diff = _calculateStatistic(permB) - _calculateStatistic(permA);
      _permutationStats.add(diff);

      if (i % 100 == 0) {
        setState(() {});
        await Future.delayed(const Duration(milliseconds: 10));
      }
    }

    // Calculate p-value (two-tailed)
    final extremeCount = _permutationStats
        .where((d) => d.abs() >= _observedDiff!.abs())
        .length;

    setState(() {
      _pValue = (extremeCount + 1) / (_resampleCount + 1);
      _isPermuting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildCommonControls(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildBootstrapTab(), _buildPermutationTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommonControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF42A5F5).withOpacity(0.1),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RESAMPLING METHODS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          // Dataset selection
          const Text(
            'Dataset:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildDatasetChip('worked', 'Worked Example'),
              _buildDatasetChip('clinical', 'Clinical Recovery'),
              _buildDatasetChip('skewed', 'Skewed Web Latency'),
            ],
          ),
          const SizedBox(height: 12),

          // Data display
          Row(
            children: [
              Expanded(
                child: _buildDataColumn(
                  'Group A',
                  _groupA,
                  Colors.blue.shade50,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDataColumn(
                  'Group B',
                  _groupB,
                  Colors.green.shade50,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Statistic selection
          Row(
            children: [
              const Text(
                'Statistic:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Mean'),
                selected: _statistic == 'mean',
                onSelected: (_) => setState(() {
                  _statistic = 'mean';
                  _calculateObservedDiff();
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Median'),
                selected: _statistic == 'median',
                onSelected: (_) => setState(() {
                  _statistic = 'median';
                  _calculateObservedDiff();
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('20% Trimmed'),
                selected: _statistic == 'trimmed',
                onSelected: (_) => setState(() {
                  _statistic = 'trimmed';
                  _calculateObservedDiff();
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Observed difference
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up, color: Colors.orange),
                const SizedBox(width: 12),
                Text(
                  'Observed Difference: ${_observedDiff?.toStringAsFixed(3) ?? "â€”"}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBootstrapTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bootstrap Confidence Interval',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Resample with replacement to estimate the sampling distribution and construct a confidence interval.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
          const SizedBox(height: 16),

          // Resample count
          Row(
            children: [
              const Text(
                'Resamples:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              ...[1000, 5000, 10000].map(
                (count) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$count'),
                    selected: _resampleCount == count,
                    onSelected: (_) => setState(() => _resampleCount = count),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Run button
          ElevatedButton.icon(
            onPressed: _isBootstrapping ? null : _runBootstrap,
            icon: _isBootstrapping
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(
              _isBootstrapping ? 'Bootstrapping...' : 'Run Bootstrap',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // Results
          if (_bootstrapStats.isNotEmpty) ...[
            Text(
              'Progress: ${_bootstrapStats.length} / $_resampleCount',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),

            if (_bootstrapCI_lower != null && _bootstrapCI_upper != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '95% Confidence Interval',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '[${_bootstrapCI_lower!.toStringAsFixed(3)}, ${_bootstrapCI_upper!.toStringAsFixed(3)}]',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'We are 95% confident the true difference lies in this interval.',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Visualization
            Container(
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(
                painter: _BootstrapDistributionPainter(
                  _bootstrapStats,
                  _observedDiff ?? 0,
                  _bootstrapCI_lower,
                  _bootstrapCI_upper,
                ),
                size: Size.infinite,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPermutationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Permutation Test',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Shuffle combined data to simulate the null hypothesis and calculate a p-value.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
          const SizedBox(height: 16),

          // Hypothesis
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hâ‚€: The two groups have identical distributions',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4),
                Text(
                  'Hâ‚: The groups differ in location',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Resample count
          Row(
            children: [
              const Text(
                'Permutations:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              ...[1000, 5000, 10000].map(
                (count) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$count'),
                    selected: _resampleCount == count,
                    onSelected: (_) => setState(() => _resampleCount = count),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Run button
          ElevatedButton.icon(
            onPressed: _isPermuting ? null : _runPermutationTest,
            icon: _isPermuting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.shuffle),
            label: Text(_isPermuting ? 'Permuting...' : 'Run Permutation Test'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // Results
          if (_permutationStats.isNotEmpty) ...[
            Text(
              'Progress: ${_permutationStats.length} / $_resampleCount',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),

            if (_pValue != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _pValue! < 0.05
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _pValue! < 0.05
                        ? Colors.red.shade300
                        : Colors.green.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'p-value (two-tailed)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pValue!.toStringAsFixed(4),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pValue! < 0.05
                          ? 'Reject Hâ‚€: Significant difference detected (Î± = 0.05)'
                          : 'Fail to reject Hâ‚€: No significant difference',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Visualization
            Container(
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(
                painter: _PermutationDistributionPainter(
                  _permutationStats,
                  _observedDiff ?? 0,
                ),
                size: Size.infinite,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatasetChip(String id, String label) {
    return FilterChip(
      label: Text(label),
      selected: _selectedDataset == id,
      onSelected: (_) => _loadDataset(id),
    );
  }

  Widget _buildDataColumn(String title, List<double> data, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: data.map((v) => Text(v.toStringAsFixed(1))).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            '${_statistic}: ${_calculateStatistic(data).toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painters
class _BootstrapDistributionPainter extends CustomPainter {
  final List<double> stats;
  final double observed;
  final double? ciLower;
  final double? ciUpper;

  _BootstrapDistributionPainter(
    this.stats,
    this.observed,
    this.ciLower,
    this.ciUpper,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    final double minVal = stats.reduce((a, b) => a < b ? a : b);
    final double maxVal = stats.reduce((a, b) => a > b ? a : b);
    final range = maxVal - minVal;

    // Build histogram
    final bins = 40;
    final binWidth = range / bins;
    final histogram = List<int>.filled(bins, 0);

    for (var value in stats) {
      if (binWidth > 0) {
        final binIndex = ((value - minVal) / binWidth).floor().clamp(
          0,
          bins - 1,
        );
        histogram[binIndex]++;
      }
    }

    final maxCount = histogram.reduce(math.max).toDouble();
    final barWidth = size.width / bins;

    // Draw bars
    for (int i = 0; i < bins; i++) {
      final double barHeight = maxCount > 0
          ? (histogram[i] / maxCount) * size.height * 0.85
          : 0.0;

      final x = i * barWidth;
      final binStart = minVal + i * binWidth;
      final binEnd = binStart + binWidth;

      // Check if bin is in CI
      final inCI =
          ciLower != null &&
          ciUpper != null &&
          binEnd >= ciLower! &&
          binStart <= ciUpper!;

      final paint = Paint()
        ..color = inCI
            ? const Color(0xFF4CAF50).withOpacity(0.5)
            : const Color(0xFF42A5F5).withOpacity(0.3);

      canvas.drawRect(
        Rect.fromLTWH(x, size.height - barHeight, barWidth - 1, barHeight),
        paint,
      );
    }

    // Draw observed line
    if (range > 0) {
      final observedX = ((observed - minVal) / range) * size.width;
      canvas.drawLine(
        Offset(observedX, 0),
        Offset(observedX, size.height),
        Paint()
          ..color = Colors.red
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _PermutationDistributionPainter extends CustomPainter {
  final List<double> stats;
  final double observed;

  _PermutationDistributionPainter(this.stats, this.observed);

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    final double minVal = stats.reduce((a, b) => a < b ? a : b);
    final double maxVal = stats.reduce((a, b) => a > b ? a : b);
    final range = maxVal - minVal;

    // Build histogram
    final bins = 40;
    final binWidth = range / bins;
    final histogram = List<int>.filled(bins, 0);

    for (var value in stats) {
      if (binWidth > 0) {
        final binIndex = ((value - minVal) / binWidth).floor().clamp(
          0,
          bins - 1,
        );
        histogram[binIndex]++;
      }
    }

    final maxCount = histogram.reduce(math.max).toDouble();
    final barWidth = size.width / bins;

    // Draw bars
    for (int i = 0; i < bins; i++) {
      final double barHeight = maxCount > 0
          ? (histogram[i] / maxCount) * size.height * 0.85
          : 0.0;

      final x = i * barWidth;
      final binCenter = minVal + (i + 0.5) * binWidth;

      // Check if extreme (beyond observed)
      final isExtreme = binCenter.abs() >= observed.abs();

      final paint = Paint()
        ..color = isExtreme
            ? Colors.red.withOpacity(0.5)
            : const Color(0xFF42A5F5).withOpacity(0.3);

      canvas.drawRect(
        Rect.fromLTWH(x, size.height - barHeight, barWidth - 1, barHeight),
        paint,
      );
    }

    // Draw observed lines
    if (range > 0) {
      final observedX = ((observed - minVal) / range) * size.width;
      final negObservedX = ((-observed - minVal) / range) * size.width;

      final linePaint = Paint()
        ..color = Colors.orange
        ..strokeWidth = 2;

      canvas.drawLine(
        Offset(observedX, 0),
        Offset(observedX, size.height),
        linePaint,
      );
      canvas.drawLine(
        Offset(negObservedX, 0),
        Offset(negObservedX, size.height),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
