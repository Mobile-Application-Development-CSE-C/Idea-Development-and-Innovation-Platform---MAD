import 'package:flutter/foundation.dart';

/// Result returned from a background isolate prime number computation.
class PrimeComputationResult {
  final int upperLimit;
  final int primeCount;
  final int largestPrime;
  final List<int> samplePrimes;
  final int elapsedMs;

  const PrimeComputationResult({
    required this.upperLimit,
    required this.primeCount,
    required this.largestPrime,
    required this.samplePrimes,
    required this.elapsedMs,
  });
}

/// Top-level worker executed inside a background Dart Isolate via [compute].
PrimeComputationResult _findPrimesInRange(int upperLimit) {
  final stopwatch = Stopwatch()..start();

  int count = 0;
  int largest = 0;
  final tailPrimes = <int>[];

  for (int n = 2; n <= upperLimit; n++) {
    bool isPrime = true;
    for (int d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) {
      count++;
      largest = n;
      tailPrimes.add(n);
      if (tailPrimes.length > 10) {
        tailPrimes.removeAt(0);
      }
    }
  }

  stopwatch.stop();

  return PrimeComputationResult(
    upperLimit: upperLimit,
    primeCount: count,
    largestPrime: largest,
    samplePrimes: tailPrimes,
    elapsedMs: stopwatch.elapsedMilliseconds,
  );
}

/// Service managing CPU-intensive background computations using Dart Isolates
/// for Experiment 5 (Multithreading).
class IsolateService {
  static const int minRange = 2;
  static const int maxRange = 2000000;

  /// Runs prime number calculation inside a background isolate using [compute],
  /// keeping the main UI thread smooth and responsive.
  static Future<PrimeComputationResult> computePrimes(int upperLimit) async {
    if (upperLimit < minRange) {
      throw ArgumentError('Please enter a number greater than or equal to $minRange.');
    }
    if (upperLimit > maxRange) {
      throw ArgumentError(
        'Please enter a number up to $maxRange to avoid excessive wait time.',
      );
    }
    return compute(_findPrimesInRange, upperLimit);
  }
}
