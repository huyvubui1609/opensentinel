import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/utils/isolate_helper.dart';

int _fibonacci(int n) {
  if (n <= 1) return n;
  return _fibonacci(n - 1) + _fibonacci(n - 2);
}

void main() {
  group('IsolateHelper (NFR-03)', () {
    test(
      'runCompute offloads compute workload and returns correct value',
      () async {
        final result = await IsolateHelper.runCompute(_fibonacci, 10);
        expect(result, equals(55));
      },
    );
  });
}
