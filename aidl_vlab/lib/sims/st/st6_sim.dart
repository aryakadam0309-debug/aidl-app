import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-6: Statistical Quality Control & Shewhart Charts
///
/// Monitor process stability using control charts (XÌ„, R, p-charts).
/// Detect special cause variation and understand control limits.
class St6Sim extends StatefulWidget {
  const St6Sim({super.key});

  @override
  State<St6Sim> createState() => _St6SimState();
}

class _St6SimState extends State<St6Sim> {
  String _chartType = 'xbar'; // 'xbar', 'r', 'p'
  List<double> _processData = [];
  double _processTarget = 100.0;
  double _processStdDev = 2.0;
  int _sampleSize = 5;
  bool _inControl = true;

  final _random = math.Random();

  // Control limits
  double? _centerLine;
  double? _ucl;
  double? _lcl;

  @override
  void initState() {
    super.initState();
    _generateInitialData();
  }

  void _generateInitialData() {
    setState(() {
      _processData.clear();
      for (int i = 0; i < 20; i++) {
        final sample = _inControl
            ? _processTarget + _random.nextGaussian() * _processStdDev
            : _processTarget + 5 + _random.nextGaussian() * _processStdDev;
        _processData.add(sample);
      }
      _calculateControlLimits();
    });
  }

  void _calculateControlLimits() {
    if (_processData.isEmpty) return;

    if (_chartType == 'xbar') {
      _centerLine = _processData.reduce((a, b) => a + b) / _processData.length;
      final variance =
          _processData
              .map((x) => math.pow(x - _centerLine!, 2))
              .reduce((a, b) => a + b) /
          _processData.length;
      final stdDev = math.sqrt(variance);
      _ucl = _centerLine! + 3 * stdDev;
      _lcl = _centerLine! - 3 * stdDev;
    } else if (_chartType == 'r') {
      // Range chart
      _centerLine = _processData.reduce((a, b) => a + b) / _processData.length;
      _ucl = _centerLine! * 2.114; // D4 for n=5
      _lcl = 0; // D3 for n=5
    } else {
      // p-chart
      _centerLine = 0.1; // Assumed proportion defective
      final n = _sampleSize;
      final se = math.sqrt(_centerLine! * (1 - _centerLine!) / n);
      _ucl = _centerLine! + 3 * se;
      _lcl = math.max(0, _centerLine! - 3 * se);
    }
  }

  void _addDataPoint() {
    setState(() {
      final sample = _inControl
          ? _processTarget + _random.nextGaussian() * _processStdDev
          : _processTarget + 5 + _random.nextGaussian() * _processStdDev;
      _processData.add(sample);
      _calculateControlLimits();
    });
  }

  void _injectShift() {
    setState(() {
      final sample =
          _processTarget + 10 + _random.nextGaussian() * _processStdDev;
      _processData.add(sample);
      _calculateControlLimits();
    });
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
              _buildControls(),
              const SizedBox(height: 24),
              _buildControlChart(),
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
            'EXPERIMENT ST-6 Â· QUALITY CONTROL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1565C0),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Statistical Process Control Charts',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Monitor process stability using Shewhart control charts. Distinguish common cause from special cause variation.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CHART TYPE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('XÌ„ Chart'),
              selected: _chartType == 'xbar',
              onSelected: (_) => setState(() {
                _chartType = 'xbar';
                _calculateControlLimits();
              }),
            ),
            ChoiceChip(
              label: const Text('R Chart'),
              selected: _chartType == 'r',
              onSelected: (_) => setState(() {
                _chartType = 'r';
                _calculateControlLimits();
              }),
            ),
            ChoiceChip(
              label: const Text('p Chart'),
              selected: _chartType == 'p',
              onSelected: (_) => setState(() {
                _chartType = 'p';
                _calculateControlLimits();
              }),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'PROCESS CONTROL',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text(
              'Process State:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Switch(
              value: _inControl,
              onChanged: (value) => setState(() => _inControl = value),
            ),
            Text(_inControl ? 'In Control' : 'Out of Control'),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _addDataPoint,
              icon: const Icon(Icons.add),
              label: const Text('Add Sample'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
            ),
            OutlinedButton.icon(
              onPressed: _injectShift,
              icon: const Icon(Icons.warning),
              label: const Text('Inject Shift'),
            ),
            OutlinedButton.icon(
              onPressed: _generateInitialData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlChart() {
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
          Text(
            '${_chartType.toUpperCase()} CONTROL CHART',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 300,
            child: CustomPaint(
              painter: _ControlChartPainter(
                data: _processData,
                centerLine: _centerLine ?? 0,
                ucl: _ucl ?? 0,
                lcl: _lcl ?? 0,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegend(Colors.green, 'Center Line (CL)'),
              _buildLegend(Colors.red, 'UCL / LCL'),
              _buildLegend(Colors.orange, 'Out of Control'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    final outOfControl = _processData
        .where(
          (x) =>
              x > (_ucl ?? double.infinity) ||
              x < (_lcl ?? double.negativeInfinity),
        )
        .length;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard('Sample Count', '${_processData.length}'),
        _buildStatCard('Center Line', _centerLine?.toStringAsFixed(2) ?? 'â€”'),
        _buildStatCard('UCL', _ucl?.toStringAsFixed(2) ?? 'â€”'),
        _buildStatCard('LCL', _lcl?.toStringAsFixed(2) ?? 'â€”'),
        _buildStatCard('Out of Control', '$outOfControl'),
        _buildStatCard('Status', outOfControl == 0 ? 'Stable' : 'Unstable'),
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
            'CONTROL CHART THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Control charts monitor process stability over time. Points outside control limits '
            'indicate special cause variation requiring investigation.',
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
                  '3-Sigma Control Limits:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text('UCL = Î¼ + 3Ïƒ'),
                Text('CL = Î¼'),
                Text('LCL = Î¼ - 3Ïƒ'),
                SizedBox(height: 8),
                Text(
                  'False alarm rate â‰ˆ 0.27% (assuming normality)',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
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
}

extension on math.Random {
  double nextGaussian() {
    // Box-Muller transform
    final u1 = nextDouble();
    final u2 = nextDouble();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }
}

class _ControlChartPainter extends CustomPainter {
  final List<double> data;
  final double centerLine;
  final double ucl;
  final double lcl;

  _ControlChartPainter({
    required this.data,
    required this.centerLine,
    required this.ucl,
    required this.lcl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final minVal = math.min(lcl, data.reduce(math.min)) - 2;
    final maxVal = math.max(ucl, data.reduce(math.max)) + 2;
    final range = maxVal - minVal;

    // Draw control limits
    final clY = size.height - ((centerLine - minVal) / range) * size.height;
    final uclY = size.height - ((ucl - minVal) / range) * size.height;
    final lclY = size.height - ((lcl - minVal) / range) * size.height;

    canvas.drawLine(
      Offset(0, clY),
      Offset(size.width, clY),
      Paint()
        ..color = Colors.green
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(0, uclY),
      Offset(size.width, uclY),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(0, lclY),
      Offset(size.width, lclY),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Plot data points
    final spacing = size.width / (data.length + 1);
    for (int i = 0; i < data.length; i++) {
      final x = (i + 1) * spacing;
      final y = size.height - ((data[i] - minVal) / range) * size.height;

      final outOfControl = data[i] > ucl || data[i] < lcl;
      canvas.drawCircle(
        Offset(x, y),
        4,
        Paint()..color = outOfControl ? Colors.orange : Colors.blue,
      );

      if (i > 0) {
        final prevX = i * spacing;
        final prevY =
            size.height - ((data[i - 1] - minVal) / range) * size.height;
        canvas.drawLine(
          Offset(prevX, prevY),
          Offset(x, y),
          Paint()
            ..color = Colors.blue.withOpacity(0.5)
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
