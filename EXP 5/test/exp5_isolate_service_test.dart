import 'package:flutter_test/flutter_test.dart';
import 'package:ideaforge/services/isolate_service.dart';

void main() {
  group('IsolateService (EXP 5)', () {
    test('computes primes up to 100 accurately in background isolate', () async {
      final result = await IsolateService.computePrimes(100);
      expect(result.upperLimit, 100);
      expect(result.primeCount, 25);
      expect(result.largestPrime, 97);
      expect(result.samplePrimes.last, 97);
      expect(result.elapsedMs, greaterThanOrEqualTo(0));
    });

    test('computes primes up to 10000 accurately in background isolate', () async {
      final result = await IsolateService.computePrimes(10000);
      expect(result.primeCount, 1229);
      expect(result.largestPrime, 9973);
      expect(result.samplePrimes.length, 10);
    });

    test('throws ArgumentError for values below minRange', () async {
      expect(
        () => IsolateService.computePrimes(1),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError for values above maxRange', () async {
      expect(
        () => IsolateService.computePrimes(IsolateService.maxRange + 1),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
