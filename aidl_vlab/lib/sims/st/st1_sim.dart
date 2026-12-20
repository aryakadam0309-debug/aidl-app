import 'package:flutter/material.dart';

import '../../utils/statistics.dart';

/// ST-1: Probability Distributions Simulator
///
/// Interactive exploration of common probability distributions including
/// Normal, Binomial, Poisson, Exponential, and Uniform distributions.
class St1Sim extends StatefulWidget {
  const St1Sim({super.key});

  @override
  State<St1Sim> createState() => _St1SimState();
}

class _St1SimState extends State<St1Sim> {
  String _selectedDistribution = 'Normal';

  // Normal distribution parameters
  double _normalMean = 0.0;
  double _normalStdDev = 1.0;

  // Binomial parameters
  int _binomialN = 10;
  double _binomialP = 0.5;

  // Poisson parameters
  double _poissonLambda = 3.0;

  // Exponential parameters
  double _exponentialLambda = 1.0;

  // Uniform parameters
  double _uniformA = 0.0;
  double _uniformB = 1.0;

  final List<String> _distributions = [
    'Normal',
    'Binomial',
    'Poisson',
    'Exponential',
    'Uniform',
  ];

  @override
  Widget build(BuildContext context) {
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
                      'STATISTICS Â· ST-1',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1565C0),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Probability Distributions Simulator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore different probability distributions and understand their properties.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Distribution Selection
              const Text(
                'Select Distribution',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _distributions.map((dist) {
                  return ChoiceChip(
                    label: Text(dist),
                    selected: _selectedDistribution == dist,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedDistribution = dist);
                      }
                    },
                    selectedColor: const Color(0xFF1565C0),
                    labelStyle: TextStyle(
                      color: _selectedDistribution == dist
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Parameters
              const Text(
                'Parameters',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildParameterControls(),
              const SizedBox(height: 24),

              // Statistics
              _buildStatistics(),
              const SizedBox(height: 24),

              // Visualization
              const Text(
                'Distribution Plot',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: CustomPaint(
                  painter: _getDistributionPainter(),
                  size: const Size(double.infinity, 300),
                ),
              ),
              const SizedBox(height: 24),

              // Description
              _buildDescription(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParameterControls() {
    switch (_selectedDistribution) {
      case 'Normal':
        return Column(
          children: [
            _buildSlider('Mean (Î¼)', _normalMean, -5, 5, 0.1, (value) {
              setState(() => _normalMean = value);
            }),
            _buildSlider('Std Dev (Ïƒ)', _normalStdDev, 0.1, 3, 0.1, (value) {
              setState(() => _normalStdDev = value);
            }),
          ],
        );
      case 'Binomial':
        return Column(
          children: [
            _buildSlider('n (trials)', _binomialN.toDouble(), 1, 50, 1, (
              value,
            ) {
              setState(() => _binomialN = value.toInt());
            }),
            _buildSlider('p (probability)', _binomialP, 0, 1, 0.01, (value) {
              setState(() => _binomialP = value);
            }),
          ],
        );
      case 'Poisson':
        return _buildSlider('Î» (rate)', _poissonLambda, 0.1, 10, 0.1, (value) {
          setState(() => _poissonLambda = value);
        });
      case 'Exponential':
        return _buildSlider('Î» (rate)', _exponentialLambda, 0.1, 5, 0.1, (
          value,
        ) {
          setState(() => _exponentialLambda = value);
        });
      case 'Uniform':
        return Column(
          children: [
            _buildSlider('a (min)', _uniformA, -5, 5, 0.1, (value) {
              setState(() => _uniformA = value);
            }),
            _buildSlider('b (max)', _uniformB, -5, 5, 0.1, (value) {
              setState(
                () => _uniformB = value > _uniformA ? value : _uniformA + 0.1,
              );
            }),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    double step,
    Function(double) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                value.toStringAsFixed(value >= 10 ? 0 : 2),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            activeColor: const Color(0xFF1565C0),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    double mean, variance, stdDev;

    switch (_selectedDistribution) {
      case 'Normal':
        final dist = NormalDistribution(_normalMean, _normalStdDev);
        mean = dist.getMean();
        variance = dist.getVariance();
        stdDev = dist.getStdDev();
        break;
      case 'Binomial':
        final dist = BinomialDistribution(_binomialN, _binomialP);
        mean = dist.getMean();
        variance = dist.getVariance();
        stdDev = dist.getStdDev();
        break;
      case 'Poisson':
        final dist = PoissonDistribution(_poissonLambda);
        mean = dist.getMean();
        variance = dist.getVariance();
        stdDev = dist.getStdDev();
        break;
      case 'Exponential':
        final dist = ExponentialDistribution(_exponentialLambda);
        mean = dist.getMean();
        variance = dist.getVariance();
        stdDev = dist.getStdDev();
        break;
      case 'Uniform':
        final dist = UniformDistribution(_uniformA, _uniformB);
        mean = dist.getMean();
        variance = dist.getVariance();
        stdDev = dist.getStdDev();
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribution Statistics',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem('Mean (Î¼)', mean.toStringAsFixed(3)),
              _StatItem('Variance (ÏƒÂ²)', variance.toStringAsFixed(3)),
              _StatItem('Std Dev (Ïƒ)', stdDev.toStringAsFixed(3)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    String description;

    switch (_selectedDistribution) {
      case 'Normal':
        description =
            'The Normal (Gaussian) distribution is the most common continuous probability distribution. '
            'It is symmetric around the mean and describes many natural phenomena. '
            'About 68% of values fall within 1 standard deviation, 95% within 2, and 99.7% within 3.';
        break;
      case 'Binomial':
        description =
            'The Binomial distribution models the number of successes in n independent trials, '
            'each with probability p of success. It is commonly used for binary outcomes (success/failure).';
        break;
      case 'Poisson':
        description =
            'The Poisson distribution models the number of events occurring in a fixed interval of time or space. '
            'It is used for rare events like customer arrivals, defects in manufacturing, or radioactive decay.';
        break;
      case 'Exponential':
        description =
            'The Exponential distribution models the time between events in a Poisson process. '
            'It is memoryless and commonly used for waiting times and lifetimes of systems.';
        break;
      case 'Uniform':
        description =
            'The Uniform distribution gives equal probability to all values in a range [a, b]. '
            'It is used when all outcomes are equally likely, such as random number generation.';
        break;
      default:
        description = '';
    }

    return Container(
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
              Icon(Icons.info_outline, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Text(
                'About $_selectedDistribution Distribution',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  CustomPainter _getDistributionPainter() {
    switch (_selectedDistribution) {
      case 'Normal':
        return NormalDistributionPainter(
          NormalDistribution(_normalMean, _normalStdDev),
        );
      case 'Binomial':
        return BinomialDistributionPainter(
          BinomialDistribution(_binomialN, _binomialP),
        );
      case 'Poisson':
        return PoissonDistributionPainter(PoissonDistribution(_poissonLambda));
      case 'Exponential':
        return ExponentialDistributionPainter(
          ExponentialDistribution(_exponentialLambda),
        );
      case 'Uniform':
        return UniformDistributionPainter(
          UniformDistribution(_uniformA, _uniformB),
        );
      default:
        return NormalDistributionPainter(NormalDistribution(0, 1));
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1565C0),
          ),
        ),
      ],
    );
  }
}

class NormalDistributionPainter extends CustomPainter {
  final NormalDistribution distribution;

  NormalDistributionPainter(this.distribution);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    final mean = distribution.mean;
    final stdDev = distribution.stdDev;
    final xMin = mean - 4 * stdDev;
    final xMax = mean + 4 * stdDev;

    // Calculate y values
    final points = <Offset>[];
    var maxY = 0.0;

    for (var i = 0; i <= 200; i++) {
      final x = xMin + (xMax - xMin) * i / 200;
      final y = distribution.pdf(x);
      if (y > maxY) maxY = y;
      points.add(Offset(x, y));
    }

    Offset toCanvas(double x, double y) {
      final canvasX = padding + ((x - xMin) / (xMax - xMin)) * plotWidth;
      final canvasY = size.height - padding - (y / maxY) * plotHeight;
      return Offset(canvasX, canvasY);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw curve
    final curvePaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = toCanvas(points[i].dx, points[i].dy);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Fill under curve
    final fillPath = Path()..addPath(path, Offset.zero);
    fillPath.lineTo(toCanvas(xMax, 0).dx, size.height - padding);
    fillPath.lineTo(toCanvas(xMin, 0).dx, size.height - padding);
    fillPath.close();

    final fillPaint = Paint()
      ..color = const Color(0xFF1565C0).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(NormalDistributionPainter oldDelegate) {
    return oldDelegate.distribution.mean != distribution.mean ||
        oldDelegate.distribution.stdDev != distribution.stdDev;
  }
}

class BinomialDistributionPainter extends CustomPainter {
  final BinomialDistribution distribution;

  BinomialDistributionPainter(this.distribution);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    var maxY = 0.0;
    for (var k = 0; k <= distribution.n; k++) {
      final y = distribution.pmf(k);
      if (y > maxY) maxY = y;
    }

    Offset toCanvas(int k, double y) {
      final x = padding + (k / distribution.n) * plotWidth;
      final canvasY = size.height - padding - (y / maxY) * plotHeight;
      return Offset(x, canvasY);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw bars
    final barPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.fill;

    final barWidth = plotWidth / distribution.n * 0.6;

    for (var k = 0; k <= distribution.n; k++) {
      final y = distribution.pmf(k);
      final point = toCanvas(k, y);
      final rect = Rect.fromLTWH(
        point.dx - barWidth / 2,
        point.dy,
        barWidth,
        size.height - padding - point.dy,
      );
      canvas.drawRect(rect, barPaint);
    }
  }

  @override
  bool shouldRepaint(BinomialDistributionPainter oldDelegate) {
    return oldDelegate.distribution.n != distribution.n ||
        oldDelegate.distribution.p != distribution.p;
  }
}

class PoissonDistributionPainter extends CustomPainter {
  final PoissonDistribution distribution;

  PoissonDistributionPainter(this.distribution);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    final maxK = (distribution.lambda * 3).ceil().clamp(5, 30);
    var maxY = 0.0;

    for (var k = 0; k <= maxK; k++) {
      final y = distribution.pmf(k);
      if (y > maxY) maxY = y;
    }

    Offset toCanvas(int k, double y) {
      final x = padding + (k / maxK) * plotWidth;
      final canvasY = size.height - padding - (y / maxY) * plotHeight;
      return Offset(x, canvasY);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw bars
    final barPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.fill;

    final barWidth = plotWidth / maxK * 0.6;

    for (var k = 0; k <= maxK; k++) {
      final y = distribution.pmf(k);
      final point = toCanvas(k, y);
      final rect = Rect.fromLTWH(
        point.dx - barWidth / 2,
        point.dy,
        barWidth,
        size.height - padding - point.dy,
      );
      canvas.drawRect(rect, barPaint);
    }
  }

  @override
  bool shouldRepaint(PoissonDistributionPainter oldDelegate) {
    return oldDelegate.distribution.lambda != distribution.lambda;
  }
}

class ExponentialDistributionPainter extends CustomPainter {
  final ExponentialDistribution distribution;

  ExponentialDistributionPainter(this.distribution);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    const xMax = 5.0;
    final maxY = distribution.pdf(0);

    Offset toCanvas(double x, double y) {
      final canvasX = padding + (x / xMax) * plotWidth;
      final canvasY = size.height - padding - (y / maxY) * plotHeight;
      return Offset(canvasX, canvasY);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw curve
    final curvePaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i <= 200; i++) {
      final x = xMax * i / 200;
      final y = distribution.pdf(x);
      final point = toCanvas(x, y);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Fill under curve
    final fillPath = Path()..addPath(path, Offset.zero);
    fillPath.lineTo(toCanvas(xMax, 0).dx, size.height - padding);
    fillPath.lineTo(toCanvas(0, 0).dx, size.height - padding);
    fillPath.close();

    final fillPaint = Paint()
      ..color = const Color(0xFF1565C0).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(ExponentialDistributionPainter oldDelegate) {
    return oldDelegate.distribution.lambda != distribution.lambda;
  }
}

class UniformDistributionPainter extends CustomPainter {
  final UniformDistribution distribution;

  UniformDistributionPainter(this.distribution);

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 40.0;
    final plotWidth = size.width - 2 * padding;
    final plotHeight = size.height - 2 * padding;

    final a = distribution.a;
    final b = distribution.b;
    final height = distribution.pdf((a + b) / 2);

    final xMin = a - (b - a) * 0.5;
    final xMax = b + (b - a) * 0.5;

    Offset toCanvas(double x, double y) {
      final canvasX = padding + ((x - xMin) / (xMax - xMin)) * plotWidth;
      final canvasY = size.height - padding - (y / (height * 1.2)) * plotHeight;
      return Offset(canvasX, canvasY);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );

    // Draw rectangle
    final rectPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = const Color(0xFF1565C0).withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final topLeft = toCanvas(a, height);
    final bottomRight = toCanvas(b, 0);

    final rect = Rect.fromPoints(topLeft, bottomRight);
    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, rectPaint);
  }

  @override
  bool shouldRepaint(UniformDistributionPainter oldDelegate) {
    return oldDelegate.distribution.a != distribution.a ||
        oldDelegate.distribution.b != distribution.b;
  }
}
