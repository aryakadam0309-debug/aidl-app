import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-8: Time Series Analysis and Forecasting
///
/// Analyze time series data: decomposition, stationarity, ACF/PACF, and
/// simple forecasting methods (moving average, exponential smoothing).
class St8Sim extends StatefulWidget {
  const St8Sim({super.key});

  @override
  State<St8Sim> createState() => _St8SimState();
}

class _St8SimState extends State<St8Sim> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Time series data
  List<double> _timeSeries = [];
  int _seriesLength = 50;

  // Components
  List<double> _trend = [];
  List<double> _seasonal = [];
  List<double> _residual = [];

  // Forecasting
  int _forecastSteps = 10;
  List<double> _forecast = [];
  String _forecastMethod = 'ma'; // 'ma', 'ses', 'holt'

  // ACF/PACF
  int _maxLag = 20;
  List<double> _acf = [];
  List<double> _pacf = [];

  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _generateTimeSeries('trend_seasonal');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _generateTimeSeries(String pattern) {
    setState(() {
      _timeSeries.clear();
      _trend.clear();
      _seasonal.clear();
      _residual.clear();
      _forecast.clear();

      for (int t = 0; t < _seriesLength; t++) {
        double value = 0;

        switch (pattern) {
          case 'trend':
            value = 50 + t * 0.5 + _random.nextGaussian() * 2;
            break;
          case 'seasonal':
            value =
                50 +
                10 * math.sin(2 * math.pi * t / 12) +
                _random.nextGaussian() * 2;
            break;
          case 'trend_seasonal':
            value =
                50 +
                t * 0.3 +
                10 * math.sin(2 * math.pi * t / 12) +
                _random.nextGaussian() * 2;
            break;
          case 'stationary':
            value = 50 + _random.nextGaussian() * 5;
            break;
        }

        _timeSeries.add(value);
      }

      _performDecomposition();
      _calculateACF();
    });
  }

  void _performDecomposition() {
    if (_timeSeries.length < 12) return;

    // Simple moving average for trend
    final windowSize = 12;
    _trend = List.filled(_timeSeries.length, 0);

    for (int i = 0; i < _timeSeries.length; i++) {
      final start = math.max(0, i - windowSize ~/ 2);
      final end = math.min(_timeSeries.length, i + windowSize ~/ 2);
      _trend[i] =
          _timeSeries.sublist(start, end).reduce((a, b) => a + b) /
          (end - start);
    }

    // Detrended
    final detrended = List.generate(
      _timeSeries.length,
      (i) => _timeSeries[i] - _trend[i],
    );

    // Seasonal (simple averaging by period)
    _seasonal = List.filled(_timeSeries.length, 0);
    final seasonalPattern = List.filled(12, 0.0);
    final counts = List.filled(12, 0);

    for (int i = 0; i < detrended.length; i++) {
      final season = i % 12;
      seasonalPattern[season] += detrended[i];
      counts[season]++;
    }

    for (int i = 0; i < 12; i++) {
      if (counts[i] > 0) seasonalPattern[i] /= counts[i];
    }

    for (int i = 0; i < _timeSeries.length; i++) {
      _seasonal[i] = seasonalPattern[i % 12];
    }

    // Residual
    _residual = List.generate(
      _timeSeries.length,
      (i) => _timeSeries[i] - _trend[i] - _seasonal[i],
    );
  }

  void _calculateACF() {
    _acf.clear();
    final mean = _timeSeries.reduce((a, b) => a + b) / _timeSeries.length;
    final variance =
        _timeSeries.map((x) => math.pow(x - mean, 2)).reduce((a, b) => a + b) /
        _timeSeries.length;

    for (int lag = 0; lag <= _maxLag; lag++) {
      double autocovariance = 0;
      for (int t = lag; t < _timeSeries.length; t++) {
        autocovariance +=
            (_timeSeries[t] - mean) * (_timeSeries[t - lag] - mean);
      }
      autocovariance /= _timeSeries.length;
      _acf.add(autocovariance / variance);
    }
  }

  void _generateForecast() {
    if (_timeSeries.isEmpty) return;

    setState(() {
      _forecast.clear();

      switch (_forecastMethod) {
        case 'ma':
          _forecastMovingAverage();
          break;
        case 'ses':
          _forecastSimpleExponentialSmoothing();
          break;
        case 'holt':
          _forecastHoltLinear();
          break;
      }
    });
  }

  void _forecastMovingAverage() {
    final window = math.min(10, _timeSeries.length);
    final recentValues = _timeSeries.sublist(_timeSeries.length - window);
    final average = recentValues.reduce((a, b) => a + b) / window;
    _forecast = List.filled(_forecastSteps, average);
  }

  void _forecastSimpleExponentialSmoothing() {
    const alpha = 0.3;
    double level = _timeSeries.first;

    for (var value in _timeSeries) {
      level = alpha * value + (1 - alpha) * level;
    }

    _forecast = List.filled(_forecastSteps, level);
  }

  void _forecastHoltLinear() {
    const alpha = 0.3;
    const beta = 0.1;

    double level = _timeSeries.first;
    double trend = 0;

    for (var value in _timeSeries) {
      final prevLevel = level;
      level = alpha * value + (1 - alpha) * (level + trend);
      trend = beta * (level - prevLevel) + (1 - beta) * trend;
    }

    _forecast = List.generate(_forecastSteps, (h) => level + (h + 1) * trend);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [_buildDecompositionTab(), _buildForecastingTab()],
        ),
      ),
    );
  }

  Widget _buildDecompositionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TIME SERIES GENERATION',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _buildPatternChip('Trend Only', 'trend'),
              _buildPatternChip('Seasonal Only', 'seasonal'),
              _buildPatternChip('Trend + Seasonal', 'trend_seasonal'),
              _buildPatternChip('Stationary', 'stationary'),
            ],
          ),
          const SizedBox(height: 24),
          _buildTimeSeriesPlot(),
          const SizedBox(height: 24),
          if (_trend.isNotEmpty) _buildDecompositionPlots(),
          const SizedBox(height: 24),
          if (_acf.isNotEmpty) _buildACFPlot(),
        ],
      ),
    );
  }

  Widget _buildForecastingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FORECASTING METHOD',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Moving Average'),
                selected: _forecastMethod == 'ma',
                onSelected: (_) => setState(() => _forecastMethod = 'ma'),
              ),
              ChoiceChip(
                label: const Text('Exponential Smoothing'),
                selected: _forecastMethod == 'ses',
                onSelected: (_) => setState(() => _forecastMethod = 'ses'),
              ),
              ChoiceChip(
                label: const Text('Holt Linear'),
                selected: _forecastMethod == 'holt',
                onSelected: (_) => setState(() => _forecastMethod = 'holt'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Forecast Steps:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: _forecastSteps.toDouble(),
                  min: 5,
                  max: 20,
                  divisions: 15,
                  label: '$_forecastSteps',
                  onChanged: (value) =>
                      setState(() => _forecastSteps = value.toInt()),
                ),
              ),
              Text('$_forecastSteps'),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _generateForecast,
            icon: const Icon(Icons.trending_up),
            label: const Text('Generate Forecast'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          if (_forecast.isNotEmpty) _buildForecastPlot(),
        ],
      ),
    );
  }

  Widget _buildPatternChip(String label, String pattern) {
    return ActionChip(
      label: Text(label),
      onPressed: () => _generateTimeSeries(pattern),
    );
  }

  Widget _buildTimeSeriesPlot() {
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
            'ORIGINAL TIME SERIES',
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
              painter: _TimeSeriesPlotPainter(_timeSeries, Colors.blue),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecompositionPlots() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DECOMPOSITION',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        _buildSmallPlot('Trend', _trend, Colors.purple),
        const SizedBox(height: 12),
        _buildSmallPlot('Seasonal', _seasonal, Colors.orange),
        const SizedBox(height: 12),
        _buildSmallPlot('Residual', _residual, Colors.grey),
      ],
    );
  }

  Widget _buildSmallPlot(String title, List<double> data, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            height: 80,
            child: CustomPaint(
              painter: _TimeSeriesPlotPainter(data, color),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildACFPlot() {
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
            'AUTOCORRELATION FUNCTION (ACF)',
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
              painter: _ACFPlotPainter(_acf),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Blue bands show 95% confidence interval. Bars outside bands are significant.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastPlot() {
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
            'FORECAST',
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
              painter: _ForecastPlotPainter(_timeSeries, _forecast),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }
}

extension on math.Random {
  double nextGaussian() {
    final u1 = nextDouble();
    final u2 = nextDouble();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }
}

class _TimeSeriesPlotPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _TimeSeriesPlotPainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final minVal = data.reduce(math.min);
    final maxVal = data.reduce(math.max);
    final range = maxVal - minVal;
    if (range == 0) return;

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - minVal) / range) * size.height * 0.9;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ACFPlotPainter extends CustomPainter {
  final List<double> acf;

  _ACFPlotPainter(this.acf);

  @override
  void paint(Canvas canvas, Size size) {
    if (acf.isEmpty) return;

    final barWidth = size.width / acf.length;
    final confidenceBand = 1.96 / math.sqrt(acf.length);

    // Draw confidence bands
    final bandY = size.height / 2 - confidenceBand * (size.height / 2);
    canvas.drawLine(
      Offset(0, bandY),
      Offset(size.width, bandY),
      Paint()
        ..color = Colors.blue.withOpacity(0.3)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(0, size.height - bandY),
      Offset(size.width, size.height - bandY),
      Paint()
        ..color = Colors.blue.withOpacity(0.3)
        ..strokeWidth = 1,
    );

    // Draw zero line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 1,
    );

    // Draw bars
    for (int i = 0; i < acf.length; i++) {
      final x = i * barWidth;
      final barHeight = acf[i] * (size.height / 2);

      final rect = Rect.fromLTWH(
        x + 2,
        size.height / 2 - barHeight,
        barWidth - 4,
        barHeight.abs(),
      );

      canvas.drawRect(
        rect,
        Paint()
          ..color = acf[i].abs() > confidenceBand ? Colors.red : Colors.blue,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ForecastPlotPainter extends CustomPainter {
  final List<double> historical;
  final List<double> forecast;

  _ForecastPlotPainter(this.historical, this.forecast);

  @override
  void paint(Canvas canvas, Size size) {
    if (historical.isEmpty) return;

    final combined = [...historical, ...forecast];
    final minVal = combined.reduce(math.min);
    final maxVal = combined.reduce(math.max);
    final range = maxVal - minVal;
    if (range == 0) return;

    // Draw historical
    final histPath = Path();
    for (int i = 0; i < historical.length; i++) {
      final x = (i / combined.length) * size.width;
      final y =
          size.height - ((historical[i] - minVal) / range) * size.height * 0.9;
      if (i == 0) {
        histPath.moveTo(x, y);
      } else {
        histPath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      histPath,
      Paint()
        ..color = Colors.blue
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Draw forecast
    if (forecast.isNotEmpty) {
      final forecastPath = Path();
      for (int i = 0; i < forecast.length; i++) {
        final x = ((historical.length + i) / combined.length) * size.width;
        final y =
            size.height - ((forecast[i] - minVal) / range) * size.height * 0.9;
        if (i == 0) {
          forecastPath.moveTo(x, y);
        } else {
          forecastPath.lineTo(x, y);
        }
      }
      canvas.drawPath(
        forecastPath,
        Paint()
          ..color = Colors.red
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeDashArray = [5, 5],
      );
    }

    // Draw separation line
    final sepX = (historical.length / combined.length) * size.width;
    canvas.drawLine(
      Offset(sepX, 0),
      Offset(sepX, size.height),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

extension on Paint {
  set strokeDashArray(List<double> pattern) {
    // Note: Flutter doesn't support dash patterns natively in Paint
    // This is a placeholder - actual implementation would use PathMetrics
  }
}
