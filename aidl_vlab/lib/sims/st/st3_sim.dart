import 'package:flutter/material.dart';

import 'dart:math' as math;

/// ST-3: Hypothesis Testing and Statistical Power
///
/// Interactive hypothesis testing workflow using proportion z-test.
/// Demonstrates p-values, Type I/II errors, and the effect of sample size.
class St3Sim extends StatefulWidget {
  const St3Sim({super.key});

  @override
  State<St3Sim> createState() => _St3SimState();
}

class _St3SimState extends State<St3Sim> {
  // Town setup
  String _townType = 'wrong'; // 'wrong' (65% tea) or 'right' (50% tea)
  final int _populationSize = 400;

  // Sample settings
  int _sampleSize = 50;
  String _strictness =
      'normal'; // 'easygoing' (0.10), 'normal' (0.05), 'strict' (0.01)

  // Current study state
  int _step = 1; // 1: Setup, 2: Sample, 3: Predict, 4: Results, 5: Repeat 100
  List<int> _currentSample = [];
  int _teaCount = 0;
  String? _userPrediction; // 'doubt' or 'keep'
  double? _pValue;
  bool? _statisticalDecision; // true = doubt, false = keep

  // Multiple studies results
  List<bool> _studyResults = [];
  bool _isRunningStudies = false;

  final _random = math.Random();

  double get _alpha {
    switch (_strictness) {
      case 'easygoing':
        return 0.10;
      case 'strict':
        return 0.01;
      default:
        return 0.05;
    }
  }

  double get _trueProportion => _townType == 'wrong' ? 0.65 : 0.50;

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
              _buildStepContent(),
              const SizedBox(height: 24),
              if (_step >= 2) _buildVisualization(),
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
            'EXPERIMENT ST-3 Â· HYPOTHESIS TESTING',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1565C0),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The CafÃ© Claim: Hypothesis Testing Workflow',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'A cafÃ© claims exactly half their customers prefer tea. Test this claim through sampling, prediction, and statistical analysis.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 1:
        return _buildStep1Setup();
      case 2:
        return _buildStep2Sample();
      case 3:
        return _buildStep3Predict();
      case 4:
        return _buildStep4Results();
      case 5:
        return _buildStep5MultipleStudies();
      default:
        return const SizedBox();
    }
  }

  Widget _buildStep1Setup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 1: The Claim',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Null Hypothesis (Hâ‚€): p = 0.50',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'The cafÃ© claims exactly half of their 400 customers prefer tea over coffee.',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Choose the true population (you can peek!):',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildChoiceChip(
                'CafÃ© is Wrong',
                _townType == 'wrong',
                () => setState(() => _townType = 'wrong'),
                subtitle: '65% prefer tea (260/400)',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildChoiceChip(
                'CafÃ© is Right',
                _townType == 'right',
                () => setState(() => _townType = 'right'),
                subtitle: '50% prefer tea (200/400)',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => setState(() => _step = 2),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Let\'s Test It â†’'),
        ),
      ],
    );
  }

  Widget _buildStep2Sample() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 2: Take a Sample',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Sample Size:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [10, 20, 50, 100].map((size) {
            return ChoiceChip(
              label: Text('n = $size'),
              selected: _sampleSize == size,
              onSelected: (_) => setState(() {
                _sampleSize = size;
                _currentSample.clear();
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text(
          'Significance Level (Î±):',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _buildStrictnessChip('easygoing', 'Easygoing', '10%'),
            _buildStrictnessChip('normal', 'Normal', '5%'),
            _buildStrictnessChip('strict', 'Strict', '1%'),
          ],
        ),
        const SizedBox(height: 20),
        if (_currentSample.isEmpty)
          ElevatedButton.icon(
            onPressed: _drawSample,
            icon: const Icon(Icons.people),
            label: const Text('Ask Random Sample'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_cafe, color: Colors.brown),
                    const SizedBox(width: 12),
                    Text(
                      'Sample: $_teaCount out of ${_currentSample.length} prefer tea',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sample proportion: pÌ‚ = ${(_teaCount / _currentSample.length).toStringAsFixed(3)}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => setState(() => _step = 3),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Make Your Call â†’'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _drawSample,
                    child: const Text('Ask New Group'),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStep3Predict() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 3: Make Your Prediction',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Sample: $_teaCount out of ${_currentSample.length} prefer tea (pÌ‚ = ${(_teaCount / _currentSample.length).toStringAsFixed(3)})',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Based on this sample, what would you conclude?',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPredictionButton(
                'I doubt the claim',
                'doubt',
                'The data doesn\'t support p = 0.5',
                Colors.red.shade50,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPredictionButton(
                'I still believe it',
                'keep',
                'Could be random chance',
                Colors.green.shade50,
              ),
            ),
          ],
        ),
        if (_userPrediction != null) ...[
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              _calculateStatistics();
              setState(() => _step = 4);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
            child: const Text('Check My Call â†’'),
          ),
        ],
      ],
    );
  }

  Widget _buildStep4Results() {
    final userCorrect =
        (_userPrediction == 'doubt') == (_statisticalDecision == true);
    final outcome = _determineOutcome();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 4: Statistical Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Sample info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Sample: $_teaCount out of ${_currentSample.length} prefer tea',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 16),

        // Statistical results
        _buildResultCard(
          'p-value',
          _pValue!.toStringAsFixed(4),
          'Probability of seeing this result if Hâ‚€ is true',
          Colors.purple.shade50,
        ),
        const SizedBox(height: 12),
        _buildResultCard(
          'Significance Level (Î±)',
          _alpha.toStringAsFixed(2),
          'Threshold for rejecting Hâ‚€',
          Colors.orange.shade50,
        ),
        const SizedBox(height: 12),
        _buildResultCard(
          'Statistical Decision',
          _statisticalDecision!
              ? 'Reject Hâ‚€ (Doubt claim)'
              : 'Fail to reject Hâ‚€',
          _pValue! < _alpha ? 'p-value < Î±' : 'p-value â‰¥ Î±',
          _statisticalDecision! ? Colors.red.shade50 : Colors.green.shade50,
        ),
        const SizedBox(height: 20),

        // Comparison
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: userCorrect ? Colors.green.shade50 : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: userCorrect
                  ? Colors.green.shade300
                  : Colors.orange.shade300,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    userCorrect ? Icons.check_circle : Icons.warning,
                    color: userCorrect ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    userCorrect
                        ? 'Your prediction matches!'
                        : 'Different conclusion',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your call: ${_userPrediction == "doubt" ? "Doubt" : "Believe"}',
              ),
              Text(
                'Statistical test: ${_statisticalDecision! ? "Reject" : "Keep"} Hâ‚€',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Show truth
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              // Reveal will be shown in visualization
            });
            _showTruthDialog();
          },
          icon: const Icon(Icons.visibility),
          label: const Text('Reveal True Population'),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            ElevatedButton(
              onPressed: () => setState(() => _step = 5),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
              child: const Text('Run 100 Studies â†’'),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _step = 2;
                  _currentSample.clear();
                  _userPrediction = null;
                  _pValue = null;
                  _statisticalDecision = null;
                });
              },
              child: const Text('New Sample'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Outcome explanation
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Outcome: $outcome',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(_getOutcomeExplanation(outcome)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep5MultipleStudies() {
    final doubtCount = _studyResults.where((d) => d).length;
    final keepCount = _studyResults.length - doubtCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 5: Run 100 Studies',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Repeat the experiment 100 times to study long-run error rates.',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Text(
              'Population: ${_townType == "wrong" ? "65% tea (Wrong)" : "50% tea (Right)"}',
            ),
            const SizedBox(width: 16),
            Text('n = $_sampleSize'),
            const SizedBox(width: 16),
            Text('Î± = ${(_alpha * 100).toStringAsFixed(0)}%'),
          ],
        ),
        const SizedBox(height: 16),

        if (_studyResults.isEmpty)
          ElevatedButton.icon(
            onPressed: _isRunningStudies ? null : _runMultipleStudies,
            icon: _isRunningStudies
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(_isRunningStudies ? 'Running...' : 'Run 100 Studies'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomPaint(
                  painter: _StudyResultsPainter(_studyResults),
                  size: Size.infinite,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildResultCard(
                      'Rejected Hâ‚€',
                      '$doubtCount / 100',
                      'Studies that doubted claim',
                      Colors.red.shade50,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildResultCard(
                      'Kept Hâ‚€',
                      '$keepCount / 100',
                      'Studies with insufficient evidence',
                      Colors.green.shade50,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Error Analysis',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_getErrorAnalysis(doubtCount)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _step = 1;
                    _currentSample.clear();
                    _userPrediction = null;
                    _pValue = null;
                    _statisticalDecision = null;
                    _studyResults.clear();
                  });
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Start Over'),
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
            'POPULATION (400 people)',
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
              painter: _PopulationGridPainter(
                populationSize: _populationSize,
                teaProportion: _trueProportion,
                sample: _currentSample,
                teaCount: _teaCount,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildLegendItem(Colors.blue, 'Prefers tea'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.brown, 'Prefers coffee'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.orange, 'In sample'),
            ],
          ),
        ],
      ),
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
            'HYPOTHESIS TESTING THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Key Concepts',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'â€¢ Null Hypothesis (Hâ‚€): The claim being tested (p = 0.50)\n'
            'â€¢ p-value: Probability of observing this result if Hâ‚€ is true\n'
            'â€¢ Significance level (Î±): Threshold for rejecting Hâ‚€\n'
            'â€¢ Type I Error: Rejecting true Hâ‚€ (false alarm)\n'
            'â€¢ Type II Error: Failing to reject false Hâ‚€ (missed detection)',
            style: TextStyle(fontSize: 13, height: 1.6),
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
                  'Proportion Z-Test Formula:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text('z = (pÌ‚ - pâ‚€) / SE'),
                const Text('SE = âˆš[pâ‚€(1-pâ‚€)/n]'),
                const Text('p-value = 2 Ã— P(Z â‰¥ |z|)'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widgets
  Widget _buildChoiceChip(
    String label,
    bool selected,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF1565C0).withOpacity(0.1)
              : Colors.white,
          border: Border.all(
            color: selected ? const Color(0xFF1565C0) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF1565C0) : Colors.black87,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStrictnessChip(String id, String label, String alpha) {
    final selected = _strictness == id;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 4),
          Text('($alpha)', style: const TextStyle(fontSize: 11)),
        ],
      ),
      selected: selected,
      onSelected: (_) => setState(() => _strictness = id),
    );
  }

  Widget _buildPredictionButton(
    String title,
    String value,
    String subtitle,
    Color bgColor,
  ) {
    final selected = _userPrediction == value;
    return InkWell(
      onTap: () => setState(() => _userPrediction = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? bgColor : Colors.white,
          border: Border.all(
            color: selected
                ? (value == 'doubt' ? Colors.red : Colors.green)
                : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: selected
                    ? (value == 'doubt'
                          ? Colors.red.shade700
                          : Colors.green.shade700)
                    : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    String title,
    String value,
    String subtitle,
    Color bgColor,
  ) {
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
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.black26),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Helper methods
  void _drawSample() {
    setState(() {
      _currentSample = List.generate(
        _sampleSize,
        (_) => _random.nextInt(_populationSize),
      );
      _teaCount = _currentSample
          .where((i) => _random.nextDouble() < _trueProportion)
          .length;
      _userPrediction = null;
      _pValue = null;
      _statisticalDecision = null;
    });
  }

  void _calculateStatistics() {
    final pHat = _teaCount / _currentSample.length;
    final p0 = 0.50;
    final se = math.sqrt(p0 * (1 - p0) / _currentSample.length);
    final z = (pHat - p0) / se;

    // Two-tailed p-value
    final pValue = 2 * (1 - _normalCDF(z.abs()));

    setState(() {
      _pValue = pValue;
      _statisticalDecision = pValue < _alpha;
    });
  }

  double _normalCDF(double z) {
    // Approximate standard normal CDF
    return 0.5 * (1 + _erf(z / math.sqrt(2)));
  }

  double _erf(double x) {
    // Approximation of error function
    final sign = x < 0 ? -1 : 1;
    x = x.abs();

    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;

    final t = 1.0 / (1.0 + p * x);
    final y =
        1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * math.exp(-x * x);

    return sign * y;
  }

  String _determineOutcome() {
    final claimTrue = _townType == 'right';
    final rejected = _statisticalDecision!;

    if (claimTrue && !rejected) return 'Correct Decision';
    if (claimTrue && rejected) return 'Type I Error (False Alarm)';
    if (!claimTrue && rejected) return 'Correct Rejection';
    return 'Type II Error (Missed Detection)';
  }

  String _getOutcomeExplanation(String outcome) {
    switch (outcome) {
      case 'Correct Decision':
        return 'Hâ‚€ is true and we correctly failed to reject it.';
      case 'Type I Error (False Alarm)':
        return 'Hâ‚€ is true but we incorrectly rejected it. This happens Î±% of the time.';
      case 'Correct Rejection':
        return 'Hâ‚€ is false and we correctly rejected it. Good statistical power!';
      case 'Type II Error (Missed Detection)':
        return 'Hâ‚€ is false but we failed to detect it. Increase sample size for better power.';
      default:
        return '';
    }
  }

  String _getErrorAnalysis(int doubtCount) {
    final claimTrue = _townType == 'right';

    if (claimTrue) {
      return 'Hâ‚€ is true (cafÃ© is right). Out of 100 studies, $doubtCount rejected Hâ‚€. '
          'These are Type I errors (false alarms). Expected rate: ${(_alpha * 100).toStringAsFixed(0)}%. '
          'Observed rate: ${doubtCount}%.';
    } else {
      final keepCount = 100 - doubtCount;
      return 'Hâ‚€ is false (cafÃ© is wrong). Out of 100 studies, $keepCount failed to reject Hâ‚€. '
          'These are Type II errors (missed detections). '
          'Power = ${doubtCount}% (ability to detect the false claim). '
          'Increase sample size to improve power.';
    }
  }

  void _showTruthDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('True Population'),
        content: Text(
          _townType == 'wrong'
              ? 'The cafÃ© is WRONG. Actually 65% prefer tea (260 out of 400).\n\n'
                    'If your test rejected Hâ‚€, you correctly detected the false claim!'
              : 'The cafÃ© is RIGHT. Exactly 50% prefer tea (200 out of 400).\n\n'
                    'If your test rejected Hâ‚€, that\'s a Type I error (false alarm).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _runMultipleStudies() async {
    setState(() {
      _isRunningStudies = true;
      _studyResults.clear();
    });

    for (int i = 0; i < 100; i++) {
      // Simulate one study
      final sample = List.generate(
        _sampleSize,
        (_) => _random.nextInt(_populationSize),
      );
      final teaCount = sample
          .where((idx) => _random.nextDouble() < _trueProportion)
          .length;

      final pHat = teaCount / sample.length;
      final p0 = 0.50;
      final se = math.sqrt(p0 * (1 - p0) / sample.length);
      final z = (pHat - p0) / se;
      final pValue = 2 * (1 - _normalCDF(z.abs()));
      final rejected = pValue < _alpha;

      setState(() => _studyResults.add(rejected));

      // Small delay for visualization
      if (i % 10 == 0) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    setState(() => _isRunningStudies = false);
  }
}

// Custom painter for population grid
class _PopulationGridPainter extends CustomPainter {
  final int populationSize;
  final double teaProportion;
  final List<int> sample;
  final int teaCount;

  _PopulationGridPainter({
    required this.populationSize,
    required this.teaProportion,
    required this.sample,
    required this.teaCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cols = 20;
    final rows = (populationSize / cols).ceil();
    final cellWidth = size.width / cols;
    final cellHeight = size.height / rows;

    final sampleSet = Set<int>.from(sample);
    final random = math.Random(42); // Fixed seed for consistent colors

    for (int i = 0; i < populationSize; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      final x = col * cellWidth;
      final y = row * cellHeight;

      final isTea = random.nextDouble() < teaProportion;
      final inSample = sampleSet.contains(i);

      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = isTea ? Colors.blue.shade200 : Colors.brown.shade200;

      final rect = Rect.fromLTWH(x + 1, y + 1, cellWidth - 2, cellHeight - 2);
      canvas.drawRect(rect, paint);

      if (inSample) {
        canvas.drawRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = Colors.orange
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Custom painter for study results histogram
class _StudyResultsPainter extends CustomPainter {
  final List<bool> results;

  _StudyResultsPainter(this.results);

  @override
  void paint(Canvas canvas, Size size) {
    if (results.isEmpty) return;

    final doubtCount = results.where((d) => d).length;
    final keepCount = results.length - doubtCount;

    final maxCount = math.max(doubtCount, keepCount).toDouble();
    final barWidth = size.width * 0.3;
    final spacing = size.width * 0.1;

    // Draw bars
    final doubtHeight = (doubtCount / maxCount) * size.height * 0.8;
    final keepHeight = (keepCount / maxCount) * size.height * 0.8;

    // Doubt bar
    canvas.drawRect(
      Rect.fromLTWH(spacing, size.height - doubtHeight, barWidth, doubtHeight),
      Paint()..color = Colors.red.shade300,
    );

    // Keep bar
    canvas.drawRect(
      Rect.fromLTWH(
        spacing * 2 + barWidth,
        size.height - keepHeight,
        barWidth,
        keepHeight,
      ),
      Paint()..color = Colors.green.shade300,
    );

    // Labels
    final textStyle = const TextStyle(color: Colors.black87, fontSize: 14);

    _drawText(
      canvas,
      'Rejected\n$doubtCount',
      spacing + barWidth / 2,
      size.height - doubtHeight - 20,
      textStyle,
    );
    _drawText(
      canvas,
      'Kept\n$keepCount',
      spacing * 2 + barWidth * 1.5,
      size.height - keepHeight - 20,
      textStyle,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    double x,
    double y,
    TextStyle style,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(x - textPainter.width / 2, y));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
