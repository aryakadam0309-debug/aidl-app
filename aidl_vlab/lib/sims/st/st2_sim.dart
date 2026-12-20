import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-2: Sampling Distribution and Central Limit Theorem
///
/// Demonstrates the Central Limit Theorem by drawing random samples from various
/// population distributions and showing how sample means form a normal distribution.
class St2Sim extends StatefulWidget {
  const St2Sim({super.key});

  @override
  State<St2Sim> createState() => _St2SimState();
}

class _St2SimState extends State<St2Sim> {
  String _populationId = 'skewed';
  int _sampleSize = 30;
  List<double> _sampleMeans = [];
  List<double> _lastSampleData = [];
  bool _showNormalOverlay = true;
  bool _isAnimating = false;

  final _random = math.Random();

  // Population definitions
  final _populations = {
    'skewed': _Population(
      id: 'skewed',
      name: 'Skewed (Exponential)',
      description: 'Exponential with Î»=1: Î¼=1, Ïƒ=1, skewness=2.0',
      mean: 1.0,
      sd: 1.0,
      skewness: 2.0,
      generator: (rng) => -1.0 * math.log(1 - rng.nextDouble()),
    ),
    'uniform': _Population(
      id: 'uniform',
      name: 'Uniform',
      description: 'Uniform distribution: Î¼=0.5, Ïƒâ‰ˆ0.289',
      mean: 0.5,
      sd: 0.2887,
      skewness: 0.0,
      generator: (rng) => rng.nextDouble(),
    ),
    'bimodal': _Population(
      id: 'bimodal',
      name: 'Bimodal',
      description: 'Two peaks: Î¼=0.5, Ïƒâ‰ˆ0.35, negative skewness',
      mean: 0.5,
      sd: 0.35,
      skewness: -0.1,
      generator: (rng) {
        // Mix of two normals at 0.3 and 0.7
        final peak = rng.nextBool() ? 0.3 : 0.7;
        final noise = (rng.nextDouble() - 0.5) * 0.2;
        return (peak + noise).clamp(0.0, 1.0);
      },
    ),
  };

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final pop = _populations[_populationId]!;
    _sampleMeans = _drawMultipleSampleMeans(pop, _sampleSize, 500);
    _lastSampleData = _drawSingleSample(pop, _sampleSize);
  }

  List<double> _drawSingleSample(_Population pop, int n) {
    return List.generate(n, (_) => pop.generator(_random));
  }

  List<double> _drawMultipleSampleMeans(
    _Population pop,
    int sampleSize,
    int count,
  ) {
    final means = <double>[];
    for (int i = 0; i < count; i++) {
      final sample = _drawSingleSample(pop, sampleSize);
      final mean = sample.reduce((a, b) => a + b) / sample.length;
      means.add(mean);
    }
    return means;
  }

  void _handleDrawOne() {
    final pop = _populations[_populationId]!;
    setState(() {
      _lastSampleData = _drawSingleSample(pop, _sampleSize);
      final mean =
          _lastSampleData.reduce((a, b) => a + b) / _lastSampleData.length;
      _sampleMeans.add(mean);
    });
  }

  void _handleAddBatch(int count) {
    final pop = _populations[_populationId]!;
    setState(() {
      final batch = _drawMultipleSampleMeans(pop, _sampleSize, count);
      _sampleMeans.addAll(batch);
      _lastSampleData = _drawSingleSample(pop, _sampleSize);
    });
  }

  void _handleReset() {
    setState(() {
      _sampleMeans.clear();
      _lastSampleData.clear();
    });
  }

  void _toggleAnimation() {
    setState(() {
      _isAnimating = !_isAnimating;
    });
  }

  void _handlePopulationChange(String newPopId) {
    setState(() {
      _populationId = newPopId;
      _initializeData();
    });
  }

  void _handleSampleSizeChange(int newSize) {
    setState(() {
      _sampleSize = newSize;
      _initializeData();
    });
  }

  void _applyPreset(String presetId) {
    final presets = {
      'small_skewed': (_Preset('skewed', 2, 500)),
      'moderate': (_Preset('skewed', 30, 500)),
      'large': (_Preset('skewed', 120, 500)),
      'uniform': (_Preset('uniform', 30, 500)),
    };

    final preset = presets[presetId];
    if (preset != null) {
      setState(() {
        _populationId = preset.populationId;
        _sampleSize = preset.sampleSize;
        _initializeData();
      });
    }
  }

  _SummaryStats _computeStats() {
    if (_sampleMeans.isEmpty) {
      return _SummaryStats(0, 0, 0, 0);
    }

    final mean = _sampleMeans.reduce((a, b) => a + b) / _sampleMeans.length;

    if (_sampleMeans.length < 2) {
      return _SummaryStats(_sampleMeans.length, mean, 0, 0);
    }

    final variance =
        _sampleMeans.map((x) => math.pow(x - mean, 2)).reduce((a, b) => a + b) /
        (_sampleMeans.length - 1);
    final sd = math.sqrt(variance);

    // Simple skewness calculation
    final m3 =
        _sampleMeans.map((x) => math.pow(x - mean, 3)).reduce((a, b) => a + b) /
        _sampleMeans.length;
    final skewness = m3 / math.pow(sd, 3);

    return _SummaryStats(_sampleMeans.length, mean, sd, skewness);
  }

  @override
  Widget build(BuildContext context) {
    final pop = _populations[_populationId]!;
    final theoreticalSE = pop.sd / math.sqrt(_sampleSize);
    final theoreticalSkew = pop.skewness / math.sqrt(_sampleSize);
    final stats = _computeStats();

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
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXPERIMENT ST-2 Â· STATISTICAL MODELS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1565C0),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sampling Distribution and Central Limit Theorem',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore how sample averages transform any wild population distribution into an elegant, predictable bell curve with spread Ïƒ / âˆšn.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Preset Scenarios
              const Text(
                'GUIDED SCENARIOS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildPillButton(
                    'Small Sample (n=2)',
                    () => _applyPreset('small_skewed'),
                  ),
                  _buildPillButton(
                    'Moderate Sample (n=30)',
                    () => _applyPreset('moderate'),
                  ),
                  _buildPillButton(
                    'Large Sample (n=120)',
                    () => _applyPreset('large'),
                  ),
                  _buildPillButton(
                    'Uniform Baseline',
                    () => _applyPreset('uniform'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Population Selection
              const Text(
                '1. UNDERLYING POPULATION DISTRIBUTION',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _populationId,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: _populations.values.map((p) {
                    return DropdownMenuItem(value: p.id, child: Text(p.name));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) _handlePopulationChange(value);
                  },
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pop.description,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 20),

              // Sample Size Selection
              Text(
                '2. SAMPLE SIZE (n per subgroup): $_sampleSize',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [2, 5, 10, 25, 30, 50, 100, 120].map((size) {
                  return ChoiceChip(
                    label: Text('n = $size'),
                    selected: _sampleSize == size,
                    onSelected: (_) => _handleSampleSizeChange(size),
                  );
                }).toList(),
              ),
              const SizedBox(height: 4),
              Text(
                'Theoretical SE = Ïƒ / âˆšn = ${pop.sd.toStringAsFixed(3)} / âˆš$_sampleSize = ${theoreticalSE.toStringAsFixed(4)}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: _handleDrawOne,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Draw 1 Sample'),
                  ),
                  OutlinedButton(
                    onPressed: () => _handleAddBatch(100),
                    child: const Text('+100 Samples'),
                  ),
                  OutlinedButton(
                    onPressed: () => _handleAddBatch(1000),
                    child: const Text('+1,000 Samples'),
                  ),
                  OutlinedButton(
                    onPressed: _toggleAnimation,
                    child: Text(
                      _isAnimating ? 'â¸ Pause Stream' : 'â–¶ Stream Samples',
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _handleReset,
                    child: const Text('Reset Data'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                title: const Text('Show Theoretical N(Î¼, Ïƒ/âˆšn) Curve'),
                value: _showNormalOverlay,
                onChanged: (value) {
                  setState(() => _showNormalOverlay = value ?? true);
                },
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),

              // Metrics Grid
              const Text(
                'LIVE STATISTICS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              _buildMetricsGrid(pop, stats, theoreticalSE, theoreticalSkew),
              const SizedBox(height: 24),

              // Visualizations
              _buildPopulationPlot(pop),
              const SizedBox(height: 16),
              _buildSamplingDistributionPlot(pop, stats, theoreticalSE),
              const SizedBox(height: 24),

              // Theory Section
              _buildTheorySection(pop, theoreticalSE),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildMetricsGrid(
    _Population pop,
    _SummaryStats stats,
    double theoreticalSE,
    double theoreticalSkew,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildMetricCard(
          'Population Mean (Î¼)',
          pop.mean.toStringAsFixed(3),
          'True process mean',
        ),
        _buildMetricCard(
          'Empirical Mean (XÌ„Ì„)',
          stats.count > 0 ? stats.mean.toStringAsFixed(3) : 'â€”',
          'Average of ${stats.count} sample means',
        ),
        _buildMetricCard(
          'Theoretical SE (Ïƒ/âˆšn)',
          theoreticalSE.toStringAsFixed(4),
          'Expected spread of averages',
        ),
        _buildMetricCard(
          'Empirical SE (sâ‚“Ì„)',
          stats.count > 1 ? stats.sd.toStringAsFixed(4) : 'â€”',
          'Measured spread across draws',
        ),
        _buildMetricCard(
          'Skewness Reduction',
          stats.skewness.toStringAsFixed(2),
          'Pop: ${pop.skewness.toStringAsFixed(1)} â†’ Predicted: ${theoreticalSkew.toStringAsFixed(2)}',
        ),
        _buildMetricCard(
          'Sample Count',
          stats.count.toString(),
          'Total samples collected',
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: Colors.black45),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPopulationPlot(_Population pop) {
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
            'POPULATION DISTRIBUTION',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 200,
            child: CustomPaint(
              painter: _PopulationPlotPainter(pop, _lastSampleData),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Shows the underlying ${pop.name.toLowerCase()} population with last sample highlighted',
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildSamplingDistributionPlot(
    _Population pop,
    _SummaryStats stats,
    double theoreticalSE,
  ) {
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
            'SAMPLING DISTRIBUTION OF MEANS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 250,
            child: CustomPaint(
              painter: _SamplingPlotPainter(
                _sampleMeans,
                pop.mean,
                theoreticalSE,
                _showNormalOverlay,
                stats,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Distribution of ${_sampleMeans.length} sample means. Notice the emergence of normality!',
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildTheorySection(_Population pop, double theoreticalSE) {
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
            'THEORY & MATHEMATICAL FOUNDATIONS',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Central Limit Theorem',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'The CLT states that the sampling distribution of the mean approaches a normal distribution as the sample size increases, regardless of the population\'s distribution shape.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Key Formulas:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text('E[XÌ„] = Î¼ = ${pop.mean.toStringAsFixed(2)}'),
                const SizedBox(height: 4),
                Text(
                  'SE = Ïƒ / âˆšn = ${pop.sd.toStringAsFixed(3)} / âˆš$_sampleSize = ${theoreticalSE.toStringAsFixed(4)}',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Important: To halve the standard error, you need 4Ã— more data.',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Supporting classes
class _Population {
  final String id;
  final String name;
  final String description;
  final double mean;
  final double sd;
  final double skewness;
  final double Function(math.Random) generator;

  _Population({
    required this.id,
    required this.name,
    required this.description,
    required this.mean,
    required this.sd,
    required this.skewness,
    required this.generator,
  });
}

class _Preset {
  final String populationId;
  final int sampleSize;
  final int samplesToAdd;

  _Preset(this.populationId, this.sampleSize, this.samplesToAdd);
}

class _SummaryStats {
  final int count;
  final double mean;
  final double sd;
  final double skewness;

  _SummaryStats(this.count, this.mean, this.sd, this.skewness);
}

// Custom painters for visualizations
class _PopulationPlotPainter extends CustomPainter {
  final _Population pop;
  final List<double> lastSample;

  _PopulationPlotPainter(this.pop, this.lastSample);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1565C0).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Simple histogram representation
    final bins = 40;
    final random = math.Random(42); // Fixed seed for consistent display
    final sampleData = List.generate(1000, (_) => pop.generator(random));

    final minVal = sampleData.reduce(math.min);
    final maxVal = sampleData.reduce(math.max);
    final binWidth = (maxVal - minVal) / bins;

    final histogram = List<int>.filled(bins, 0);
    for (var value in sampleData) {
      final binIndex = ((value - minVal) / binWidth).floor().clamp(0, bins - 1);
      histogram[binIndex]++;
    }

    final maxCount = histogram.reduce(math.max).toDouble();
    final barWidth = size.width / bins;

    for (int i = 0; i < bins; i++) {
      final barHeight = (histogram[i] / maxCount) * size.height * 0.9;
      final rect = Rect.fromLTWH(
        i * barWidth,
        size.height - barHeight,
        barWidth - 1,
        barHeight,
      );
      canvas.drawRect(rect, paint);
    }

    // Draw mean line
    final meanX = ((pop.mean - minVal) / (maxVal - minVal)) * size.width;
    canvas.drawLine(
      Offset(meanX, 0),
      Offset(meanX, size.height),
      linePaint..color = Colors.red,
    );

    // Highlight last sample points if available
    if (lastSample.isNotEmpty) {
      final highlightPaint = Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.fill;

      for (var value in lastSample.take(20)) {
        // Show up to 20 points
        final x = ((value - minVal) / (maxVal - minVal)) * size.width;
        canvas.drawCircle(Offset(x, size.height - 10), 3, highlightPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _SamplingPlotPainter extends CustomPainter {
  final List<double> sampleMeans;
  final double popMean;
  final double theoreticalSE;
  final bool showNormalOverlay;
  final _SummaryStats stats;

  _SamplingPlotPainter(
    this.sampleMeans,
    this.popMean,
    this.theoreticalSE,
    this.showNormalOverlay,
    this.stats,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (sampleMeans.isEmpty) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'Draw samples to see the distribution',
          style: TextStyle(color: Colors.black45, fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          size.width / 2 - textPainter.width / 2,
          size.height / 2 - textPainter.height / 2,
        ),
      );
      return;
    }

    final paint = Paint()
      ..color = const Color(0xFF42A5F5).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Build histogram
    final bins = 30;
    final double minVal = sampleMeans.reduce((a, b) => a < b ? a : b);
    final double maxVal = sampleMeans.reduce((a, b) => a > b ? a : b);
    final range = maxVal - minVal;
    final binWidth = range / bins;

    final histogram = List<int>.filled(bins, 0);
    for (var value in sampleMeans) {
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

    for (int i = 0; i < bins; i++) {
      final double barHeight = maxCount > 0
          ? (histogram[i] / maxCount) * size.height * 0.85
          : 0.0;
      final rect = Rect.fromLTWH(
        i * barWidth,
        size.height - barHeight,
        barWidth - 1,
        barHeight,
      );
      canvas.drawRect(rect, paint);
    }

    // Draw theoretical normal overlay if enabled
    if (showNormalOverlay && range > 0) {
      final normalPaint = Paint()
        ..color = Colors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final path = Path();
      bool first = true;

      for (double x = minVal; x <= maxVal; x += range / 100) {
        final z = (x - popMean) / theoreticalSE;
        final density =
            math.exp(-0.5 * z * z) / (theoreticalSE * math.sqrt(2 * math.pi));
        final normalizedDensity =
            density / (1 / (theoreticalSE * math.sqrt(2 * math.pi)));

        final px = ((x - minVal) / range) * size.width;
        final py = size.height - (normalizedDensity * size.height * 0.85);

        if (first) {
          path.moveTo(px, py);
          first = false;
        } else {
          path.lineTo(px, py);
        }
      }

      canvas.drawPath(path, normalPaint);
    }

    // Draw mean line
    if (range > 0) {
      final meanX = ((stats.mean - minVal) / range) * size.width;
      canvas.drawLine(
        Offset(meanX, 0),
        Offset(meanX, size.height),
        Paint()
          ..color = Colors.green
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
