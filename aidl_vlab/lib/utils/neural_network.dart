import 'dart:math';

// ============================================================================
// Optimizer Implementations
// ============================================================================

abstract class Optimizer {
  String get name;
  Map<String, dynamic> state = {};
  
  void reset();
  List<double> update(List<double> params, List<double> grads, double lr);
}

class SGD extends Optimizer {
  @override
  String get name => 'SGD';
  
  @override
  void reset() {
    state.clear();
  }
  
  @override
  List<double> update(List<double> params, List<double> grads, double lr) {
    return List.generate(
      params.length,
      (i) => params[i] - lr * grads[i],
    );
  }
}

class Momentum extends Optimizer {
  final double beta;
  
  Momentum({this.beta = 0.9});
  
  @override
  String get name => 'Momentum';
  
  @override
  void reset() {
    state.clear();
  }
  
  @override
  List<double> update(List<double> params, List<double> grads, double lr) {
    if (!state.containsKey('velocity')) {
      state['velocity'] = List.filled(params.length, 0.0);
    }
    
    final velocity = state['velocity'] as List<double>;
    
    for (var i = 0; i < params.length; i++) {
      velocity[i] = beta * velocity[i] + grads[i];
    }
    
    return List.generate(
      params.length,
      (i) => params[i] - lr * velocity[i],
    );
  }
}

class RMSProp extends Optimizer {
  final double beta;
  final double epsilon;
  
  RMSProp({this.beta = 0.9, this.epsilon = 1e-8});
  
  @override
  String get name => 'RMSProp';
  
  @override
  void reset() {
    state.clear();
  }
  
  @override
  List<double> update(List<double> params, List<double> grads, double lr) {
    if (!state.containsKey('square')) {
      state['square'] = List.filled(params.length, 0.0);
    }
    
    final square = state['square'] as List<double>;
    
    for (var i = 0; i < params.length; i++) {
      square[i] = beta * square[i] + (1 - beta) * grads[i] * grads[i];
    }
    
    return List.generate(
      params.length,
      (i) => params[i] - lr * grads[i] / (sqrt(square[i]) + epsilon),
    );
  }
}

class Adam extends Optimizer {
  final double beta1;
  final double beta2;
  final double epsilon;
  int t = 0;
  
  Adam({this.beta1 = 0.9, this.beta2 = 0.999, this.epsilon = 1e-8});
  
  @override
  String get name => 'Adam';
  
  @override
  void reset() {
    state.clear();
    t = 0;
  }
  
  @override
  List<double> update(List<double> params, List<double> grads, double lr) {
    t++;
    
    if (!state.containsKey('m')) {
      state['m'] = List.filled(params.length, 0.0);
      state['v'] = List.filled(params.length, 0.0);
    }
    
    final m = state['m'] as List<double>;
    final v = state['v'] as List<double>;
    
    for (var i = 0; i < params.length; i++) {
      m[i] = beta1 * m[i] + (1 - beta1) * grads[i];
      v[i] = beta2 * v[i] + (1 - beta2) * grads[i] * grads[i];
      
      final mHat = m[i] / (1 - pow(beta1, t));
      final vHat = v[i] / (1 - pow(beta2, t));
      
      params[i] -= lr * mHat / (sqrt(vHat) + epsilon);
    }
    
    return params;
  }
}

// ============================================================================
// Regularization Techniques
// ============================================================================

class Regularizer {
  final double lambda;
  final String type; // 'l1', 'l2', or 'none'
  
  Regularizer({required this.lambda, this.type = 'l2'});
  
  double penalty(List<double> weights) {
    if (type == 'none' || lambda == 0) return 0;
    
    if (type == 'l1') {
      return lambda * weights.map((w) => w.abs()).reduce((a, b) => a + b);
    } else {
      // L2
      return lambda * weights.map((w) => w * w).reduce((a, b) => a + b) / 2;
    }
  }
  
  List<double> gradient(List<double> weights) {
    if (type == 'none' || lambda == 0) {
      return List.filled(weights.length, 0.0);
    }
    
    if (type == 'l1') {
      return weights.map((w) => lambda * (w > 0 ? 1.0 : -1.0)).toList();
    } else {
      // L2
      return weights.map((w) => lambda * w).toList();
    }
  }
}

// ============================================================================
// Dropout
// ============================================================================

class Dropout {
  final double rate;
  final Random _random;
  
  Dropout({required this.rate, int seed = 42}) : _random = Random(seed);
  
  List<double> apply(List<double> values, {bool training = true}) {
    if (!training || rate == 0) return values;
    
    final scale = 1 / (1 - rate);
    return values.map((v) {
      return _random.nextDouble() > rate ? v * scale : 0.0;
    }).toList();
  }
}

// ============================================================================
// Batch Normalization (Simplified)
// ============================================================================

class BatchNorm {
  final double epsilon;
  List<double> runningMean = [];
  List<double> runningVar = [];
  final double momentum;
  
  BatchNorm({this.epsilon = 1e-5, this.momentum = 0.9});
  
  List<double> forward(List<double> x, {bool training = true}) {
    if (runningMean.isEmpty) {
      runningMean = List.filled(x.length, 0.0);
      runningVar = List.filled(x.length, 1.0);
    }
    
    if (training) {
      final mean = x.reduce((a, b) => a + b) / x.length;
      final variance = x.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) / x.length;
      
      // Update running stats
      for (var i = 0; i < runningMean.length; i++) {
        runningMean[i] = momentum * runningMean[i] + (1 - momentum) * mean;
        runningVar[i] = momentum * runningVar[i] + (1 - momentum) * variance;
      }
      
      return x.map((v) => (v - mean) / sqrt(variance + epsilon)).toList();
    } else {
      final mean = runningMean[0];
      final variance = runningVar[0];
      return x.map((v) => (v - mean) / sqrt(variance + epsilon)).toList();
    }
  }
}

// ============================================================================
// Learning Rate Schedulers
// ============================================================================

abstract class LRScheduler {
  double getLR(int epoch, double baseLR);
}

class StepLR extends LRScheduler {
  final int stepSize;
  final double gamma;
  
  StepLR({required this.stepSize, this.gamma = 0.1});
  
  @override
  double getLR(int epoch, double baseLR) {
    return baseLR * pow(gamma, (epoch / stepSize).floor());
  }
}

class ExponentialLR extends LRScheduler {
  final double gamma;
  
  ExponentialLR({this.gamma = 0.95});
  
  @override
  double getLR(int epoch, double baseLR) {
    return baseLR * pow(gamma, epoch);
  }
}

class CosineAnnealingLR extends LRScheduler {
  final int tMax;
  final double etaMin;
  
  CosineAnnealingLR({required this.tMax, this.etaMin = 0.0});
  
  @override
  double getLR(int epoch, double baseLR) {
    return etaMin + (baseLR - etaMin) * 
           (1 + cos(pi * epoch / tMax)) / 2;
  }
}

// ============================================================================
// Activation Functions (Extended)
// ============================================================================

class Activations {
  static double sigmoid(double x) => 1 / (1 + exp(-x));
  static double tanh(double x) => (exp(x) - exp(-x)) / (exp(x) + exp(-x));
  static double relu(double x) => max(0, x);
  static double leakyRelu(double x, {double alpha = 0.01}) => x > 0 ? x : alpha * x;
  static double elu(double x, {double alpha = 1.0}) => x > 0 ? x : alpha * (exp(x) - 1);
  static double swish(double x) => x * sigmoid(x);
  static double gelu(double x) {
    return 0.5 * x * (1 + tanh(sqrt(2 / pi) * (x + 0.044715 * pow(x, 3))));
  }
  
  // Derivatives
  static double sigmoidDerivative(double x) {
    final s = sigmoid(x);
    return s * (1 - s);
  }
  
  static double tanhDerivative(double x) {
    final t = tanh(x);
    return 1 - t * t;
  }
  
  static double reluDerivative(double x) => x > 0 ? 1 : 0;
  
  static double leakyReluDerivative(double x, {double alpha = 0.01}) {
    return x > 0 ? 1 : alpha;
  }
}

// ============================================================================
// Loss Functions
// ============================================================================

class LossFunctions {
  static double mse(List<double> predicted, List<double> actual) {
    double sum = 0;
    for (var i = 0; i < predicted.length; i++) {
      sum += pow(predicted[i] - actual[i], 2);
    }
    return sum / predicted.length;
  }
  
  static double crossEntropy(double predicted, double actual) {
    final p = max(min(predicted, 1 - 1e-7), 1e-7);
    return -actual * log(p) - (1 - actual) * log(1 - p);
  }
  
  static double binaryCrossEntropy(List<double> predicted, List<double> actual) {
    double sum = 0;
    for (var i = 0; i < predicted.length; i++) {
      sum += crossEntropy(predicted[i], actual[i]);
    }
    return sum / predicted.length;
  }
}

// ============================================================================
// Weight Initialization
// ============================================================================

class WeightInit {
  static List<double> xavier(int inputSize, int outputSize, Random random) {
    final limit = sqrt(6.0 / (inputSize + outputSize));
    return List.generate(
      inputSize * outputSize,
      (_) => random.nextDouble() * 2 * limit - limit,
    );
  }
  
  static List<double> he(int inputSize, int outputSize, Random random) {
    final std = sqrt(2.0 / inputSize);
    return List.generate(
      inputSize * outputSize,
      (_) => random.nextGaussian() * std,
    );
  }
  
  static List<double> zeros(int size) => List.filled(size, 0.0);
  
  static List<double> ones(int size) => List.filled(size, 1.0);
  
  static List<double> uniform(int size, Random random, {double min = -1, double max = 1}) {
    return List.generate(
      size,
      (_) => random.nextDouble() * (max - min) + min,
    );
  }
}

extension on Random {
  double nextGaussian() {
    final u1 = max(nextDouble(), 1e-10);
    final u2 = nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
