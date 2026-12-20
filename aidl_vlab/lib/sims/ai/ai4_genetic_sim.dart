import 'package:flutter/material.dart';

import 'dart:math' as math;

/// AI-4: Genetic Algorithm and Traveling Salesperson Problem
///
/// Solve TSP using genetic algorithm with selection, crossover, and mutation
class Ai4GeneticSim extends StatefulWidget {
  const Ai4GeneticSim({super.key});

  @override
  State<Ai4GeneticSim> createState() => _Ai4GeneticSimState();
}

class City {
  final String name;
  final double x;
  final double y;

  City(this.name, this.x, this.y);
}

class Individual {
  List<int> route;
  double fitness = 0;

  Individual(this.route);
}

class _Ai4GeneticSimState extends State<Ai4GeneticSim> {
  List<City> _cities = [];
  int _populationSize = 50;
  double _mutationRate = 0.01;
  double _crossoverRate = 0.7;
  int _generation = 0;
  List<Individual> _population = [];
  Individual? _bestIndividual;
  List<double> _fitnessHistory = [];

  @override
  void initState() {
    super.initState();
    _initializeCities();
    _initializePopulation();
  }

  void _initializeCities() {
    final random = math.Random();
    _cities = List.generate(
      6,
      (i) => City(
        String.fromCharCode(65 + i),
        random.nextDouble() * 300 + 50,
        random.nextDouble() * 300 + 50,
      ),
    );
  }

  void _initializePopulation() {
    final random = math.Random();
    _population = List.generate(_populationSize, (_) {
      final route = List.generate(_cities.length, (i) => i)..shuffle(random);
      return Individual(route);
    });
    _evaluateFitness();
    setState(() {
      _generation = 0;
      _fitnessHistory.clear();
    });
  }

  double _calculateDistance(List<int> route) {
    double total = 0;
    for (var i = 0; i < route.length; i++) {
      final from = _cities[route[i]];
      final to = _cities[route[(i + 1) % route.length]];
      total += math.sqrt(
        math.pow(from.x - to.x, 2) + math.pow(from.y - to.y, 2),
      );
    }
    return total;
  }

  void _evaluateFitness() {
    for (var individual in _population) {
      final distance = _calculateDistance(individual.route);
      individual.fitness = 1 / (1 + distance);
    }
    _population.sort((a, b) => b.fitness.compareTo(a.fitness));
    _bestIndividual = _population.first;
    _fitnessHistory.add(_bestIndividual!.fitness);
  }

  Individual _selectParent() {
    // Tournament selection
    final random = math.Random();
    final tournament = List.generate(
      5,
      (_) => _population[random.nextInt(_population.length)],
    );
    tournament.sort((a, b) => b.fitness.compareTo(a.fitness));
    return tournament.first;
  }

  List<int> _crossover(List<int> parent1, List<int> parent2) {
    final random = math.Random();
    final start = random.nextInt(parent1.length);
    final end = start + random.nextInt(parent1.length - start) + 1;

    final child = List<int>.filled(parent1.length, -1);
    for (var i = start; i < end; i++) {
      child[i] = parent1[i];
    }

    var index = end;
    for (var gene in parent2) {
      if (!child.contains(gene)) {
        child[index % child.length] = gene;
        index++;
      }
    }
    return child;
  }

  void _mutate(List<int> route) {
    final random = math.Random();
    if (random.nextDouble() < _mutationRate) {
      final i = random.nextInt(route.length);
      final j = random.nextInt(route.length);
      final temp = route[i];
      route[i] = route[j];
      route[j] = temp;
    }
  }

  void _evolveGeneration() {
    final random = math.Random();
    final newPopulation = <Individual>[];

    // Elitism: keep best individuals
    newPopulation.addAll(_population.take(2));

    while (newPopulation.length < _populationSize) {
      final parent1 = _selectParent();
      final parent2 = _selectParent();

      List<int> child;
      if (random.nextDouble() < _crossoverRate) {
        child = _crossover(parent1.route, parent2.route);
      } else {
        child = List.from(parent1.route);
      }

      _mutate(child);
      newPopulation.add(Individual(child));
    }

    _population = newPopulation;
    _evaluateFitness();
    setState(() => _generation++);
  }

  void _evolveMultiple() {
    for (var i = 0; i < 10; i++) {
      _evolveGeneration();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildParameters(),
              const SizedBox(height: 16),
              _buildControls(),
              const SizedBox(height: 16),
              _buildTSPVisualization(),
              const SizedBox(height: 16),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParameters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GA Parameters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Population Size: $_populationSize'),
            Slider(
              value: _populationSize.toDouble(),
              min: 20,
              max: 100,
              divisions: 8,
              onChanged: (value) {
                setState(() => _populationSize = value.toInt());
                _initializePopulation();
              },
            ),
            Text('Mutation Rate: ${(_mutationRate * 100).toStringAsFixed(0)}%'),
            Slider(
              value: _mutationRate,
              min: 0.01,
              max: 0.1,
              onChanged: (value) => setState(() => _mutationRate = value),
            ),
            Text(
              'Crossover Rate: ${(_crossoverRate * 100).toStringAsFixed(0)}%',
            ),
            Slider(
              value: _crossoverRate,
              min: 0.5,
              max: 1.0,
              onChanged: (value) => setState(() => _crossoverRate = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    final bestDistance = _bestIndividual != null
        ? _calculateDistance(_bestIndividual!.route)
        : 0.0;

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Evolution',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _evolveGeneration,
                  child: const Text('Evolve 1 Gen'),
                ),
                ElevatedButton(
                  onPressed: _evolveMultiple,
                  child: const Text('Evolve 10 Gens'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _initializeCities();
                    _initializePopulation();
                  },
                  child: const Text('New Problem'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Generation: $_generation',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Best Distance: ${bestDistance.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Best Fitness: ${_bestIndividual?.fitness.toStringAsFixed(4) ?? "0"}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTSPVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Best Route',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 400,
              child: CustomPaint(
                painter: _TSPPainter(
                  cities: _cities,
                  route: _bestIndividual?.route,
                ),
                size: const Size(double.infinity, 400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Genetic Algorithm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('â€¢ Population-based optimization'),
            const Text('â€¢ Selection: tournament selection'),
            const Text('â€¢ Crossover: ordered crossover (OX)'),
            const Text('â€¢ Mutation: swap mutation'),
            const Text('â€¢ Elitism: preserve best solutions'),
            const Text('â€¢ Fitness: 1 / (1 + distance)'),
          ],
        ),
      ),
    );
  }
}

class _TSPPainter extends CustomPainter {
  final List<City> cities;
  final List<int>? route;

  _TSPPainter({required this.cities, this.route});

  @override
  void paint(Canvas canvas, Size size) {
    if (route == null) return;

    // Draw route
    final routePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2;

    for (var i = 0; i < route!.length; i++) {
      final from = cities[route![i]];
      final to = cities[route![(i + 1) % route!.length]];
      canvas.drawLine(Offset(from.x, from.y), Offset(to.x, to.y), routePaint);
    }

    // Draw cities
    for (var city in cities) {
      final paint = Paint()
        ..color = Colors.red
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(city.x, city.y), 10, paint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(city.x, city.y), 10, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: city.name,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(city.x - textPainter.width / 2, city.y + 15),
      );
    }
  }

  @override
  bool shouldRepaint(_TSPPainter oldDelegate) => true;
}
