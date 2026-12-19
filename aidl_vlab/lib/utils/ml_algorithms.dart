import 'dart:math' as math;

/// Shared machine learning algorithms and utilities
/// 
/// This file contains common ML algorithms used across multiple simulations.

class Point2D {
  final int id;
  final double x;
  final double y;
  final int label;
  final int cluster;

  Point2D(
    this.x,
    this.y, {
    this.id = 0,
    this.label = 0,
    this.cluster = -1,
  });

  Point2D.named({
    this.id = 0,
    required this.x,
    required this.y,
    this.label = 0,
    this.cluster = -1,
  });

  @override
  String toString() => 'Point($x, $y, id: $id, label: $label, cluster: $cluster)';
}

/// K-Nearest Neighbors classifier
class KNN {
  final List<Point2D> trainingData;
  final int k;
  final String metric; // 'euclidean' or 'manhattan'

  KNN(this.trainingData, this.k, {this.metric = 'euclidean'});

  double _distance(Point2D p1, Point2D p2) {
    if (metric == 'manhattan') {
      return (p1.x - p2.x).abs() + (p1.y - p2.y).abs();
    }
    // euclidean
    return math.sqrt(math.pow(p1.x - p2.x, 2) + math.pow(p1.y - p2.y, 2));
  }

  ClassificationResult classify(Point2D query) {
    if (trainingData.isEmpty) {
      return ClassificationResult(0, []);
    }

    // Calculate distances
    final distances = trainingData.map((point) {
      return _DistancePoint(point, _distance(query, point));
    }).toList();

    // Sort by distance
    distances.sort((a, b) => a.distance.compareTo(b.distance));

    // Get k nearest neighbors
    final neighbors = distances.take(k).map((dp) => dp.point).toList();

    // Vote
    final votes = <int, int>{};
    for (var neighbor in neighbors) {
      votes[neighbor.label] = (votes[neighbor.label] ?? 0) + 1;
    }

    // Get label with most votes
    var maxVotes = 0;
    var predictedLabel = 0;
    votes.forEach((label, count) {
      if (count > maxVotes) {
        maxVotes = count;
        predictedLabel = label;
      }
    });

    return ClassificationResult(predictedLabel, neighbors);
  }

  double accuracy(List<Point2D> testData) {
    if (testData.isEmpty) return 0.0;
    
    var correct = 0;
    for (var point in testData) {
      final result = classify(point);
      if (result.label == point.label) {
        correct++;
      }
    }
    return correct / testData.length;
  }
}

class _DistancePoint {
  final Point2D point;
  final double distance;
  _DistancePoint(this.point, this.distance);
}

class ClassificationResult {
  final int label;
  final List<Point2D> neighbors;
  ClassificationResult(this.label, this.neighbors);
}

/// K-Means clustering algorithm
class KMeans {
  final int k;
  final int maxIterations;
  final math.Random random;

  List<Point2D> centroids = [];
  List<int> assignments = [];
  List<double> inertiaHistory = [];

  KMeans(this.k, {this.maxIterations = 100, int? seed})
      : random = math.Random(seed);

  void fit(List<Point2D> data, {String initMethod = 'random'}) {
    if (data.isEmpty || k <= 0) return;

    // Initialize centroids
    centroids = _initializeCentroids(data, initMethod);
    assignments = List<int>.filled(data.length, 0);
    inertiaHistory = [];

    // Iterate
    for (var iter = 0; iter < maxIterations; iter++) {
      // Assign points to nearest centroid
      var changed = false;
      for (var i = 0; i < data.length; i++) {
        final point = data[i];
        var minDist = double.infinity;
        var bestCluster = 0;

        for (var j = 0; j < centroids.length; j++) {
          final dist = _euclideanDistance(point, centroids[j]);
          if (dist < minDist) {
            minDist = dist;
            bestCluster = j;
          }
        }

        if (assignments[i] != bestCluster) {
          changed = true;
          assignments[i] = bestCluster;
        }
      }

      // Calculate inertia
      final inertia = _calculateInertia(data);
      inertiaHistory.add(inertia);

      // Update centroids
      _updateCentroids(data);

      // Check convergence
      if (!changed) break;
    }
  }

  List<Point2D> _initializeCentroids(List<Point2D> data, String method) {
    if (method == 'random') {
      final shuffled = List<Point2D>.from(data)..shuffle(random);
      return shuffled.take(k).toList();
    } else if (method == 'kmeans++') {
      return _kMeansPlusPlusInit(data);
    }
    // Default: first k points
    return data.take(k).toList();
  }

  List<Point2D> _kMeansPlusPlusInit(List<Point2D> data) {
    final centroids = <Point2D>[];
    
    // Choose first centroid randomly
    centroids.add(data[random.nextInt(data.length)]);

    // Choose remaining centroids
    while (centroids.length < k) {
      final distances = data.map((point) {
        var minDist = double.infinity;
        for (var centroid in centroids) {
          final dist = _euclideanDistance(point, centroid);
          if (dist < minDist) minDist = dist;
        }
        return minDist;
      }).toList();

      // Convert distances to probabilities
      final sumDist = distances.fold<double>(0, (sum, d) => sum + d);
      if (sumDist == 0) break;

      var rand = random.nextDouble() * sumDist;
      for (var i = 0; i < data.length; i++) {
        rand -= distances[i];
        if (rand <= 0) {
          centroids.add(data[i]);
          break;
        }
      }
    }

    return centroids;
  }

  void _updateCentroids(List<Point2D> data) {
    final newCentroids = <Point2D>[];
    
    for (var cluster = 0; cluster < k; cluster++) {
      final clusterPoints = <Point2D>[];
      for (var i = 0; i < data.length; i++) {
        if (assignments[i] == cluster) {
          clusterPoints.add(data[i]);
        }
      }

      if (clusterPoints.isEmpty) {
        // Keep old centroid if no points assigned
        if (cluster < centroids.length) {
          newCentroids.add(centroids[cluster]);
        } else {
          newCentroids.add(Point2D(0, 0));
        }
      } else {
        final avgX = clusterPoints.fold<double>(0, (sum, p) => sum + p.x) / clusterPoints.length;
        final avgY = clusterPoints.fold<double>(0, (sum, p) => sum + p.y) / clusterPoints.length;
        newCentroids.add(Point2D(avgX, avgY));
      }
    }

    centroids = newCentroids;
  }

  double _calculateInertia(List<Point2D> data) {
    var inertia = 0.0;
    for (var i = 0; i < data.length; i++) {
      final dist = _euclideanDistance(data[i], centroids[assignments[i]]);
      inertia += dist * dist;
    }
    return inertia;
  }

  double _euclideanDistance(Point2D p1, Point2D p2) {
    return math.sqrt(math.pow(p1.x - p2.x, 2) + math.pow(p1.y - p2.y, 2));
  }
}

/// Generate sample datasets for ML demos
class DatasetGenerator {
  final math.Random random;

  DatasetGenerator({int? seed}) : random = math.Random(seed);

  static double normalRandom(math.Random random) {
    final u1 = random.nextDouble();
    final u2 = random.nextDouble();
    return math.sqrt(-2.0 * math.log(u1 <= 0 ? 1e-9 : u1)) * math.cos(2.0 * math.pi * u2);
  }

  /// Generate a 2-class classification dataset with two moons pattern
  List<Point2D> generateMoons(int samplesPerClass, double noise) {
    final points = <Point2D>[];

    for (var i = 0; i < samplesPerClass; i++) {
      final t = i / samplesPerClass * math.pi;
      
      // Upper moon (class 0)
      final x1 = math.cos(t);
      final y1 = math.sin(t);
      points.add(Point2D(
        x1 + (random.nextDouble() - 0.5) * noise,
        y1 + (random.nextDouble() - 0.5) * noise,
        label: 0,
      ));

      // Lower moon (class 1)
      final x2 = 1 - math.cos(t);
      final y2 = 0.5 - math.sin(t);
      points.add(Point2D(
        x2 + (random.nextDouble() - 0.5) * noise,
        y2 + (random.nextDouble() - 0.5) * noise,
        label: 1,
      ));
    }

    return points;
  }

  /// Generate a 2-class classification dataset with circular pattern
  List<Point2D> generateCircles(int samplesPerClass, double noise) {
    final points = <Point2D>[];

    for (var i = 0; i < samplesPerClass; i++) {
      final angle = 2 * math.pi * i / samplesPerClass;
      
      // Inner circle (class 0)
      final r1 = 0.5 + (random.nextDouble() - 0.5) * noise;
      points.add(Point2D(
        r1 * math.cos(angle),
        r1 * math.sin(angle),
        label: 0,
      ));

      // Outer circle (class 1)
      final r2 = 1.5 + (random.nextDouble() - 0.5) * noise;
      points.add(Point2D(
        r2 * math.cos(angle),
        r2 * math.sin(angle),
        label: 1,
      ));
    }

    return points;
  }

  /// Generate random clustered data
  List<Point2D> generateClusters(int numClusters, int pointsPerCluster, double spread) {
    final points = <Point2D>[];
    
    // Generate cluster centers
    for (var c = 0; c < numClusters; c++) {
      final centerX = (random.nextDouble() - 0.5) * 4;
      final centerY = (random.nextDouble() - 0.5) * 4;
      
      // Generate points around center
      for (var i = 0; i < pointsPerCluster; i++) {
        points.add(Point2D(
          centerX + (random.nextDouble() - 0.5) * spread,
          centerY + (random.nextDouble() - 0.5) * spread,
        ));
      }
    }

    return points;
  }

  /// Generate linearly separable 2-class data
  List<Point2D> generateLinear(int samplesPerClass, double noise) {
    final points = <Point2D>[];

    for (var i = 0; i < samplesPerClass; i++) {
      // Class 0: left side
      points.add(Point2D(
        (random.nextDouble() - 1) * 2 + (random.nextDouble() - 0.5) * noise,
        (random.nextDouble() - 0.5) * 2 + (random.nextDouble() - 0.5) * noise,
        label: 0,
      ));

      // Class 1: right side
      points.add(Point2D(
        random.nextDouble() * 2 + (random.nextDouble() - 0.5) * noise,
        (random.nextDouble() - 0.5) * 2 + (random.nextDouble() - 0.5) * noise,
        label: 1,
      ));
    }

    return points;
  }
}

/// Split data into training and testing sets
class DataSplitter {
  final math.Random random;

  DataSplitter({int? seed}) : random = math.Random(seed);

  Map<String, List<Point2D>> trainTestSplit(
    List<Point2D> data,
    double trainRatio,
  ) {
    final shuffled = List<Point2D>.from(data)..shuffle(random);
    final trainSize = (data.length * trainRatio).round();
    
    return {
      'train': shuffled.sublist(0, trainSize),
      'test': shuffled.sublist(trainSize),
    };
  }
}
