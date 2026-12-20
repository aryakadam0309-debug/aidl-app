import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-5: Bayesian Inference with Beta Distributions
///
/// Interactive Bayesian updating using conjugate Beta-Binomial model for
/// coin flip inference. Demonstrates prior-data trade-off and credible intervals.
class St5Sim extends StatefulWidget {
  const St5Sim({super.key});

  @override
  State<St5Sim> createState() => _St5SimState();
}

class _St5SimState extends State<St5Sim> {
  // Prior parameters
  double _alpha = 1.0;
  double _beta = 1.0;

  // Observed data
  int _heads = 0;
  int _tails = 0;

  // Posterior parameters (alpha + heads, beta + tails)
  double get _posteriorAlpha => _alpha + _heads;
  double get _posteriorBeta => _beta + _tails;

  // Statistics
  double get _priorMean => _alpha / (_alpha + _beta);
  double get _posteriorMean =>
      _posteriorAlpha / (_posteriorAlpha + _posteriorBeta);
  double get _posteriorMode => (_posteriorAlpha > 1 && _posteriorBeta > 1)
      ? (_posteriorAlpha - 1) / (_posteriorAlpha + _posteriorBeta - 2)
      : double.nan;

  int get _totalObservations => _heads + _tails;
  double get _priorWeight =>
      (_alpha + _beta) / (_alpha + _beta + _totalObservations);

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
              _buildPriorSection(),
              const SizedBox(height: 24),
              _buildDataSection(),
              const SizedBox(height: 24),
              _buildVisualization(),
              const SizedBox(height: 24),
              _buildStatistics(),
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
        color: const Color(0xFF42A5F5).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPERIMENT ST-5 Â· BAYESIAN STATISTICS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1565C0),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayesian Coin-Flip Inference',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Update beliefs about coin bias using Beta-Binomial conjugate model. See how prior and data combine to form the posterior.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PRIOR BELIEF: Beta(Î±, Î²)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),

        // Preset buttons
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildPresetButton('Flat (1, 1)', () => _applyPreset(1, 1)),
            _buildPresetButton('Weak (2, 2)', () => _applyPreset(2, 2)),
            _buildPresetButton(
              'Strong Fair (20, 20)',
              () => _applyPreset(20, 20),
            ),
            _buildPresetButton('Biased (10, 5)', () => _applyPreset(10, 5)),
          ],
        ),
        const SizedBox(height: 16),

        // Alpha slider
        Row(
          children: [
            const Text(
              'Î± (heads):',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Slider(
                value: _alpha,
                min: 0.5,
                max: 50,
                divisions: 99,
                label: _alpha.toStringAsFixed(1),
                onChanged: (value) => setState(() => _alpha = value),
              ),
            ),
            SizedBox(
              width: 50,
              child: Text(
                _alpha.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),

        // Beta slider
        Row(
          children: [
            const Text(
              'Î² (tails):',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Slider(
                value: _beta,
                min: 0.5,
                max: 50,
                divisions: 99,
                label: _beta.toStringAsFixed(1),
                onChanged: (value) => setState(() => _beta = value),
              ),
            ),
            SizedBox(
              width: 50,
              child: Text(
                _beta.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Prior mean: ${_priorMean.toStringAsFixed(3)} '
            '(strength: ${(_alpha + _beta).toStringAsFixed(1)} pseudo-observations)',
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OBSERVED DATA',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.blue,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Heads: $_heads',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _heads > 0
                              ? () => setState(() => _heads--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _heads++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cancel, color: Colors.orange, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'Tails: $_tails',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _tails > 0
                              ? () => setState(() => _tails--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _tails++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Quick add buttons
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _heads++),
              child: const Text('Flip: Heads'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _tails++),
              child: const Text('Flip: Tails'),
            ),
            OutlinedButton(
              onPressed: () => setState(() {
                _heads = 0;
                _tails = 0;
              }),
              child: const Text('Reset Data'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVisualization() {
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
            'DISTRIBUTION CURVES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 300,
            child: CustomPaint(
              painter: _BetaDistributionPainter(
                _alpha,
                _beta,
                _posteriorAlpha,
                _posteriorBeta,
                _heads,
                _tails,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegend(Colors.purple, 'Prior'),
              _buildLegend(Colors.orange, 'Likelihood'),
              _buildLegend(Colors.green, 'Posterior'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'POSTERIOR STATISTICS',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildStatCard('Posterior Mean', _posteriorMean.toStringAsFixed(3)),
            _buildStatCard(
              'Posterior Mode',
              _posteriorMode.isNaN ? 'N/A' : _posteriorMode.toStringAsFixed(3),
            ),
            _buildStatCard(
              'Prior Weight',
              '${(_priorWeight * 100).toStringAsFixed(1)}%',
            ),
            _buildStatCard(
              'Data Weight',
              '${((1 - _priorWeight) * 100).toStringAsFixed(1)}%',
            ),
            _buildStatCard(
              'Total Evidence',
              '${(_posteriorAlpha + _posteriorBeta).toStringAsFixed(1)}',
            ),
            _buildStatCard('Sample Size', '$_totalObservations'),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '95% Credible Interval: ${_calculate95CI()}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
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
            'BAYESIAN INFERENCE THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Key Concepts',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayesian updating combines prior belief with observed data to form a posterior distribution. '
            'The Beta-Binomial model is conjugate: a Beta prior + Binomial likelihood = Beta posterior.',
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
                  'Formulas:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text('Prior: Beta(Î±, Î²)'),
                const Text('Likelihood: Binomial(h, t)'),
                const Text('Posterior: Beta(Î±+h, Î²+t)'),
                const SizedBox(height: 8),
                const Text(
                  'Posterior mean = (Î±+h) / (Î±+Î²+h+t)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 20, height: 3, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value) {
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
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _applyPreset(double alpha, double beta) {
    setState(() {
      _alpha = alpha;
      _beta = beta;
    });
  }

  String _calculate95CI() {
    // Approximate 95% credible interval using quantile function
    // For simplicity, using mean Â± 2*SE approximation
    final mean = _posteriorMean;
    final variance =
        (_posteriorAlpha * _posteriorBeta) /
        (math.pow(_posteriorAlpha + _posteriorBeta, 2) *
            (_posteriorAlpha + _posteriorBeta + 1));
    final se = math.sqrt(variance);
    final lower = (mean - 1.96 * se).clamp(0.0, 1.0);
    final upper = (mean + 1.96 * se).clamp(0.0, 1.0);
    return '[${lower.toStringAsFixed(3)}, ${upper.toStringAsFixed(3)}]';
  }
}

// Custom painter for Beta distributions
class _BetaDistributionPainter extends CustomPainter {
  final double priorAlpha;
  final double priorBeta;
  final double postAlpha;
  final double postBeta;
  final int heads;
  final int tails;

  _BetaDistributionPainter(
    this.priorAlpha,
    this.priorBeta,
    this.postAlpha,
    this.postBeta,
    this.heads,
    this.tails,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final steps = 200;

    // Draw prior
    _drawBetaCurve(canvas, size, priorAlpha, priorBeta, Colors.purple, steps);

    // Draw likelihood (normalized binomial)
    if (heads + tails > 0) {
      _drawLikelihood(canvas, size, heads, tails, Colors.orange, steps);
    }

    // Draw posterior
    _drawBetaCurve(canvas, size, postAlpha, postBeta, Colors.green, steps);

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      axisPaint,
    );
    canvas.drawLine(Offset(0, 0), Offset(0, size.height), axisPaint);
  }

  void _drawBetaCurve(
    Canvas canvas,
    Size size,
    double alpha,
    double beta,
    Color color,
    int steps,
  ) {
    final path = Path();
    bool first = true;
    double maxDensity = 0;

    // Find max density for normalization
    for (int i = 0; i <= steps; i++) {
      final p = i / steps;
      final density = _betaPDF(p, alpha, beta);
      if (density > maxDensity) maxDensity = density;
    }

    for (int i = 0; i <= steps; i++) {
      final p = i / steps;
      final density = _betaPDF(p, alpha, beta);
      final x = p * size.width;
      final y = size.height - (density / maxDensity) * size.height * 0.9;

      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawLikelihood(
    Canvas canvas,
    Size size,
    int h,
    int t,
    Color color,
    int steps,
  ) {
    final path = Path();
    bool first = true;
    double maxLikelihood = 0;

    // Find max likelihood
    for (int i = 0; i <= steps; i++) {
      final p = i / steps;
      final likelihood = math.pow(p, h) * math.pow(1 - p, t);
      if (likelihood > maxLikelihood) maxLikelihood = likelihood.toDouble();
    }

    for (int i = 0; i <= steps; i++) {
      final p = i / steps;
      final likelihood = math.pow(p, h) * math.pow(1 - p, t);
      final x = p * size.width;
      final y = size.height - (likelihood / maxLikelihood) * size.height * 0.9;

      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  double _betaPDF(double x, double alpha, double beta) {
    if (x <= 0 || x >= 1) return 0;
    return (math.pow(x, alpha - 1) * math.pow(1 - x, beta - 1)).toDouble();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
