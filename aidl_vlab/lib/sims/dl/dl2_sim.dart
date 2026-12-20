import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

enum Activation { sigmoid, tanh, relu }

enum DatasetName { xor, and, or }

class Sample {
  final List<double> x;
  final double y;

  Sample(this.x, this.y);
}

class Network {
  List<List<double>> w1; // [hiddenCount][2]
  List<double> b1;
  List<double> w2;
  double b2;

  Network({
    required this.w1,
    required this.b1,
    required this.w2,
    required this.b2,
  });

  Network clone() {
    return Network(
      w1: w1.map((row) => List<double>.from(row)).toList(),
      b1: List<double>.from(b1),
      w2: List<double>.from(w2),
      b2: b2,
    );
  }
}

class ForwardResult {
  final List<double> z1;
  final List<double> a1;
  final double z2;
  final double output;

  ForwardResult({
    required this.z1,
    required this.a1,
    required this.z2,
    required this.output,
  });
}

class GradientResult {
  final ForwardResult forward;
  final double delta2;
  final List<double> delta1;
  final List<double> gradW2;
  final double gradB2;
  final List<List<double>> gradW1;
  final List<double> gradB1;

  GradientResult({
    required this.forward,
    required this.delta2,
    required this.delta1,
    required this.gradW2,
    required this.gradB2,
    required this.gradW1,
    required this.gradB1,
  });
}

class Dl2Sim extends StatefulWidget {
  const Dl2Sim({super.key});

  @override
  State<Dl2Sim> createState() => _Dl2SimState();
}

class _Dl2SimState extends State<Dl2Sim> with SingleTickerProviderStateMixin {
  DatasetName _datasetName = DatasetName.xor;
  Activation _activation = Activation.sigmoid;
  int _hiddenCount = 2;
  late Network _network;
  double _rate = 0.5;
  int _epoch = 0;
  int _selected = 0;
  String _tab = 'playground';
  List<double> _history = [];
  int _step = 0;
  int _challenge = 0;
  String _message = '';

  final Map<DatasetName, List<Sample>> _datasets = {
    DatasetName.xor: [
      Sample([0, 0], 0),
      Sample([0, 1], 1),
      Sample([1, 0], 1),
      Sample([1, 1], 0),
    ],
    DatasetName.and: [
      Sample([0, 0], 0),
      Sample([0, 1], 0),
      Sample([1, 0], 0),
      Sample([1, 1], 1),
    ],
    DatasetName.or: [
      Sample([0, 0], 0),
      Sample([0, 1], 1),
      Sample([1, 0], 1),
      Sample([1, 1], 1),
    ],
  };

  @override
  void initState() {
    super.initState();
    _network = _createNetwork(2);
    _history = [_lossFor(_network, _datasets[_datasetName]!, _activation)];
  }

  Network _createNetwork(int count) {
    return Network(
      w1: List.generate(count, (i) => [0.35 + i * 0.13, -0.25 - i * 0.09]),
      b1: List.generate(count, (i) => 0.1 - i * 0.04),
      w2: List.generate(count, (i) => i % 2 == 0 ? 0.4 : -0.35),
      b2: 0.05,
    );
  }

  double _sigmoid(double z) {
    return 1 / (1 + exp(-max(-30, min(30, z))));
  }

  double _activate(double z, Activation type) {
    switch (type) {
      case Activation.tanh:
        return (exp(z) - exp(-z)) / (exp(z) + exp(-z));
      case Activation.relu:
        return max(0, z);
      case Activation.sigmoid:
        return _sigmoid(z);
    }
  }

  double _derivative(double z, double a, Activation type) {
    switch (type) {
      case Activation.tanh:
        return 1 - a * a;
      case Activation.relu:
        return z > 0 ? 1 : 0;
      case Activation.sigmoid:
        return a * (1 - a);
    }
  }

  ForwardResult _forward(Network net, List<double> x, Activation activation) {
    final z1 = net.w1
        .asMap()
        .map((i, w) => MapEntry(i, w[0] * x[0] + w[1] * x[1] + net.b1[i]))
        .values
        .toList();

    final a1 = z1.map((z) => _activate(z, activation)).toList();

    double z2 = net.b2;
    for (int i = 0; i < a1.length; i++) {
      z2 += a1[i] * net.w2[i];
    }

    final output = _sigmoid(z2);

    return ForwardResult(z1: z1, a1: a1, z2: z2, output: output);
  }

  double _lossFor(Network net, List<Sample> data, Activation activation) {
    double sum = 0;
    for (final sample in data) {
      final output = _forward(net, sample.x, activation).output;
      sum += 0.5 * pow(output - sample.y, 2);
    }
    return sum / data.length;
  }

  GradientResult _gradientsFor(
    Network net,
    Sample sample,
    Activation activation,
  ) {
    final f = _forward(net, sample.x, activation);
    final delta2 = (f.output - sample.y) * f.output * (1 - f.output);

    final delta1 = List.generate(
      f.a1.length,
      (i) => delta2 * net.w2[i] * _derivative(f.z1[i], f.a1[i], activation),
    );

    return GradientResult(
      forward: f,
      delta2: delta2,
      delta1: delta1,
      gradW2: f.a1.map((a) => delta2 * a).toList(),
      gradB2: delta2,
      gradW1: delta1.map((d) => [d * sample.x[0], d * sample.x[1]]).toList(),
      gradB1: delta1,
    );
  }

  Network _trainOne(
    Network net,
    List<Sample> data,
    Activation activation,
    double rate,
  ) {
    final next = net.clone();

    for (final sample in data) {
      final g = _gradientsFor(next, sample, activation);

      for (int i = 0; i < next.w2.length; i++) {
        next.w2[i] -= rate * g.gradW2[i];
      }
      next.b2 -= rate * g.gradB2;

      for (int i = 0; i < next.w1.length; i++) {
        for (int j = 0; j < next.w1[i].length; j++) {
          next.w1[i][j] -= rate * g.gradW1[i][j];
        }
      }

      for (int i = 0; i < next.b1.length; i++) {
        next.b1[i] -= rate * g.gradB1[i];
      }
    }

    return next;
  }

  void _reset([int? count]) {
    final c = count ?? _hiddenCount;
    final fresh = _createNetwork(c);
    setState(() {
      _network = fresh;
      _hiddenCount = c;
      _epoch = 0;
      _history = [_lossFor(fresh, _datasets[_datasetName]!, _activation)];
      _step = 0;
      _message = '';
    });
  }

  void _train(int epochs) {
    Network next = _network.clone();
    final nextHistory = <double>[];

    for (int i = 0; i < epochs; i++) {
      next = _trainOne(next, _datasets[_datasetName]!, _activation, _rate);
      nextHistory.add(_lossFor(next, _datasets[_datasetName]!, _activation));
    }

    setState(() {
      _network = next;
      _epoch += epochs;
      _history = [..._history, ...nextHistory]
          .skip(
            _history.length > 80
                ? _history.length + nextHistory.length - 80
                : 0,
          )
          .toList();
      _step = 0;
    });
  }

  double get _loss => _lossFor(_network, _datasets[_datasetName]!, _activation);

  double get _accuracy {
    final data = _datasets[_datasetName]!;
    int correct = 0;
    for (final item in data) {
      final output = _forward(_network, item.x, _activation).output;
      if ((output >= 0.5 ? 1 : 0) == item.y.toInt()) {
        correct++;
      }
    }
    return correct / data.length;
  }

  @override
  Widget build(BuildContext context) {
    final data = _datasets[_datasetName]!;
    final sample = data[_selected];
    final result = _forward(_network, sample.x, _activation);
    final gradients = _gradientsFor(_network, sample, _activation);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        _buildStats(),
        const SizedBox(height: 16),
        _buildTabs(),
        const SizedBox(height: 16),
        if (_tab == 'playground') ..._buildPlayground(sample, result),
        if (_tab == 'forward') _buildForward(sample, result),
        if (_tab == 'backprop') _buildBackprop(sample, result, gradients),
        if (_tab == 'training') ..._buildTraining(),
        if (_tab == 'challenges') _buildChallenges(),
        const SizedBox(height: 16),
        _buildExplanation(),
      ],
    );
  }

  Widget _buildHeader() {
    return Card(
      color: const Color(0xFF762d43),
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                      'DEEP LEARNING LAB Â· DL-2',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Neural Network Training\n& Backpropagation',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Build a neural network, follow its calculations\nand train it to learn patterns from data.',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 8, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Live simulation',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Epochs', '$_epoch'),
            _buildStatItem('Training loss', _loss.toFixed(5)),
            _buildStatItem(
              'Accuracy',
              '${(_accuracy * 100).toStringAsFixed(0)}%',
            ),
            _buildStatItem('Learning rate', _rate.toStringAsFixed(2)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    final tabs = [
      ('playground', 'Network Playground'),
      ('forward', 'Forward Propagation'),
      ('backprop', 'Backpropagation'),
      ('training', 'Training Studio'),
      ('challenges', 'Challenges'),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: tabs.map((tab) {
            final isActive = _tab == tab.$1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isActive
                        ? const Color(0xFF762d43)
                        : Colors.grey[200],
                    foregroundColor: isActive ? Colors.white : Colors.black87,
                    elevation: isActive ? 2 : 0,
                  ),
                  onPressed: () => setState(() => _tab = tab.$1),
                  child: Text(
                    tab.$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  List<Widget> _buildPlayground(Sample sample, ForwardResult result) {
    return [
      _buildNetworkVisualization(sample, result),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildNetworkControls()),
          const SizedBox(width: 16),
          Expanded(child: _buildDecisionBoundary()),
        ],
      ),
      const SizedBox(height: 16),
      _buildWeightEditor(),
    ];
  }

  Widget _buildNetworkVisualization(Sample sample, ForwardResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                      'Neural network architecture',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Choose a neuron to inspect its activation and incoming weights.',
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
                    '2 â€“ $_hiddenCount â€“ 1',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: CustomPaint(
                painter: _NetworkPainter(
                  network: _network,
                  sample: sample,
                  result: result,
                  hiddenCount: _hiddenCount,
                  onNeuronTap: (index) {
                    setState(() {
                      _message =
                          'Neuron h${index + 1}: z = ${result.z1[index].toStringAsFixed(4)}, activation = ${result.a1[index].toStringAsFixed(4)}';
                    });
                  },
                ),
                child: Container(),
              ),
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_message)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Lines represent weighted connections. Burgundy indicates positive weights and muted rose indicates negative weights. Click a hidden neuron to inspect its calculation.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Build your network',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Hidden neurons: $_hiddenCount'),
            Slider(
              value: _hiddenCount.toDouble(),
              min: 2,
              max: 6,
              divisions: 4,
              onChanged: (value) => _reset(value.toInt()),
            ),
            const SizedBox(height: 16),
            const Text('Activation function'),
            DropdownButton<Activation>(
              value: _activation,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: Activation.sigmoid,
                  child: Text('Sigmoid'),
                ),
                DropdownMenuItem(value: Activation.tanh, child: Text('Tanh')),
                DropdownMenuItem(value: Activation.relu, child: Text('ReLU')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _activation = value;
                    _history = [
                      _lossFor(_network, _datasets[_datasetName]!, _activation),
                    ];
                    _epoch = 0;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            const Text('Dataset'),
            DropdownButton<DatasetName>(
              value: _datasetName,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: DatasetName.xor, child: Text('XOR')),
                DropdownMenuItem(value: DatasetName.and, child: Text('AND')),
                DropdownMenuItem(value: DatasetName.or, child: Text('OR')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _datasetName = value;
                    _selected = 0;
                    _history = [
                      _lossFor(_network, _datasets[_datasetName]!, _activation),
                    ];
                    _epoch = 0;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF762d43),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
              ),
              onPressed: () => _reset(),
              child: const Text('Reinitialise network'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionBoundary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Decision boundary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Colour indicates the model\'s predicted probability for class 1.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 15,
                  mainAxisSpacing: 0,
                  crossAxisSpacing: 0,
                ),
                itemCount: 225,
                itemBuilder: (context, index) {
                  final row = index ~/ 15;
                  final col = index % 15;
                  final x = col / 14.0;
                  final y = 1 - row / 14.0;
                  final prediction = _forward(_network, [
                    x,
                    y,
                  ], _activation).output;

                  return Container(
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        const Color(0x14762d43),
                        const Color(0xED762d43),
                        prediction,
                      ),
                      border: Border.all(color: Colors.white, width: 0.5),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Class 0', style: TextStyle(fontSize: 12)),
                Text('Class 1', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightEditor() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit weights and biases',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Change a parameter manually and watch the prediction and loss update.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                ...List.generate(_network.w1.length, (i) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 150,
                        child: _buildWeightField(
                          'W1 h${i + 1}, x1',
                          _network.w1[i][0],
                          (val) {
                            setState(() {
                              _network.w1[i][0] = val;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 150,
                        child: _buildWeightField(
                          'W1 h${i + 1}, x2',
                          _network.w1[i][1],
                          (val) {
                            setState(() {
                              _network.w1[i][1] = val;
                            });
                          },
                        ),
                      ),
                    ],
                  );
                }),
                ...List.generate(_network.b1.length, (i) {
                  return SizedBox(
                    width: 150,
                    child: _buildWeightField('Bias h${i + 1}', _network.b1[i], (
                      val,
                    ) {
                      setState(() {
                        _network.b1[i] = val;
                      });
                    }),
                  );
                }),
                ...List.generate(_network.w2.length, (i) {
                  return SizedBox(
                    width: 150,
                    child: _buildWeightField('W2 h${i + 1}', _network.w2[i], (
                      val,
                    ) {
                      setState(() {
                        _network.w2[i] = val;
                      });
                    }),
                  );
                }),
                SizedBox(
                  width: 150,
                  child: _buildWeightField('Output bias', _network.b2, (val) {
                    setState(() {
                      _network.b2 = val;
                    });
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightField(
    String label,
    double value,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: value.toStringAsFixed(3),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            isDense: true,
            border: OutlineInputBorder(),
          ),
          onChanged: (val) {
            final parsed = double.tryParse(val);
            if (parsed != null) {
              onChanged(parsed);
            }
          },
        ),
      ],
    );
  }

  Widget _buildForward(Sample sample, ForwardResult result) {
    final steps = [
      'Input values',
      'Hidden-layer weighted sums',
      'Hidden-layer activations',
      'Output prediction',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Forward propagation explorer',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Follow the selected example through each calculation.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: _datasets[_datasetName]!.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                return ChoiceChip(
                  label: Text(
                    '(${item.x.map((v) => v.toInt()).join(", ")}) â†’ ${item.y.toInt()}',
                  ),
                  selected: _selected == i,
                  onSelected: (selected) {
                    setState(() {
                      _selected = i;
                      _step = 0;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STEP ${_step + 1} OF 4',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    steps[_step],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStepContent(sample, result),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _step > 0 ? () => setState(() => _step--) : null,
                  child: const Text('Previous'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF762d43),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _step < 3 ? () => setState(() => _step++) : null,
                  child: const Text('Next step'),
                ),
                ElevatedButton(
                  onPressed: () => setState(() => _step = 0),
                  child: const Text('Start over'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(Sample sample, ForwardResult result) {
    switch (_step) {
      case 0:
        return Text('Input vector: [${sample.x.join(", ")}]');
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: result.z1.asMap().entries.map((entry) {
            final i = entry.key;
            final z = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'z${i + 1} = ${_network.w1[i][0].toStringAsFixed(3)} Ã— ${sample.x[0]} + ${_network.w1[i][1].toStringAsFixed(3)} Ã— ${sample.x[1]} + ${_network.b1[i].toStringAsFixed(3)} = ${z.toStringAsFixed(5)}',
              ),
            );
          }).toList(),
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: result.a1.asMap().entries.map((entry) {
            final i = entry.key;
            final a = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'a${i + 1} = ${_activation.name}(${result.z1[i].toStringAsFixed(4)}) = ${a.toStringAsFixed(5)}',
              ),
            );
          }).toList(),
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Output = sigmoid(Î£ hidden activation Ã— output weight + bias)',
            ),
            const SizedBox(height: 8),
            Text(
              'Å· = ${result.output.toStringAsFixed(6)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Target = ${sample.y}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Squared error contribution = ${(0.5 * pow(result.output - sample.y, 2)).toStringAsFixed(6)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        );
      default:
        return Container();
    }
  }

  Widget _buildBackprop(
    Sample sample,
    ForwardResult result,
    GradientResult gradients,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Backpropagation visualizer',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Inspect the gradients calculated for the selected training example.',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: _datasets[_datasetName]!.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                return ChoiceChip(
                  label: Text(
                    '(${item.x.map((v) => v.toInt()).join(", ")}) â†’ ${item.y.toInt()}',
                  ),
                  selected: _selected == i,
                  onSelected: (selected) {
                    setState(() => _selected = i);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Prediction', result.output.toFixed(5)),
                _buildStatItem('Target', '${sample.y.toInt()}'),
                _buildStatItem('Output delta', gradients.delta2.toFixed(6)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Output-layer gradients',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...gradients.gradW2.asMap().entries.map((entry) {
              final i = entry.key;
              final g = entry.value;
              return ListTile(
                title: Text('âˆ‚L / âˆ‚W2 h${i + 1}'),
                trailing: Text(
                  g.toFixed(7),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }),
            ListTile(
              title: const Text('âˆ‚L / âˆ‚b2'),
              trailing: Text(
                gradients.gradB2.toFixed(7),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hidden-layer gradients',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...gradients.gradW1.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return ListTile(
                title: Text(
                  'Neuron h${i + 1}: [${row.map((v) => v.toFixed(7)).join(", ")}]',
                ),
                trailing: Text(
                  'Î´ ${gradients.delta1[i].toFixed(7)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gradient descent update',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'New weight = old weight âˆ’ learning rate Ã— gradient',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'For example: ${_network.w2[0].toStringAsFixed(4)} âˆ’ ${_rate.toStringAsFixed(2)} Ã— ${gradients.gradW2[0].toFixed(5)}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Updated weight: ${(_network.w2[0] - _rate * gradients.gradW2[0]).toFixed(5)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF762d43),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
              ),
              onPressed: () {
                final next = _trainOne(_network, [sample], _activation, _rate);
                setState(() {
                  _network = next;
                  _epoch++;
                  _history =
                      [
                            ..._history,
                            _lossFor(
                              next,
                              _datasets[_datasetName]!,
                              _activation,
                            ),
                          ]
                          .skip(_history.length > 79 ? _history.length - 79 : 0)
                          .toList();
                });
              },
              child: const Text('Apply one-example update'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTraining() {
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Training control centre',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Train the network and observe how the parameters change.',
              ),
              const SizedBox(height: 16),
              Text('Learning rate: ${_rate.toStringAsFixed(2)}'),
              Slider(
                value: _rate,
                min: 0.05,
                max: 1.0,
                divisions: 19,
                onChanged: (value) => setState(() => _rate = value),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0.05', style: TextStyle(fontSize: 12)),
                  Text('1.00', style: TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF762d43),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _train(1),
                    child: const Text('Train 1 epoch'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF762d43),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _train(10),
                    child: const Text('Train 10 epochs'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF762d43),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _train(100),
                    child: const Text('Train 100 epochs'),
                  ),
                  ElevatedButton(
                    onPressed: () => _reset(),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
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
                        'Training loss',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Mean squared error across the selected dataset.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  Text(
                    _loss.toFixed(6),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _history.isEmpty
                    ? const Center(child: Text('No training history yet'))
                    : LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: true),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: true),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _history
                                  .asMap()
                                  .entries
                                  .map((e) => FlSpot(e.key.toDouble(), e.value))
                                  .toList(),
                              isCurved: false,
                              color: const Color(0xFF762d43),
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Earlier updates', style: TextStyle(fontSize: 12)),
                  Text('Latest update', style: TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Predictions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Table(
                border: TableBorder.all(color: Colors.grey[300]!),
                columnWidths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(1),
                  2: FlexColumnWidth(2),
                  3: FlexColumnWidth(1),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey[200]),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'Input',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'Target',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'Prediction',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'Class',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  ..._datasets[_datasetName]!.map((item) {
                    final output = _forward(
                      _network,
                      item.x,
                      _activation,
                    ).output;
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            '(${item.x.map((v) => v.toInt()).join(", ")})',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('${item.y.toInt()}'),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(output.toStringAsFixed(4)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('${output >= 0.5 ? 1 : 0}'),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildChallenges() {
    final challenges = [
      (
        'Solve the XOR problem',
        'Train the network until it correctly predicts all four XOR examples.',
        _accuracy == 1,
        'Try sigmoid activation and train for more epochs.',
      ),
      (
        'Explore the learning rate',
        'Change the learning rate and observe how quickly the loss changes.',
        _epoch > 0 && _history.length > 1,
        'Compare a small learning rate with a larger one.',
      ),
      (
        'Change the network architecture',
        'Rebuild the network with a different number of hidden neurons.',
        _hiddenCount != 2,
        'Use the hidden-neuron control in Network Playground.',
      ),
    ];

    final challenge = challenges[_challenge];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'HANDS-ON LEARNING',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              challenge.$1,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(challenge.$2),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Status'),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: challenge.$3 ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    challenge.$3 ? 'Completed' : 'Not completed yet',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Hint: ${challenge.$4}')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => setState(
                    () => _challenge =
                        (_challenge + challenges.length - 1) %
                        challenges.length,
                  ),
                  child: const Text('Previous challenge'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF762d43),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => setState(
                    () => _challenge = (_challenge + 1) % challenges.length,
                  ),
                  child: const Text('Next challenge'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanation() {
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionPanelList.radio(
          children: [
            ExpansionPanelRadio(
              value: 'forward',
              headerBuilder: (context, isExpanded) =>
                  ListTile(title: Text('What is forward propagation?')),
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Forward propagation passes input values through weighted connections and activation functions to produce a prediction.',
                ),
              ),
            ),
            ExpansionPanelRadio(
              value: 'backprop',
              headerBuilder: (context, isExpanded) =>
                  ListTile(title: Text('What is backpropagation?')),
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Backpropagation applies the chain rule to calculate how much each parameter contributes to the loss.',
                ),
              ),
            ),
            ExpansionPanelRadio(
              value: 'rate',
              headerBuilder: (context, isExpanded) =>
                  ListTile(title: Text('What does the learning rate do?')),
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'The learning rate controls the size of each gradient-descent update. Very small values learn slowly; excessively large values can make training unstable.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on double {
  String toFixed(int decimals) => toStringAsFixed(decimals);
}

class _NetworkPainter extends CustomPainter {
  final Network network;
  final Sample sample;
  final ForwardResult result;
  final int hiddenCount;
  final Function(int) onNeuronTap;

  _NetworkPainter({
    required this.network,
    required this.sample,
    required this.result,
    required this.hiddenCount,
    required this.onNeuronTap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw connections
    final inputY = [size.height * 0.35, size.height * 0.65];
    final hiddenX = size.width * 0.5;
    final hiddenSpacing = min(42.0, 120.0 / hiddenCount);
    final hiddenY = List.generate(
      hiddenCount,
      (i) => size.height * 0.5 + (i - (hiddenCount - 1) / 2) * hiddenSpacing,
    );

    // Input to hidden
    for (int i = 0; i < hiddenCount; i++) {
      for (int j = 0; j < 2; j++) {
        final weight = network.w1[i][j];
        paint.color = weight >= 0
            ? const Color(0xFF762d43).withOpacity(0.8)
            : const Color(0xFFBD806D).withOpacity(0.8);
        paint.strokeWidth = min(4, 1.5 + weight.abs() * 1.5);

        canvas.drawLine(
          Offset(size.width * 0.1, inputY[j]),
          Offset(hiddenX, hiddenY[i]),
          paint,
        );
      }
    }

    // Hidden to output
    for (int i = 0; i < hiddenCount; i++) {
      final weight = network.w2[i];
      paint.color = weight >= 0
          ? const Color(0xFF762d43).withOpacity(0.8)
          : const Color(0xFFBD806D).withOpacity(0.8);
      paint.strokeWidth = min(4, 1.5 + weight.abs() * 1.5);

      canvas.drawLine(
        Offset(hiddenX, hiddenY[i]),
        Offset(size.width * 0.9, size.height * 0.5),
        paint,
      );
    }

    // Draw neurons
    _drawNeuron(
      canvas,
      size,
      Offset(size.width * 0.1, inputY[0]),
      'x1',
      sample.x[0].toString(),
    );
    _drawNeuron(
      canvas,
      size,
      Offset(size.width * 0.1, inputY[1]),
      'x2',
      sample.x[1].toString(),
    );

    for (int i = 0; i < hiddenCount; i++) {
      _drawNeuron(
        canvas,
        size,
        Offset(hiddenX, hiddenY[i]),
        'h${i + 1}',
        result.a1[i].toStringAsFixed(3),
      );
    }

    _drawNeuron(
      canvas,
      size,
      Offset(size.width * 0.9, size.height * 0.5),
      'Å·',
      result.output.toStringAsFixed(3),
    );
  }

  void _drawNeuron(
    Canvas canvas,
    Size size,
    Offset center,
    String label,
    String value,
  ) {
    final paint = Paint()
      ..color = const Color(0xFF762d43)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 20, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
