import 'package:ml_dataframe/src/data_frame/factories/from_raw_data.dart';
import 'package:test/test.dart';

void main() {
  group('fromRawData', () {
    test('should preserve source order and ignore duplicate column indices',
        () {
      final frame = fromRawData(
        [
          ['first', 'second', 'third'],
          [10, 20, 30],
        ],
        columns: [2, 0, 2],
      );

      expect(frame.header, ['first', 'third']);
      expect(frame.rows, [
        [10, 30],
      ]);
    });

    test('should give column indices precedence over column names', () {
      final frame = fromRawData(
        [
          ['first', 'second', 'third'],
          [10, 20, 30],
        ],
        columns: [2, 0],
        columnNames: ['second'],
      );

      expect(frame.header, ['first', 'third']);
      expect(frame.rows, [
        [10, 30],
      ]);
    });

    test('should preserve source order when selecting columns by name', () {
      final frame = fromRawData(
        [
          ['first', 'second', 'third'],
          [10, 20, 30],
        ],
        columnNames: ['third', 'first'],
      );

      expect(frame.header, ['first', 'third']);
      expect(frame.rows, [
        [10, 30],
      ]);
    });

    test('should throw when any selected column name does not exist', () {
      final data = [
        ['first', 'second'],
        [10, 20],
      ];

      for (final columnNames in [
        ['missing'],
        ['first', 'missing'],
      ]) {
        expect(
          () => fromRawData(data, columnNames: columnNames),
          throwsArgumentError,
        );
      }
    });

    test('should reject a short row before selecting columns', () {
      expect(
        () => fromRawData(
          [
            ['first', 'second', 'third'],
            [10, 20],
          ],
          columns: [0, 2],
        ),
        throwsArgumentError,
      );
    });

    test('should reject a long row before selecting columns', () {
      expect(
        () => fromRawData(
          [
            ['first', 'second', 'third'],
            [10, 20, 30, 40],
          ],
          columns: [0, 2],
        ),
        throwsArgumentError,
      );
    });
  });
}
