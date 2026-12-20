import 'package:flutter/material.dart';

import 'dart:math' as math;

/// AI-5: Reinforcement Learning - Q-Learning Gridworld
///
/// Interactive Q-learning agent learning to navigate a gridworld
/// environment. Demonstrates exploration vs exploitation, rewards, and policy learning.
class Ai5QLearningSim extends StatefulWidget {
  const Ai5QLearningSim({super.key});

  @override
  State<Ai5QLearningSim> createState() => _Ai5QLearningSimState();
}

class _Ai5QLearningSimState extends State<Ai5QLearningSim> {
  // Environment
  final int _gridSize = 5;
  late _Position _agentPos;
  late _Position _goalPos;
  Set<_Position> _obstacles = {};

  // Q-learning parameters
  double _learningRate = 0.1;
  double _discountFactor = 0.9;
  double _epsilon = 0.3; // Exploration rate

  // Q-table: state -> action -> Q-value
  Map<_Position, Map<_Action, double>> _qTable = {};

  // Training state
  int _episode = 0;
  int _episodeSteps = 0;
  int _totalReward = 0;
  List<int> _episodeRewards = [];
  bool _isTraining = false;
  List<_Position> _currentPath = [];

  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _resetEnvironment();
  }

  void _resetEnvironment() {
    setState(() {
      _agentPos = _Position(0, 0);
      _goalPos = _Position(_gridSize - 1, _gridSize - 1);
      _obstacles = {_Position(1, 1), _Position(2, 2), _Position(3, 1)};
      _qTable.clear();
      _episode = 0;
      _episodeRewards.clear();
      _currentPath.clear();
    });
  }

  void _initializeQTable(_Position state) {
    if (!_qTable.containsKey(state)) {
      _qTable[state] = {
        _Action.up: 0.0,
        _Action.down: 0.0,
        _Action.left: 0.0,
        _Action.right: 0.0,
      };
    }
  }

  _Action _selectAction(_Position state) {
    _initializeQTable(state);

    // Epsilon-greedy policy
    if (_random.nextDouble() < _epsilon) {
      // Explore: random action
      return _Action.values[_random.nextInt(_Action.values.length)];
    } else {
      // Exploit: best action
      final qValues = _qTable[state]!;
      return qValues.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    }
  }

  _Position _getNextPosition(_Position current, _Action action) {
    int newX = current.x;
    int newY = current.y;

    switch (action) {
      case _Action.up:
        newX = math.max(0, current.x - 1);
        break;
      case _Action.down:
        newX = math.min(_gridSize - 1, current.x + 1);
        break;
      case _Action.left:
        newY = math.max(0, current.y - 1);
        break;
      case _Action.right:
        newY = math.min(_gridSize - 1, current.y + 1);
        break;
    }

    final nextPos = _Position(newX, newY);
    // Can't move into obstacles
    if (_obstacles.contains(nextPos)) {
      return current;
    }
    return nextPos;
  }

  double _getReward(_Position state) {
    if (state == _goalPos) return 100.0;
    if (_obstacles.contains(state)) return -50.0;
    return -1.0; // Small negative reward for each step
  }

  void _updateQValue(
    _Position state,
    _Action action,
    double reward,
    _Position nextState,
  ) {
    _initializeQTable(state);
    _initializeQTable(nextState);

    final currentQ = _qTable[state]![action]!;
    final maxNextQ = _qTable[nextState]!.values.reduce(math.max);

    // Q-learning update rule
    final newQ =
        currentQ +
        _learningRate * (reward + _discountFactor * maxNextQ - currentQ);
    _qTable[state]![action] = newQ;
  }

  Future<void> _runEpisode() async {
    _agentPos = _Position(0, 0);
    _episodeSteps = 0;
    _totalReward = 0;
    _currentPath = [_agentPos];

    while (_agentPos != _goalPos && _episodeSteps < 100) {
      final action = _selectAction(_agentPos);
      final nextPos = _getNextPosition(_agentPos, action);
      final reward = _getReward(nextPos);

      _updateQValue(_agentPos, action, reward, nextPos);

      _agentPos = nextPos;
      _episodeSteps++;
      _totalReward += reward.toInt();
      _currentPath.add(_agentPos);

      setState(() {});
      await Future.delayed(const Duration(milliseconds: 100));

      if (_agentPos == _goalPos) {
        _episode++;
        _episodeRewards.add(_totalReward);
        break;
      }
    }
  }

  Future<void> _trainAgent(int episodes) async {
    setState(() => _isTraining = true);

    for (int i = 0; i < episodes; i++) {
      await _runEpisode();
      if (i % 10 == 0) {
        setState(() {});
      }
    }

    setState(() => _isTraining = false);
  }

  List<_Position> _getOptimalPath() {
    final path = <_Position>[_Position(0, 0)];
    var current = _Position(0, 0);
    final visited = <_Position>{};

    while (current != _goalPos && path.length < 50) {
      visited.add(current);
      _initializeQTable(current);

      final qValues = _qTable[current]!;
      final bestAction = qValues.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
      current = _getNextPosition(current, bestAction);

      if (visited.contains(current)) break; // Avoid loops
      path.add(current);
    }

    return path;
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
              _buildParameters(),
              const SizedBox(height: 24),
              _buildControls(),
              const SizedBox(height: 24),
              _buildGridworld(),
              const SizedBox(height: 24),
              _buildStatistics(),
              const SizedBox(height: 24),
              _buildLearningCurve(),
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
        color: const Color(0xFFFF7043).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPERIMENT AI-5 Â· REINFORCEMENT LEARNING',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE64A19),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Q-Learning Gridworld',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Train an agent to navigate a gridworld using Q-learning. Watch it learn the optimal policy through trial and error.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildParameters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HYPERPARAMETERS',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        _buildSlider(
          'Learning Rate (Î±)',
          _learningRate,
          0.01,
          1.0,
          (v) => setState(() => _learningRate = v),
        ),
        _buildSlider(
          'Discount Factor (Î³)',
          _discountFactor,
          0.1,
          1.0,
          (v) => setState(() => _discountFactor = v),
        ),
        _buildSlider(
          'Exploration (Îµ)',
          _epsilon,
          0.0,
          1.0,
          (v) => setState(() => _epsilon = v),
        ),
      ],
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: 100,
              label: value.toStringAsFixed(2),
              onChanged: _isTraining ? null : onChanged,
            ),
          ),
          SizedBox(
            width: 50,
            child: Text(
              value.toStringAsFixed(2),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton.icon(
          onPressed: _isTraining ? null : _runEpisode,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Run Episode'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE64A19),
            foregroundColor: Colors.white,
          ),
        ),
        OutlinedButton.icon(
          onPressed: _isTraining ? null : () => _trainAgent(50),
          icon: const Icon(Icons.fast_forward),
          label: const Text('Train 50 Episodes'),
        ),
        OutlinedButton.icon(
          onPressed: _isTraining ? null : () => _trainAgent(200),
          icon: const Icon(Icons.speed),
          label: const Text('Train 200 Episodes'),
        ),
        OutlinedButton.icon(
          onPressed: _isTraining ? null : _resetEnvironment,
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
      ],
    );
  }

  Widget _buildGridworld() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GRIDWORLD ENVIRONMENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              if (_qTable.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() => _currentPath = _getOptimalPath());
                  },
                  child: const Text('Show Optimal Path'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: _GridworldPainter(
                gridSize: _gridSize,
                agentPos: _agentPos,
                goalPos: _goalPos,
                obstacles: _obstacles,
                path: _currentPath,
                qTable: _qTable,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegend(Colors.blue, 'Agent'),
              _buildLegend(Colors.green, 'Goal'),
              _buildLegend(Colors.black, 'Obstacle'),
              _buildLegend(Colors.orange.shade200, 'Path'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard('Episodes', '$_episode'),
        _buildStatCard('Last Reward', '$_totalReward'),
        _buildStatCard('Last Steps', '$_episodeSteps'),
        _buildStatCard('Q-States', '${_qTable.length}'),
      ],
    );
  }

  Widget _buildLearningCurve() {
    if (_episodeRewards.isEmpty) return const SizedBox();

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
            'LEARNING CURVE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 150,
            child: CustomPaint(
              painter: _LearningCurvePainter(_episodeRewards),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Total reward per episode. Higher is better.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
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
            'Q-LEARNING THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Q-learning is a model-free reinforcement learning algorithm that learns the value '
            'of actions in states. The agent explores the environment and updates a Q-table '
            'that maps (state, action) pairs to expected cumulative rewards.',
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
                  'Q-Learning Update Rule:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text('Q(s,a) â† Q(s,a) + Î±[r + Î³Â·max Q(s\',a\') - Q(s,a)]'),
                SizedBox(height: 8),
                Text('Î± = learning rate, Î³ = discount factor'),
                Text('Îµ = exploration rate (Îµ-greedy policy)'),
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

// Supporting classes
class _Position {
  final int x;
  final int y;

  _Position(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Position && x == other.x && y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  @override
  String toString() => '($x,$y)';
}

enum _Action { up, down, left, right }

class _GridworldPainter extends CustomPainter {
  final int gridSize;
  final _Position agentPos;
  final _Position goalPos;
  final Set<_Position> obstacles;
  final List<_Position> path;
  final Map<_Position, Map<_Action, double>> qTable;

  _GridworldPainter({
    required this.gridSize,
    required this.agentPos,
    required this.goalPos,
    required this.obstacles,
    required this.path,
    required this.qTable,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / gridSize;

    // Draw cells
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        final pos = _Position(i, j);
        final rect = Rect.fromLTWH(
          j * cellSize,
          i * cellSize,
          cellSize,
          cellSize,
        );

        Color color = Colors.white;
        if (obstacles.contains(pos)) {
          color = Colors.black;
        } else if (path.contains(pos) && pos != agentPos) {
          color = Colors.orange.shade200;
        } else if (pos == goalPos) {
          color = Colors.green;
        } else if (pos == agentPos) {
          color = Colors.blue;
        }

        canvas.drawRect(rect, Paint()..color = color);
        canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.grey.shade300
            ..style = PaintingStyle.stroke,
        );

        // Draw Q-values as arrows if learned
        if (qTable.containsKey(pos) &&
            !obstacles.contains(pos) &&
            pos != goalPos) {
          _drawQArrows(canvas, rect, qTable[pos]!);
        }
      }
    }
  }

  void _drawQArrows(Canvas canvas, Rect rect, Map<_Action, double> qValues) {
    final center = rect.center;
    final maxQ = qValues.values.reduce(math.max);
    if (maxQ <= 0) return;

    final arrowPaint = Paint()
      ..color = Colors.red.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var entry in qValues.entries) {
      if (entry.value <= 0) continue;
      final strength = (entry.value / maxQ).clamp(0.0, 1.0);
      final length = rect.width * 0.3 * strength;

      Offset direction;
      switch (entry.key) {
        case _Action.up:
          direction = Offset(0, -length);
          break;
        case _Action.down:
          direction = Offset(0, length);
          break;
        case _Action.left:
          direction = Offset(-length, 0);
          break;
        case _Action.right:
          direction = Offset(length, 0);
          break;
      }

      canvas.drawLine(center, center + direction, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LearningCurvePainter extends CustomPainter {
  final List<int> rewards;

  _LearningCurvePainter(this.rewards);

  @override
  void paint(Canvas canvas, Size size) {
    if (rewards.isEmpty) return;

    final minReward = rewards.reduce(math.min).toDouble();
    final maxReward = rewards.reduce(math.max).toDouble();
    final range = maxReward - minReward;
    if (range == 0) return;

    final path = Path();
    for (int i = 0; i < rewards.length; i++) {
      final x = (i / (rewards.length - 1)) * size.width;
      final y =
          size.height - ((rewards[i] - minReward) / range) * size.height * 0.9;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.blue
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
