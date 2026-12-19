import 'dart:math';

enum Criterion { gini, entropy }

class Sample {
  final int id;
  final double x;
  final double y;
  final int label; // 0 or 1

  Sample(this.id, this.x, this.y, this.label);
}

class TreeNode {
  final int depth;
  final int sampleCount;
  final List<int> classCounts; // [count0, count1]
  final int predictedClass;
  int? feature; // 0 (x) or 1 (y)
  double? threshold;
  TreeNode? left;
  TreeNode? right;

  TreeNode({
    required this.depth,
    required this.sampleCount,
    required this.classCounts,
    required this.predictedClass,
    this.feature,
    this.threshold,
    this.left,
    this.right,
  });

  bool get isLeaf => left == null || right == null;
}

class DatasetGenerator {
  static List<Sample> createTwoMoons(double noise, int seed) {
    final random = Random(seed);
    final samples = <Sample>[];
    const samplesPerClass = 80;

    // Class 0: upper arc
    for (int i = 0; i < samplesPerClass; i++) {
      final angle = (pi * i) / (samplesPerClass - 1);
      final nx = _normalRandom(random) * noise;
      final ny = _normalRandom(random) * noise;
      samples.add(Sample(
        i,
        cos(angle) + nx,
        sin(angle) + ny,
        0,
      ));
    }

    // Class 1: lower arc
    for (int i = 0; i < samplesPerClass; i++) {
      final angle = (pi * i) / (samplesPerClass - 1);
      final nx = _normalRandom(random) * noise;
      final ny = _normalRandom(random) * noise;
      samples.add(Sample(
        samplesPerClass + i,
        1 - cos(angle) + nx,
        0.5 - sin(angle) + ny,
        1,
      ));
    }

    return samples;
  }

  static double _normalRandom(Random random) {
    final u1 = max(random.nextDouble(), 1e-10);
    final u2 = random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }

  static Map<String, List<Sample>> splitDataset(
    List<Sample> samples, {
    double testRatio = 0.25,
    int seed = 90210,
  }) {
    final random = Random(seed);
    final train = <Sample>[];
    final test = <Sample>[];

    for (final label in [0, 1]) {
      final classSamples =
          samples.where((s) => s.label == label).toList();

      // Shuffle
      for (int i = classSamples.length - 1; i > 0; i--) {
        final j = random.nextInt(i + 1);
        final temp = classSamples[i];
        classSamples[i] = classSamples[j];
        classSamples[j] = temp;
      }

      final testCount = (classSamples.length * testRatio).floor();
      test.addAll(classSamples.sublist(0, testCount));
      train.addAll(classSamples.sublist(testCount));
    }

    return {'train': train, 'test': test};
  }
}

class DecisionTreeClassifier {
  static TreeNode train(
    List<Sample> samples,
    int maxDepth,
    int minSamplesLeaf,
    Criterion criterion,
  ) {
    return _grow(samples, 0, maxDepth, minSamplesLeaf, criterion);
  }

  static TreeNode _grow(
    List<Sample> samples,
    int depth,
    int maxDepth,
    int minSamplesLeaf,
    Criterion criterion,
  ) {
    final classCounts = _countLabels(samples);
    final predictedClass = classCounts[1] > classCounts[0] ? 1 : 0;

    final node = TreeNode(
      depth: depth,
      sampleCount: samples.length,
      classCounts: classCounts,
      predictedClass: predictedClass,
    );

    // Stop conditions
    if (depth >= maxDepth ||
        classCounts[0] == 0 ||
        classCounts[1] == 0 ||
        samples.length < minSamplesLeaf * 2) {
      return node;
    }

    final parentImpurity = _impurity(classCounts, criterion);
    double bestGain = 0;
    int? bestFeature;
    double? bestThreshold;

    // Try both features (x and y)
    for (final feature in [0, 1]) {
      final sorted = List<Sample>.from(samples)
        ..sort((a, b) {
          final aVal = feature == 0 ? a.x : a.y;
          final bVal = feature == 0 ? b.x : b.y;
          final diff = aVal.compareTo(bVal);
          return diff != 0 ? diff : a.id.compareTo(b.id);
        });

      final leftCounts = [0, 0];

      for (int i = 0; i < sorted.length - 1; i++) {
        leftCounts[sorted[i].label]++;
        final leftSize = i + 1;
        final rightSize = sorted.length - leftSize;

        if (leftSize < minSamplesLeaf || rightSize < minSamplesLeaf) {
          continue;
        }

        final currentVal = feature == 0 ? sorted[i].x : sorted[i].y;
        final nextVal = feature == 0 ? sorted[i + 1].x : sorted[i + 1].y;

        if (currentVal == nextVal) continue;

        final rightCounts = [
          classCounts[0] - leftCounts[0],
          classCounts[1] - leftCounts[1],
        ];

        final weightedImpurity =
            (leftSize / sorted.length) * _impurity(leftCounts, criterion) +
                (rightSize / sorted.length) * _impurity(rightCounts, criterion);

        final gain = parentImpurity - weightedImpurity;

        if (gain > bestGain + 1e-12) {
          bestGain = gain;
          bestFeature = feature;
          bestThreshold = currentVal + (nextVal - currentVal) / 2;
        }
      }
    }

    if (bestFeature == null || bestThreshold == null) return node;

    final leftSamples = samples
        .where((s) =>
            (bestFeature == 0 ? s.x : s.y) <= bestThreshold!)
        .toList();
    final rightSamples = samples
        .where((s) =>
            (bestFeature == 0 ? s.x : s.y) > bestThreshold!)
        .toList();

    if (leftSamples.length < minSamplesLeaf ||
        rightSamples.length < minSamplesLeaf) {
      return node;
    }

    node.feature = bestFeature;
    node.threshold = bestThreshold;
    node.left = _grow(leftSamples, depth + 1, maxDepth, minSamplesLeaf, criterion);
    node.right = _grow(rightSamples, depth + 1, maxDepth, minSamplesLeaf, criterion);

    return node;
  }

  static List<int> _countLabels(List<Sample> samples) {
    final counts = [0, 0];
    for (final sample in samples) {
      counts[sample.label]++;
    }
    return counts;
  }

  static double _impurity(List<int> counts, Criterion criterion) {
    final total = counts[0] + counts[1];
    if (total == 0) return 0;

    final probs = counts.map((c) => c / total).toList();

    if (criterion == Criterion.entropy) {
      return probs.fold<double>(
        0,
        (sum, p) => p == 0 ? sum : sum - p * (log(p) / ln2),
      );
    }

    // Gini
    return 1 - probs.fold<double>(0, (sum, p) => sum + p * p);
  }

  static int predict(TreeNode node, double x, double y) {
    TreeNode current = node;

    while (current.left != null &&
        current.right != null &&
        current.feature != null &&
        current.threshold != null) {
      final value = current.feature == 0 ? x : y;
      current = value <= current.threshold! ? current.left! : current.right!;
    }

    return current.predictedClass;
  }

  static double accuracy(TreeNode tree, List<Sample> samples) {
    if (samples.isEmpty) return 0;

    int correct = 0;
    for (final sample in samples) {
      if (predict(tree, sample.x, sample.y) == sample.label) {
        correct++;
      }
    }

    return correct / samples.length;
  }

  static int countLeaves(TreeNode node) {
    if (node.isLeaf) return 1;
    return countLeaves(node.left!) + countLeaves(node.right!);
  }

  static int countNodes(TreeNode node) {
    if (node.isLeaf) return 1;
    return 1 + countNodes(node.left!) + countNodes(node.right!);
  }

  static int getTreeDepth(TreeNode node) {
    if (node.isLeaf) return node.depth;
    return max(getTreeDepth(node.left!), getTreeDepth(node.right!));
  }
}
