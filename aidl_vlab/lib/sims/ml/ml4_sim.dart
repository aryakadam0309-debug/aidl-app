import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../utils/ml_algorithms.dart';

class Ml4Sim extends StatefulWidget {
  const Ml4Sim({super.key});

  @override
  State<Ml4Sim> createState() => _Ml4SimState();
}

class _Ml4SimState extends State<Ml4Sim> {
  int _trainingPercent = 75;
  int _foldCount = 5;
  int _positivePercent = 40;
  double _threshold = 0.5;
  int _selectedFold = 0;

  late List<Point2D> _samples;
  late List<Point2D> _train;
  late List<Point2D> _test;
  late List<List<Point2D>> _folds;
  late List<ScoredSample> _testScores;
  late ConfusionMetrics _rates;
  late List<RocPoint> _rocPoints;
  late List<double> _foldScores;

  @override
  void initState() {
    super.initState();
    _regenerateData();
  }

  void _regenerateData() {
    // Generate samples
    _samples = _makeData(_positivePercent);

    // Train/test split
    final split = _stratifiedSplit(_samples, _trainingPercent);
    _train = split['train']!;
    _test = split['test']!;

    // Create folds
    _folds = _makeFolds(_samples, _foldCount);

    // Score test samples
    _testScores = _scoreSamples(_train, _test);

    // Calculate metrics
    _rates = _calculateRates(_testScores, _threshold);

    // ROC curve
    _rocPoints = _rocCurve(_testScores);

    // Fold scores
    _foldScores = _folds.map((validation) {
      final validationIds = validation.map((s) => s.id).toSet();
      final training = _samples
          .where((s) => !validationIds.contains(s.id))
          .toList();
      final valScores = _scoreSamples(training, validation);
      return _calculateRates(valScores, 0.5).accuracy;
    }).toList();
  }

  List<Point2D> _makeData(int positivePercent) {
    final random = Random(7104);
    final samples = <Point2D>[];
    const dataSize = 80;

    final positiveCount = (dataSize * positivePercent / 100).round();
    final negativeCount = dataSize - positiveCount;

    for (final entry in [(0, negativeCount), (1, positiveCount)]) {
      final label = entry.$1;
      final count = entry.$2;

      for (int i = 0; i < count; i++) {
        samples.add(
          Point2D.named(
            id: samples.length,
            x:
                (label == 1 ? 0.8 : -0.8) +
                DatasetGenerator.normalRandom(random) * 0.78,
            y:
                (label == 1 ? 0.35 : -0.3) +
                DatasetGenerator.normalRandom(random) * 0.82,
            cluster: label,
          ),
        );
      }
    }

    return samples;
  }

  Map<String, List<Point2D>> _stratifiedSplit(
    List<Point2D> samples,
    int trainingPercent,
  ) {
    final random = Random(9021);
    final train = <Point2D>[];
    final test = <Point2D>[];

    for (final label in [0, 1]) {
      final group = samples.where((s) => s.cluster == label).toList();
      _shuffle(group, random);

      final trainCount = max(
        1,
        min(group.length - 1, (group.length * trainingPercent / 100).round()),
      );

      train.addAll(group.sublist(0, trainCount));
      test.addAll(group.sublist(trainCount));
    }

    return {'train': train, 'test': test};
  }

  void _shuffle(List<Point2D> list, Random random) {
    for (int i = list.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }

  List<List<Point2D>> _makeFolds(List<Point2D> samples, int foldCount) {
    final random = Random(317);
    final folds = List.generate(foldCount, (_) => <Point2D>[]);

    for (final label in [0, 1]) {
      final group = samples.where((s) => s.cluster == label).toList();
      _shuffle(group, random);

      for (int i = 0; i < group.length; i++) {
        folds[i % foldCount].add(group[i]);
      }
    }

    return folds;
  }

  List<ScoredSample> _scoreSamples(
    List<Point2D> training,
    List<Point2D> samples,
  ) {
    return samples.map((sample) {
      final score = _probabilityOfClassOne(training, sample);
      return ScoredSample(id: sample.id, label: sample.cluster!, score: score);
    }).toList();
  }

  double _probabilityOfClassOne(List<Point2D> training, Point2D query) {
    if (training.isEmpty) return 0.5;

    final neighbors =
        training
            .map(
              (s) => MapEntry(
                s,
                sqrt(pow(s.x - query.x, 2) + pow(s.y - query.y, 2)),
              ),
            )
            .toList()
          ..sort((a, b) => a.value.compareTo(b.value));

    final k = min(5, training.length);
    final topK = neighbors.sublist(0, k);

    return topK.where((e) => e.key.cluster == 1).length / k;
  }

  ConfusionMetrics _calculateRates(
    List<ScoredSample> samples,
    double threshold,
  ) {
    int tp = 0, tn = 0, fp = 0, fn = 0;

    for (final sample in samples) {
      final predicted = sample.score >= threshold ? 1 : 0;
      if (sample.label == 1 && predicted == 1) {
        tp++;
      } else if (sample.label == 0 && predicted == 0) {
        tn++;
      } else if (sample.label == 0) {
        fp++;
      } else {
        fn++;
      }
    }

    final precision = _safeDivide(tp, tp + fp);
    final recall = _safeDivide(tp, tp + fn);

    return ConfusionMetrics(
      tp: tp,
      tn: tn,
      fp: fp,
      fn: fn,
      accuracy: _safeDivide(tp + tn, samples.length),
      precision: precision,
      recall: recall,
      f1: _safeDivide(2 * precision * recall, precision + recall),
      fpr: _safeDivide(fp, fp + tn),
      tpr: recall,
    );
  }

  double _safeDivide(num numerator, num denominator) {
    return denominator == 0 ? 0 : numerator / denominator;
  }

  List<RocPoint> _rocCurve(List<ScoredSample> samples) {
    final thresholds = [
      double.infinity,
      ...samples.map((s) => s.score).toSet(),
      double.negativeInfinity,
    ].toList()..sort((a, b) => b.compareTo(a));

    return thresholds.map((t) {
      final rates = _calculateRates(samples, t);
      return RocPoint(threshold: t, fpr: rates.fpr, tpr: rates.tpr);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildControls(),
        const SizedBox(height: 16),
        _buildSplitVisualization(),
        const SizedBox(height: 16),
        _buildFoldsVisualization(),
        const SizedBox(height: 16),
        _buildMetricsPanel(),
        const SizedBox(height: 16),
        _buildRocChart(),
        const SizedBox(height: 16),
        _buildFoldScores(),
      ],
    );
  }

  Widget _buildHeader() {
    return Card(
      color: const Color(0xFF66BB6A),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MACHINE LEARNING Â· ML-4',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Model Evaluation & Cross-Validation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Hold out data to estimate how a model performs on examples\nit has not seen. The same 5-nearest-neighbor classifier is used throughout.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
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
            const Text(
              'Evaluation controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSlider(
              'Training share',
              _trainingPercent.toDouble(),
              50,
              85,
              7,
              (val) => setState(() {
                _trainingPercent = val.toInt();
                _regenerateData();
              }),
              suffix: '%',
            ),
            _buildSlider(
              'Cross-validation folds (K)',
              _foldCount.toDouble(),
              3,
              8,
              5,
              (val) => setState(() {
                _foldCount = val.toInt();
                _selectedFold = 0;
                _regenerateData();
              }),
            ),
            _buildSlider(
              'Class 1 in dataset',
              _positivePercent.toDouble(),
              20,
              80,
              6,
              (val) => setState(() {
                _positivePercent = val.toInt();
                _regenerateData();
              }),
              suffix: '%',
            ),
            _buildSlider(
              'Decision threshold',
              _threshold,
              0.05,
              0.95,
              18,
              (val) => setState(() {
                _threshold = val;
                _rates = _calculateRates(_testScores, _threshold);
              }),
              decimals: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    int divisions,
    Function(double) onChanged, {
    String suffix = '',
    int decimals = 0,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              decimals == 0
                  ? '${value.toInt()}$suffix'
                  : '${value.toStringAsFixed(decimals)}$suffix',
              style: const TextStyle(fontWeight: FontWeight.bold),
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
      ],
    );
  }

  Widget _buildSplitVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'One train/test split',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Filled dots train the model; outlined dots are held out.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            _buildSampleRow('Train', _train, true),
            const SizedBox(height: 12),
            _buildSampleRow('Test', _test, false),
            const SizedBox(height: 16),
            const Row(
              children: [
                _LegendItem(color: Color(0xFF3d7191), label: 'Class 0'),
                SizedBox(width: 16),
                _LegendItem(color: Color(0xFFa24d64), label: 'Class 1'),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Each class is shuffled and split separately, so both sides keep examples from each class.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleRow(String label, List<Point2D> samples, bool filled) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label Â· ${samples.length}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: samples.map((s) {
              final color = s.cluster == 0
                  ? const Color(0xFF3d7191)
                  : const Color(0xFFa24d64);
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: filled ? color : Colors.white,
                  border: Border.all(color: color, width: filled ? 0 : 2),
                  shape: BoxShape.circle,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFoldsVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'K-fold validation',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Each round validates on one fold and trains on the rest.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ..._folds.asMap().entries.map((entry) {
              final i = entry.key;
              final fold = entry.value;
              final isSelected = i == _selectedFold;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedFold = i),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.amber[50] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.amber : Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 60,
                          child: Text(
                            'Fold ${i + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          child: Wrap(
                            spacing: 3,
                            runSpacing: 3,
                            children: fold.map((s) {
                              final color = s.cluster == 0
                                  ? const Color(0xFF3d7191)
                                  : const Color(0xFFa24d64);
                              return Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.amber : Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isSelected ? 'Validate' : 'Train',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsPanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Held-out test results',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Threshold changes which probability scores become class 1.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildMetric('Accuracy', _rates.accuracy)),
                Expanded(child: _buildMetric('Precision', _rates.precision)),
                Expanded(child: _buildMetric('Recall', _rates.recall)),
                Expanded(child: _buildMetric('F1-score', _rates.f1)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Confusion matrix',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Table(
              border: TableBorder.all(color: Colors.grey[300]!),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[200]),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Actual â†“ / Predicted â†’',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        '0',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        '1',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        '0',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(
                            '${_rates.tn}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text('TN', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(
                            '${_rates.fp}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text('FP', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        '1',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(
                            '${_rates.fn}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text('FN', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(
                            '${_rates.tp}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text('TP', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'TP/TN are correct positive/negative predictions; FP/FN are false alarms and missed positives.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, double value) {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              '${(value * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRocChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ROC curve',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'The dot on the ROC curve moves with your threshold.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('False Positive Rate'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 || value == 0.5 || value == 1) {
                            return Text(value.toStringAsFixed(1));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('True Positive Rate'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 || value == 0.5 || value == 1) {
                            return Text(value.toStringAsFixed(1));
                          }
                          return const Text('');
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
                  minX: 0,
                  maxX: 1,
                  minY: 0,
                  maxY: 1,
                  lineBarsData: [
                    // Chance line
                    LineChartBarData(
                      spots: const [FlSpot(0, 0), FlSpot(1, 1)],
                      isCurved: false,
                      color: Colors.grey[400],
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                    // ROC curve
                    LineChartBarData(
                      spots: _rocPoints
                          .map((p) => FlSpot(p.fpr, p.tpr))
                          .toList(),
                      isCurved: false,
                      color: const Color(0xFF74243a),
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [],
                    verticalLines: [],
                  ),
                  showingTooltipIndicators: [
                    ShowingTooltipIndicators([
                      LineBarSpot(
                        LineChartBarData(
                          spots: [FlSpot(_rates.fpr, _rates.tpr)],
                          color: const Color(0xFFd18b42),
                        ),
                        0,
                        FlSpot(_rates.fpr, _rates.tpr),
                      ),
                    ]),
                  ],
                  lineTouchData: LineTouchData(
                    enabled: false,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (spots) => spots.map((spot) {
                        return LineTooltipItem(
                          'FPR: ${spot.x.toStringAsFixed(3)}\nTPR: ${spot.y.toStringAsFixed(3)}',
                          const TextStyle(color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Color(0xFFd18b42),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Current threshold'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoldScores() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Accuracy across folds',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Selected validation round: fold ${_selectedFold + 1}.',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: _foldScores.asMap().entries.map((entry) {
                final i = entry.key;
                final score = entry.value;
                final isSelected = i == _selectedFold;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => setState(() => _selectedFold = i),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.amber[100]
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? Colors.amber
                                : Colors.grey[400]!,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Fold ${i + 1}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 100,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  height: score * 100,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF66BB6A),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${(score * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class ScoredSample {
  final int id;
  final int label;
  final double score;

  ScoredSample({required this.id, required this.label, required this.score});
}

class ConfusionMetrics {
  final int tp, tn, fp, fn;
  final double accuracy, precision, recall, f1, fpr, tpr;

  ConfusionMetrics({
    required this.tp,
    required this.tn,
    required this.fp,
    required this.fn,
    required this.accuracy,
    required this.precision,
    required this.recall,
    required this.f1,
    required this.fpr,
    required this.tpr,
  });
}

class RocPoint {
  final double threshold, fpr, tpr;

  RocPoint({required this.threshold, required this.fpr, required this.tpr});
}
