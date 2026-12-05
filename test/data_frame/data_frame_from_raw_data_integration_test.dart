import 'dart:math';

import 'package:ml_dataframe/ml_dataframe.dart';
import 'package:test/test.dart';

void main() {
  group('DataFrame', () {
    test('should create a frame from 1000 rows and 20 mixed-type columns', () {
      final random = Random(42);
      final header = List<String>.generate(20, (index) => 'column_$index');
      final rows = List<List<dynamic>>.generate(
        1000,
        (_) => List<dynamic>.generate(20, (_) {
          switch (random.nextInt(5)) {
            case 0:
              return random.nextInt(2000) - 1000;
            case 1:
              return random.nextDouble() * 2000 - 1000;
            case 2:
              return 'value_${random.nextInt(100)}';
            case 3:
              return random.nextBool();
            default:
              return null;
          }
        }),
        growable: false,
      );
      final data = <Iterable<dynamic>>[header, ...rows];

      final frame = DataFrame(data);

      expect(frame.shape, [1000, 20]);
      expect(frame.header, header);
      expect(frame.rows, rows);
      expect(frame.series, hasLength(20));
    });
  });
}
