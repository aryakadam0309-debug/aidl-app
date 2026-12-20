import 'package:flutter/material.dart';

import 'dart:collection';
import 'dart:math' as math;

/// AI-1: Search Algorithms Visualizer (BFS, DFS, A*)
///
/// Interactive visualization of graph search algorithms including
/// Breadth-First Search, Depth-First Search, and A* pathfinding.
class Ai1SearchSim extends StatefulWidget {
  const Ai1SearchSim({super.key});

  @override
  State<Ai1SearchSim> createState() => _Ai1SearchSimState();
}

class _Ai1SearchSimState extends State<Ai1SearchSim> {
  String _algorithm = 'bfs'; // 'bfs', 'dfs', 'astar'
  String _gridType = 'empty'; // 'empty', 'maze', 'walls'

  // Grid setup
  final int _gridSize = 15;
  late List<List<CellType>> _grid;
  late Point _start;
  late Point _goal;
  Set<Point> _walls = {};

  // Search state
  bool _isSearching = false;
  Set<Point> _visited = {};
  Set<Point> _frontier = {};
  List<Point> _path = [];
  int _nodesExpanded = 0;
  int _pathLength = 0;

  @override
  void initState() {
    super.initState();
    _initializeGrid();
  }

  void _initializeGrid() {
    _grid = List.generate(
      _gridSize,
      (_) => List.filled(_gridSize, CellType.empty),
    );
    _start = Point(1, 1);
    _goal = Point(_gridSize - 2, _gridSize - 2);
    _walls.clear();
    _visited.clear();
    _frontier.clear();
    _path.clear();
    _nodesExpanded = 0;
    _pathLength = 0;

    if (_gridType == 'maze') {
      _generateMaze();
    } else if (_gridType == 'walls') {
      _generateRandomWalls();
    }
  }

  void _generateMaze() {
    // Simple maze pattern
    for (int i = 2; i < _gridSize - 2; i += 2) {
      for (int j = 1; j < _gridSize - 1; j++) {
        _walls.add(Point(i, j));
      }
    }
    // Add some gaps
    final random = math.Random(42);
    _walls.removeWhere((p) => random.nextDouble() < 0.3);
  }

  void _generateRandomWalls() {
    final random = math.Random(42);
    for (int i = 0; i < _gridSize; i++) {
      for (int j = 0; j < _gridSize; j++) {
        if (random.nextDouble() < 0.25 &&
            Point(i, j) != _start &&
            Point(i, j) != _goal) {
          _walls.add(Point(i, j));
        }
      }
    }
  }

  Future<void> _runSearch() async {
    setState(() {
      _isSearching = true;
      _visited.clear();
      _frontier.clear();
      _path.clear();
      _nodesExpanded = 0;
      _pathLength = 0;
    });

    List<Point>? result;

    switch (_algorithm) {
      case 'bfs':
        result = await _bfs();
        break;
      case 'dfs':
        result = await _dfs();
        break;
      case 'astar':
        result = await _astar();
        break;
    }

    setState(() {
      _isSearching = false;
      _path = result ?? [];
      _pathLength = _path.length;
    });
  }

  Future<List<Point>?> _bfs() async {
    final queue = Queue<Point>();
    final parent = <Point, Point?>{};

    queue.add(_start);
    _visited.add(_start);
    parent[_start] = null;

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      _nodesExpanded++;

      setState(() => _frontier = Set.from(queue));
      await Future.delayed(const Duration(milliseconds: 50));

      if (current == _goal) {
        return _reconstructPath(parent, current);
      }

      for (var neighbor in _getNeighbors(current)) {
        if (!_visited.contains(neighbor) && !_walls.contains(neighbor)) {
          _visited.add(neighbor);
          parent[neighbor] = current;
          queue.add(neighbor);
        }
      }

      setState(() {});
    }

    return null;
  }

  Future<List<Point>?> _dfs() async {
    final stack = <Point>[];
    final parent = <Point, Point?>{};

    stack.add(_start);
    parent[_start] = null;

    while (stack.isNotEmpty) {
      final current = stack.removeLast();

      if (_visited.contains(current)) continue;

      _visited.add(current);
      _nodesExpanded++;

      setState(() => _frontier = Set.from(stack));
      await Future.delayed(const Duration(milliseconds: 50));

      if (current == _goal) {
        return _reconstructPath(parent, current);
      }

      for (var neighbor in _getNeighbors(current).reversed) {
        if (!_visited.contains(neighbor) && !_walls.contains(neighbor)) {
          parent[neighbor] = current;
          stack.add(neighbor);
        }
      }

      setState(() {});
    }

    return null;
  }

  Future<List<Point>?> _astar() async {
    final openSet = PriorityQueue<_AStarNode>();
    final gScore = <Point, double>{};
    final parent = <Point, Point?>{};

    gScore[_start] = 0;
    parent[_start] = null;
    openSet.add(_AStarNode(_start, 0, _heuristic(_start, _goal)));

    while (openSet.isNotEmpty) {
      final current = openSet.removeFirst();

      if (_visited.contains(current.point)) continue;

      _visited.add(current.point);
      _nodesExpanded++;

      setState(() => _frontier = openSet.map((n) => n.point).toSet());
      await Future.delayed(const Duration(milliseconds: 50));

      if (current.point == _goal) {
        return _reconstructPath(parent, current.point);
      }

      for (var neighbor in _getNeighbors(current.point)) {
        if (_visited.contains(neighbor) || _walls.contains(neighbor)) continue;

        final tentativeG = gScore[current.point]! + 1;

        if (!gScore.containsKey(neighbor) || tentativeG < gScore[neighbor]!) {
          gScore[neighbor] = tentativeG;
          parent[neighbor] = current.point;
          final f = tentativeG + _heuristic(neighbor, _goal);
          openSet.add(_AStarNode(neighbor, tentativeG, f));
        }
      }

      setState(() {});
    }

    return null;
  }

  List<Point> _getNeighbors(Point p) {
    final neighbors = <Point>[];
    final directions = [
      Point(0, 1), // right
      Point(1, 0), // down
      Point(0, -1), // left
      Point(-1, 0), // up
    ];

    for (var dir in directions) {
      final neighbor = Point(p.x + dir.x, p.y + dir.y);
      if (neighbor.x >= 0 &&
          neighbor.x < _gridSize &&
          neighbor.y >= 0 &&
          neighbor.y < _gridSize) {
        neighbors.add(neighbor);
      }
    }

    return neighbors;
  }

  double _heuristic(Point a, Point b) {
    // Manhattan distance
    return (a.x - b.x).abs() + (a.y - b.y).abs().toDouble();
  }

  List<Point> _reconstructPath(Map<Point, Point?> parent, Point current) {
    final path = <Point>[current];
    while (parent[current] != null) {
      current = parent[current]!;
      path.add(current);
    }
    return path.reversed.toList();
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
              _buildGrid(),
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
        color: const Color(0xFFFF7043).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPERIMENT AI-1 Â· SEARCH ALGORITHMS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE64A19),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Graph Search: BFS, DFS, and A*',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Visualize how different search algorithms explore a grid to find the shortest path.',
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
          'ALGORITHM',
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
              label: const Text('BFS (Breadth-First)'),
              selected: _algorithm == 'bfs',
              onSelected: _isSearching
                  ? null
                  : (_) => setState(() => _algorithm = 'bfs'),
            ),
            ChoiceChip(
              label: const Text('DFS (Depth-First)'),
              selected: _algorithm == 'dfs',
              onSelected: _isSearching
                  ? null
                  : (_) => setState(() => _algorithm = 'dfs'),
            ),
            ChoiceChip(
              label: const Text('A* (Heuristic)'),
              selected: _algorithm == 'astar',
              onSelected: _isSearching
                  ? null
                  : (_) => setState(() => _algorithm = 'astar'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'GRID TYPE',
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
            ActionChip(
              label: const Text('Empty Grid'),
              onPressed: _isSearching
                  ? null
                  : () {
                      setState(() {
                        _gridType = 'empty';
                        _initializeGrid();
                      });
                    },
            ),
            ActionChip(
              label: const Text('Maze'),
              onPressed: _isSearching
                  ? null
                  : () {
                      setState(() {
                        _gridType = 'maze';
                        _initializeGrid();
                      });
                    },
            ),
            ActionChip(
              label: const Text('Random Walls'),
              onPressed: _isSearching
                  ? null
                  : () {
                      setState(() {
                        _gridType = 'walls';
                        _initializeGrid();
                      });
                    },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _isSearching ? null : _runSearch,
              icon: _isSearching
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isSearching ? 'Searching...' : 'Run Search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE64A19),
                foregroundColor: Colors.white,
              ),
            ),
            OutlinedButton.icon(
              onPressed: _isSearching
                  ? null
                  : () => setState(() => _initializeGrid()),
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGrid() {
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
            'SEARCH VISUALIZATION',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: _GridPainter(
                gridSize: _gridSize,
                start: _start,
                goal: _goal,
                walls: _walls,
                visited: _visited,
                frontier: _frontier,
                path: _path,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegend(Colors.green, 'Start'),
              _buildLegend(Colors.red, 'Goal'),
              _buildLegend(Colors.black, 'Wall'),
              _buildLegend(Colors.lightBlue.shade100, 'Visited'),
              _buildLegend(Colors.yellow.shade200, 'Frontier'),
              _buildLegend(Colors.blue, 'Path'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard('Nodes Expanded', '$_nodesExpanded'),
        _buildStatCard('Path Length', '$_pathLength'),
        _buildStatCard('Visited Nodes', '${_visited.length}'),
      ],
    );
  }

  Widget _buildTheorySection() {
    final Map<String, String> descriptions = {
      'bfs':
          'BFS explores level by level, guaranteeing the shortest path in unweighted graphs. '
          'Uses a queue (FIFO). Time: O(V+E), Space: O(V).',
      'dfs':
          'DFS explores deeply before backtracking. Uses a stack (LIFO). '
          'Does NOT guarantee shortest path. Time: O(V+E), Space: O(V).',
      'astar':
          'A* uses a heuristic (Manhattan distance) to guide search toward the goal. '
          'Guarantees shortest path if heuristic is admissible. Time: O(b^d), Space: O(b^d).',
    };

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
            'ALGORITHM THEORY',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            descriptions[_algorithm]!,
            style: const TextStyle(fontSize: 13, height: 1.5),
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
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// Supporting classes
class Point {
  final int x;
  final int y;

  Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;
}

enum CellType { empty, wall, start, goal }

class _AStarNode implements Comparable<_AStarNode> {
  final Point point;
  final double g;
  final double f;

  _AStarNode(this.point, this.g, this.f);

  @override
  int compareTo(_AStarNode other) => f.compareTo(other.f);
}

class PriorityQueue<T extends Comparable> {
  final List<T> _heap = [];

  void add(T item) {
    _heap.add(item);
    _heap.sort();
  }

  T removeFirst() => _heap.removeAt(0);

  bool get isNotEmpty => _heap.isNotEmpty;

  Iterable<R> map<R>(R Function(T) f) => _heap.map(f);
}

class _GridPainter extends CustomPainter {
  final int gridSize;
  final Point start;
  final Point goal;
  final Set<Point> walls;
  final Set<Point> visited;
  final Set<Point> frontier;
  final List<Point> path;

  _GridPainter({
    required this.gridSize,
    required this.start,
    required this.goal,
    required this.walls,
    required this.visited,
    required this.frontier,
    required this.path,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / gridSize;

    // Draw grid cells
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        final point = Point(i, j);
        final rect = Rect.fromLTWH(
          j * cellSize,
          i * cellSize,
          cellSize,
          cellSize,
        );

        Color color = Colors.white;
        if (walls.contains(point)) {
          color = Colors.black;
        } else if (point == start) {
          color = Colors.green;
        } else if (point == goal) {
          color = Colors.red;
        } else if (path.contains(point)) {
          color = Colors.blue;
        } else if (frontier.contains(point)) {
          color = Colors.yellow.shade200;
        } else if (visited.contains(point)) {
          color = Colors.lightBlue.shade100;
        }

        canvas.drawRect(rect, Paint()..color = color);
        canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.grey.shade300
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
