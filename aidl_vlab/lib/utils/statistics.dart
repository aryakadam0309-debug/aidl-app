import 'dart:math' as math;

/// Statistical distribution calculations and utilities

class Distribution {
  final String name;
  final String description;
  
  Distribution(this.name, this.description);
}

/// Normal (Gaussian) distribution
class NormalDistribution {
  final double mean;
  final double stdDev;

  NormalDistribution(this.mean, this.stdDev);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    final variance = stdDev * stdDev;
    final coefficient = 1 / math.sqrt(2 * math.pi * variance);
    final exponent = -math.pow(x - mean, 2) / (2 * variance);
    return coefficient * math.exp(exponent);
  }

  /// Cumulative Distribution Function (CDF)
  double cdf(double x) {
    return 0.5 * (1 + _erf((x - mean) / (stdDev * math.sqrt(2))));
  }

  /// Error function approximation
  double _erf(double x) {
    // Abramowitz and Stegun approximation
    final sign = x < 0 ? -1 : 1;
    x = x.abs();

    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;

    final t = 1 / (1 + p * x);
    final y = 1 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * math.exp(-x * x);

    return sign * y;
  }

  double getMean() => mean;
  double getVariance() => stdDev * stdDev;
  double getStdDev() => stdDev;
}

/// Binomial distribution
class BinomialDistribution {
  final int n; // number of trials
  final double p; // probability of success

  BinomialDistribution(this.n, this.p);

  /// Probability Mass Function (PMF)
  double pmf(int k) {
    if (k < 0 || k > n) return 0;
    return (_binomialCoefficient(n, k) * math.pow(p, k) * math.pow(1 - p, n - k)).toDouble();
  }

  /// Cumulative Distribution Function (CDF)
  double cdf(int k) {
    if (k < 0) return 0;
    if (k >= n) return 1;
    
    var sum = 0.0;
    for (var i = 0; i <= k; i++) {
      sum += pmf(i);
    }
    return sum;
  }

  int _binomialCoefficient(int n, int k) {
    if (k > n) return 0;
    if (k == 0 || k == n) return 1;
    
    // Use Pascal's triangle property
    k = k < n - k ? k : n - k; // Optimization
    
    var result = 1;
    for (var i = 0; i < k; i++) {
      result = result * (n - i) ~/ (i + 1);
    }
    return result;
  }

  double getMean() => n * p;
  double getVariance() => n * p * (1 - p);
  double getStdDev() => math.sqrt(getVariance());
}

/// Poisson distribution
class PoissonDistribution {
  final double lambda; // rate parameter

  PoissonDistribution(this.lambda);

  /// Probability Mass Function (PMF)
  double pmf(int k) {
    if (k < 0) return 0;
    return math.exp(-lambda) * math.pow(lambda, k) / _factorial(k);
  }

  /// Cumulative Distribution Function (CDF)
  double cdf(int k) {
    if (k < 0) return 0;
    
    var sum = 0.0;
    for (var i = 0; i <= k; i++) {
      sum += pmf(i);
    }
    return sum;
  }

  double _factorial(int n) {
    if (n <= 1) return 1;
    var result = 1.0;
    for (var i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  double getMean() => lambda;
  double getVariance() => lambda;
  double getStdDev() => math.sqrt(lambda);
}

/// Exponential distribution
class ExponentialDistribution {
  final double lambda; // rate parameter

  ExponentialDistribution(this.lambda);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    if (x < 0) return 0;
    return lambda * math.exp(-lambda * x);
  }

  /// Cumulative Distribution Function (CDF)
  double cdf(double x) {
    if (x < 0) return 0;
    return 1 - math.exp(-lambda * x);
  }

  double getMean() => 1 / lambda;
  double getVariance() => 1 / (lambda * lambda);
  double getStdDev() => 1 / lambda;
}

/// Uniform distribution
class UniformDistribution {
  final double a; // lower bound
  final double b; // upper bound

  UniformDistribution(this.a, this.b);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    if (x < a || x > b) return 0;
    return 1 / (b - a);
  }

  /// Cumulative Distribution Function (CDF)
  double cdf(double x) {
    if (x < a) return 0;
    if (x > b) return 1;
    return (x - a) / (b - a);
  }

  double getMean() => (a + b) / 2;
  double getVariance() => math.pow(b - a, 2) / 12;
  double getStdDev() => math.sqrt(getVariance());
}

/// Beta distribution
class BetaDistribution {
  final double alpha;
  final double beta;

  BetaDistribution(this.alpha, this.beta);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    if (x < 0 || x > 1) return 0;
    
    return math.pow(x, alpha - 1) * 
           math.pow(1 - x, beta - 1) / 
           _betaFunction(alpha, beta);
  }

  double _betaFunction(double a, double b) {
    // B(a,b) = Γ(a)Γ(b) / Γ(a+b)
    return _gamma(a) * _gamma(b) / _gamma(a + b);
  }

  /// Gamma function approximation using Stirling's formula
  double _gamma(double z) {
    if (z == 1) return 1;
    if (z == 2) return 1;
    
    // Stirling's approximation
    return math.sqrt(2 * math.pi / z) * math.pow(z / math.e, z);
  }

  double getMean() => alpha / (alpha + beta);
  double getVariance() => (alpha * beta) / (math.pow(alpha + beta, 2) * (alpha + beta + 1));
  double getStdDev() => math.sqrt(getVariance());
}

/// Student's t-distribution
class TDistribution {
  final int degreesOfFreedom;

  TDistribution(this.degreesOfFreedom);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    final n = degreesOfFreedom.toDouble();
    final coefficient = _gamma((n + 1) / 2) / 
                       (math.sqrt(n * math.pi) * _gamma(n / 2));
    return coefficient * math.pow(1 + x * x / n, -(n + 1) / 2);
  }

  double _gamma(double z) {
    if (z == 1) return 1;
    if (z == 0.5) return math.sqrt(math.pi);
    return (z - 1) * _gamma(z - 1);
  }

  double getMean() => degreesOfFreedom > 1 ? 0 : double.nan;
  double getVariance() {
    if (degreesOfFreedom > 2) {
      return degreesOfFreedom / (degreesOfFreedom - 2);
    }
    return double.nan;
  }
  double getStdDev() => math.sqrt(getVariance());
}

/// Chi-squared distribution
class ChiSquaredDistribution {
  final int degreesOfFreedom;

  ChiSquaredDistribution(this.degreesOfFreedom);

  /// Probability Density Function (PDF)
  double pdf(double x) {
    if (x < 0) return 0;
    
    final k = degreesOfFreedom.toDouble();
    final coefficient = 1 / (math.pow(2, k / 2) * _gamma(k / 2));
    return coefficient * math.pow(x, k / 2 - 1) * math.exp(-x / 2);
  }

  double _gamma(double z) {
    if (z == 1) return 1;
    if (z == 0.5) return math.sqrt(math.pi);
    if (z > 1) return (z - 1) * _gamma(z - 1);
    return double.nan;
  }

  double getMean() => degreesOfFreedom.toDouble();
  double getVariance() => 2.0 * degreesOfFreedom;
  double getStdDev() => math.sqrt(getVariance());
}
