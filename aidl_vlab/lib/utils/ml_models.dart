import 'dart:math';

// ============================================================================
// PCA (Principal Component Analysis)
// ============================================================================

class PCAResult {
  final List<double> mean;
  final List<List<double>> covariance;
  final List<double> eigenvalues;
  final List<List<double>> eigenvectors;
  final List<double> explainedVariance;

  PCAResult({
    required this.mean,
    required this.covariance,
    required this.eigenvalues,
    required this.eigenvectors,
    required this.explainedVariance,
  });
}

class PCA {
  static PCAResult fit(List<List<double>> data) {
    final n = data.length;
    final dim = data[0].length;

    // Calculate mean
    final mean = List.generate(dim, (i) {
      return data.map((point) => point[i]).reduce((a, b) => a + b) / n;
    });

    // Calculate covariance matrix
    final cov = List.generate(dim, (_) => List.filled(dim, 0.0));
    for (var point in data) {
      for (var i = 0; i < dim; i++) {
        for (var j = 0; j < dim; j++) {
          cov[i][j] += (point[i] - mean[i]) * (point[j] - mean[j]);
        }
      }
    }
    for (var i = 0; i < dim; i++) {
      for (var j = 0; j < dim; j++) {
        cov[i][j] /= (n - 1);
      }
    }

    // For 2D, calculate eigenvalues and eigenvectors analytically
    if (dim == 2) {
      final a = cov[0][0];
      final b = cov[0][1];
      final d = cov[1][1];
      final root = sqrt((a - d) * (a - d) + 4 * b * b);

      final eigenvalues = [
        max(0.0, (a + d + root) / 2),
        max(0.0, (a + d - root) / 2),
      ];

      List<double> first;
      if (b.abs() > 1e-10) {
        final raw = [eigenvalues[0] - d, b];
        final length = sqrt(raw[0] * raw[0] + raw[1] * raw[1]);
        first = [raw[0] / length, raw[1] / length];
      } else {
        first = a >= d ? [1.0, 0.0] : [0.0, 1.0];
      }

      final second = [-first[1], first[0]];

      final totalVariance = eigenvalues[0] + eigenvalues[1];
      final explained = totalVariance > 0
          ? eigenvalues.map((v) => v / totalVariance).toList()
          : [0.5, 0.5];

      return PCAResult(
        mean: mean,
        covariance: cov,
        eigenvalues: eigenvalues,
        eigenvectors: [first, second],
        explainedVariance: explained,
      );
    }

    throw UnimplementedError('PCA for dimensions > 2 not implemented');
  }

  static List<double> transform(
      List<double> point, List<double> mean, List<double> eigenvector) {
    final centered =
        List.generate(point.length, (i) => point[i] - mean[i]);
    final score = _dot(centered, eigenvector);
    return List.generate(
        mean.length, (i) => mean[i] + score * eigenvector[i]);
  }

  static double _dot(List<double> a, List<double> b) {
    return List.generate(a.length, (i) => a[i] * b[i])
        .reduce((sum, v) => sum + v);
  }
}

// ============================================================================
// Logistic Regression
// ============================================================================

class LogisticRegression {
  List<double> weights = [];
  double bias = 0.0;

  static double sigmoid(double z) {
    return 1 / (1 + exp(-z));
  }

  void fit(List<List<double>> X, List<int> y,
      {double learningRate = 0.1, int epochs = 100}) {
    final n = X.length;
    final dim = X[0].length;

    weights = List.filled(dim, 0.0);
    bias = 0.0;

    for (var epoch = 0; epoch < epochs; epoch++) {
      for (var i = 0; i < n; i++) {
        final z = _dot(weights, X[i]) + bias;
        final prediction = sigmoid(z);
        final error = prediction - y[i];

        for (var j = 0; j < dim; j++) {
          weights[j] -= learningRate * error * X[i][j];
        }
        bias -= learningRate * error;
      }
    }
  }

  double predict(List<double> x) {
    final z = _dot(weights, x) + bias;
    return sigmoid(z);
  }

  int predictClass(List<double> x, {double threshold = 0.5}) {
    return predict(x) >= threshold ? 1 : 0;
  }

  static double _dot(List<double> a, List<double> b) {
    return List.generate(a.length, (i) => a[i] * b[i])
        .reduce((sum, v) => sum + v);
  }
}

// ============================================================================
// Support Vector Machine (Simple Linear SVM)
// ============================================================================

class SVM {
  List<double> weights = [];
  double bias = 0.0;

  void fit(List<List<double>> X, List<int> y,
      {double learningRate = 0.001,
      int epochs = 1000,
      double lambda = 0.01}) {
    final n = X.length;
    final dim = X[0].length;

    weights = List.filled(dim, 0.0);
    bias = 0.0;

    // Convert labels 0/1 to -1/+1
    final yTransformed = y.map((label) => label == 0 ? -1 : 1).toList();

    for (var epoch = 0; epoch < epochs; epoch++) {
      for (var i = 0; i < n; i++) {
        final condition =
            yTransformed[i] * (_dot(weights, X[i]) + bias) >= 1;

        if (condition) {
          // Correct classification
          for (var j = 0; j < dim; j++) {
            weights[j] -= learningRate * (2 * lambda * weights[j]);
          }
        } else {
          // Misclassification
          for (var j = 0; j < dim; j++) {
            weights[j] -= learningRate *
                (2 * lambda * weights[j] - yTransformed[i] * X[i][j]);
          }
          bias -= learningRate * yTransformed[i];
        }
      }
    }
  }

  int predict(List<double> x) {
    final score = _dot(weights, x) + bias;
    return score >= 0 ? 1 : 0;
  }

  static double _dot(List<double> a, List<double> b) {
    return List.generate(a.length, (i) => a[i] * b[i])
        .reduce((sum, v) => sum + v);
  }
}

// ============================================================================
// Random Forest (Simplified)
// ============================================================================

class RandomForestClassifier {
  final List<DecisionTreeNode> trees = [];
  final int nTrees;
  final int maxDepth;
  final int minSamplesLeaf;

  RandomForestClassifier({
    this.nTrees = 10,
    this.maxDepth = 5,
    this.minSamplesLeaf = 2,
  });

  void fit(List<List<double>> X, List<int> y, Random random) {
    trees.clear();

    for (var i = 0; i < nTrees; i++) {
      // Bootstrap sampling
      final bootstrap = _bootstrapSample(X, y, random);
      final bootX = bootstrap['X'] as List<List<double>>;
      final bootY = bootstrap['y'] as List<int>;
      final tree = _buildTree(bootX, bootY, 0, random);
      trees.add(tree);
    }
  }

  int predict(List<double> x) {
    final votes = trees.map((tree) => _predictTree(tree, x)).toList();
    final count0 = votes.where((v) => v == 0).length;
    final count1 = votes.where((v) => v == 1).length;
    return count1 > count0 ? 1 : 0;
  }

  Map<String, List<dynamic>> _bootstrapSample(
      List<List<double>> X, List<int> y, Random random) {
    final n = X.length;
    final bootX = <List<double>>[];
    final bootY = <int>[];

    for (var i = 0; i < n; i++) {
      final idx = random.nextInt(n);
      bootX.add(X[idx]);
      bootY.add(y[idx]);
    }

    return {'X': bootX, 'y': bootY};
  }

  DecisionTreeNode _buildTree(List<List<double>> X, List<int> y,
      int depth, Random random) {
    final classCounts = [
      y.where((label) => label == 0).length,
      y.where((label) => label == 1).length
    ];
    final predictedClass = classCounts[1] > classCounts[0] ? 1 : 0;

    final node = DecisionTreeNode(
      depth: depth,
      sampleCount: X.length,
      predictedClass: predictedClass,
    );

    if (depth >= maxDepth ||
        classCounts[0] == 0 ||
        classCounts[1] == 0 ||
        X.length < minSamplesLeaf * 2) {
      return node;
    }

    // Find best split
    double bestGain = 0;
    int? bestFeature;
    double? bestThreshold;

    final features = List.generate(X[0].length, (i) => i);
    features.shuffle(random);
    final numFeatures = sqrt(X[0].length).ceil();

    for (var f = 0; f < min(numFeatures, features.length); f++) {
      final feature = features[f];

      for (var i = 0; i < X.length; i++) {
        final threshold = X[i][feature];

        final leftY = <int>[];
        final rightY = <int>[];

        for (var j = 0; j < X.length; j++) {
          if (X[j][feature] <= threshold) {
            leftY.add(y[j]);
          } else {
            rightY.add(y[j]);
          }
        }

        if (leftY.length < minSamplesLeaf ||
            rightY.length < minSamplesLeaf) {
          continue;
        }

        final gain = _informationGain(y, leftY, rightY);
        if (gain > bestGain) {
          bestGain = gain;
          bestFeature = feature;
          bestThreshold = threshold;
        }
      }
    }

    if (bestFeature == null) return node;

    final leftX = <List<double>>[];
    final leftY = <int>[];
    final rightX = <List<double>>[];
    final rightY = <int>[];

    for (var i = 0; i < X.length; i++) {
      if (X[i][bestFeature] <= bestThreshold!) {
        leftX.add(X[i]);
        leftY.add(y[i]);
      } else {
        rightX.add(X[i]);
        rightY.add(y[i]);
      }
    }

    node.feature = bestFeature;
    node.threshold = bestThreshold;
    node.left = _buildTree(leftX, leftY, depth + 1, random);
    node.right = _buildTree(rightX, rightY, depth + 1, random);

    return node;
  }

  int _predictTree(DecisionTreeNode node, List<double> x) {
    if (node.left == null || node.right == null) {
      return node.predictedClass;
    }

    if (x[node.feature!] <= node.threshold!) {
      return _predictTree(node.left!, x);
    } else {
      return _predictTree(node.right!, x);
    }
  }

  double _informationGain(
      List<int> parent, List<int> left, List<int> right) {
    final pEntropy = _entropy(parent);
    final leftWeight = left.length / parent.length;
    final rightWeight = right.length / parent.length;
    return pEntropy -
        (leftWeight * _entropy(left) + rightWeight * _entropy(right));
  }

  double _entropy(List<int> labels) {
    if (labels.isEmpty) return 0;

    final count0 = labels.where((l) => l == 0).length;
    final count1 = labels.where((l) => l == 1).length;
    final total = labels.length;

    final p0 = count0 / total;
    final p1 = count1 / total;

    if (p0 == 0 || p1 == 0) return 0;

    return -(p0 * log(p0) / ln2 + p1 * log(p1) / ln2);
  }
}

class DecisionTreeNode {
  final int depth;
  final int sampleCount;
  final int predictedClass;
  int? feature;
  double? threshold;
  DecisionTreeNode? left;
  DecisionTreeNode? right;

  DecisionTreeNode({
    required this.depth,
    required this.sampleCount,
    required this.predictedClass,
  });
}

// ============================================================================
// Anomaly Detection (Isolation Forest Concept)
// ============================================================================

class AnomalyDetector {
  static List<double> computeAnomalyScores(List<List<double>> data) {
    final scores = <double>[];

    for (var point in data) {
      // Simple distance-based anomaly score
      var totalDist = 0.0;
      for (var other in data) {
        if (identical(point, other)) continue;
        totalDist += _euclideanDistance(point, other);
      }
      scores.add(totalDist / (data.length - 1));
    }

    // Normalize scores
    final maxScore = scores.reduce(max);
    final minScore = scores.reduce(min);
    final range = maxScore - minScore;

    if (range == 0) return List.filled(scores.length, 0.5);

    return scores
        .map((s) => (s - minScore) / range)
        .toList();
  }

  static double _euclideanDistance(List<double> a, List<double> b) {
    return sqrt(List.generate(
            a.length, (i) => pow(a[i] - b[i], 2).toDouble())
        .reduce((sum, v) => sum + v));
  }
}

// ============================================================================
// Missing Data Imputation
// ============================================================================

class Imputer {
  static List<List<double?>> meanImputation(
      List<List<double?>> data) {
    final numFeatures = data[0].length;
    final means = <double>[];

    for (var col = 0; col < numFeatures; col++) {
      final values =
          data.map((row) => row[col]).whereType<double>().toList();
      means.add(values.isEmpty
          ? 0.0
          : values.reduce((a, b) => a + b) / values.length);
    }

    return data.map((row) {
      return List.generate(numFeatures, (col) {
        return row[col] ?? means[col];
      });
    }).toList();
  }

  static List<List<double?>> knnImputation(
      List<List<double?>> data, int k) {
    final imputed = data.map((row) => List<double?>.from(row)).toList();

    for (var i = 0; i < data.length; i++) {
      final row = data[i];
      final missingIndices = <int>[];

      for (var j = 0; j < row.length; j++) {
        if (row[j] == null) missingIndices.add(j);
      }

      if (missingIndices.isEmpty) continue;

      // Find k nearest neighbors with complete data
      final neighbors = <MapEntry<int, double>>[];

      for (var j = 0; j < data.length; j++) {
        if (i == j) continue;

        final otherRow = data[j];
        if (otherRow.any((v) => v == null)) continue;

        // Calculate distance on available features
        var dist = 0.0;
        var count = 0;

        for (var col = 0; col < row.length; col++) {
          if (row[col] != null && otherRow[col] != null) {
            dist += pow(row[col]! - otherRow[col]!, 2).toDouble();
            count++;
          }
        }

        if (count > 0) {
          neighbors.add(MapEntry(j, sqrt(dist)));
        }
      }

      neighbors.sort((a, b) => a.value.compareTo(b.value));
      final topK = neighbors.take(min(k, neighbors.length)).toList();

      // Impute missing values
      for (var col in missingIndices) {
        final values =
            topK.map((e) => data[e.key][col]!).toList();
        imputed[i][col] =
            values.reduce((a, b) => a + b) / values.length;
      }
    }

    return imputed;
  }
}

// ============================================================================
// Ensemble Learning (Simple Voting)
// ============================================================================

class EnsembleClassifier {
  final List<Function(List<double>)> models = [];

  void addModel(Function(List<double>) predictor) {
    models.add(predictor);
  }

  int predictVoting(List<double> x) {
    final predictions = models.map((model) => model(x) as int).toList();
    final count1 = predictions.where((p) => p == 1).length;
    return count1 > predictions.length / 2 ? 1 : 0;
  }

  double predictAveraging(List<double> x) {
    final predictions =
        models.map((model) => model(x) as double).toList();
    return predictions.reduce((a, b) => a + b) / predictions.length;
  }
}
