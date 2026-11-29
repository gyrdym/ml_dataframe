import 'dart:convert';
import 'dart:io';

import 'package:ml_dataframe/ml_dataframe.dart';
import 'package:ml_dataframe/src/data_frame/data_frame_json_keys.dart';
import 'package:ml_dataframe/src/data_frame/exceptions/wrong_series_shape_exception.dart';
import 'package:ml_linalg/dtype.dart';
import 'package:ml_linalg/matrix.dart';
import 'package:test/test.dart';

void main() {
  group('DataFrame', () {
    final data = [
      ['first', 'second', 'third'],
      ['1', 2, 3],
      [10, 12, 323],
      [-10, 202, 1000],
    ];

    test('should convert stored data into matrix', () {
      final data = [
        ['col_1', 'col_2', 'col_3', 'col_4', 'col_5'],
        ['1', 2, 3, 0, 32],
        [10, 12, 323, 1.5, 1132],
        [-10, 202, 1000, '1.5', 0.005],
      ];
      final frame = DataFrame(data,
          headerExists: true, columnNames: ['col_1', 'col_3', 'col_4']);

      expect(frame.toMatrix(), isA<Matrix>());
      expect(
          frame.toMatrix(),
          equals([
            [1, 3, 0],
            [10, 323, 1.5],
            [-10, 1000, 1.5],
          ]));
    });

    group('[] operator', () {
      test('should provide access to its series by series name', () {
        final frame = DataFrame(data);

        expect(frame['first'].name, 'first');
        expect(frame['first'].data, equals(['1', 10, -10]));

        expect(frame['second'].name, 'second');
        expect(frame['second'].data, equals([2, 12, 202]));

        expect(frame['third'].name, 'third');
        expect(frame['third'].data, equals([3, 323, 1000]));
      });

      test('should provide access to its series by series index', () {
        final frame = DataFrame(data);

        expect(frame[0].name, 'first');
        expect(frame[0].data, equals(['1', 10, -10]));

        expect(frame[1].name, 'second');
        expect(frame[1].data, equals([2, 12, 202]));

        expect(frame[2].name, 'third');
        expect(frame[2].data, equals([3, 323, 1000]));
      });

      test(
          'should throw an error if one tries to access a series using a key of '
          'improper type (neither String nor int)', () {
        final frame = DataFrame(data);

        expect(() => frame[{1}], throwsException);
        expect(() => frame[1.2], throwsException);
        expect(() => frame[[1, 2]], throwsException);
        expect(() => frame['missing'], throwsException);
      });

      test(
          'should throw a range error if one tries to access a series using an '
          'integer key which is out of range', () {
        final frame = DataFrame(data);

        expect(() => frame[3], throwsRangeError);
        expect(() => frame[4], throwsRangeError);
        expect(() => frame[-1], throwsRangeError);
      });
    });

    group('dropSeries', () {
      test(
          'should drop series by indices and return a new DataFrame without '
          'these series', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];
        final frame = DataFrame(data, headerExists: false);
        final reduced = frame.dropSeries(indices: [0, 2, 4]);

        expect(
            reduced.rows,
            equals([
              [2, 0],
              [12, 1.5],
              [202, '1.5'],
            ]));
      });

      test(
          'should drop series by indices and return a new DataFrame without '
          'these series even if input indices are not unique', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];
        final frame = DataFrame(data, headerExists: false);
        final reduced = frame.dropSeries(indices: [0, 2, 2, 0, 4, 2, 4, 0, 4]);

        expect(
            reduced.rows,
            equals([
              [2, 0],
              [12, 1.5],
              [202, '1.5'],
            ]));
      });

      test(
          'should drop series by series names and return a new DataFrame '
          'without these series', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];
        final frame = DataFrame(data, headerExists: false);
        final reduced = frame.dropSeries(names: ['col_0', 'col_2', 'col_4']);

        expect(
            reduced.rows,
            equals([
              [2, 0],
              [12, 1.5],
              [202, '1.5'],
            ]));
      });

      test(
          'should drop series by series names and return a new DataFrame '
          'without these series even if input names are not unique', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];
        final frame = DataFrame(data, headerExists: false);
        final reduced = frame.dropSeries(
            names: ['col_4', 'col_0', 'col_4', 'col_2', 'col_4', 'col_2']);

        expect(
            reduced.rows,
            equals([
              [2, 0],
              [12, 1.5],
              [202, '1.5'],
            ]));
      });

      test(
          'should return a copy of the DataFrame if none of the parameters '
          'are specified', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];
        final frame = DataFrame(data, headerExists: false);
        final reduced = frame.dropSeries();

        expect(
            reduced.rows,
            equals([
              ['1', 2, 3, 0, 32],
              [10, 12, 323, 1.5, 1132],
              [-10, 202, 1000, '1.5', 0.005],
            ]));
      });
    });

    group('sampleFromSeries', () {
      test('should sample dataframe by series indices', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final sampled = dataFrame.sampleFromSeries(indices: [0, 1, 2, 3, 4]);

        expect(
            sampled.rows,
            equals([
              ['1', 2, 3, 0, 32],
              [10, 12, 323, 1.5, 1132],
              [-10, 202, 1000, '1.5', 0.005],
            ]));
      });

      test('should support repeating indices', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final sampled = dataFrame.sampleFromSeries(indices: [0, 1, 0, 1]);

        expect(
            sampled.rows,
            equals([
              ['1', 2, '1', 2],
              [10, 12, 10, 12],
              [-10, 202, -10, 202],
            ]));
      });

      test('should sample dataframe by series names', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final sampled = dataFrame.sampleFromSeries(
            names: ['col_0', 'col_1', 'col_2', 'col_3', 'col_4']);

        expect(
            sampled.rows,
            equals([
              ['1', 2, 3, 0, 32],
              [10, 12, 323, 1.5, 1132],
              [-10, 202, 1000, '1.5', 0.005],
            ]));
      });

      test(
          'should ignore names parameter if indices parameter is '
          'provided', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final sampled = dataFrame.sampleFromSeries(
            indices: [1], names: ['col_0', 'col_1', 'col_2', 'col_3', 'col_4']);

        expect(
            sampled.rows,
            equals([
              [
                2,
              ],
              [
                12,
              ],
              [
                202,
              ],
            ]));
      });

      test('should throw an error if outranged indices are provided', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final actual = () => dataFrame.sampleFromSeries(indices: [1, 40]);

        expect(actual, throwsRangeError);
      });

      test('should throw an error if outranged negative indices are provided',
          () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final actual = () => dataFrame.sampleFromSeries(indices: [2, -1]);

        expect(actual, throwsRangeError);
      });

      test(
          'should throw an error if names of non existent columns are '
          'provided', () {
        final data = [
          ['1', 2, 3, 0, 32],
          [10, 12, 323, 1.5, 1132],
          [-10, 202, 1000, '1.5', 0.005],
        ];

        final dataFrame = DataFrame(data, headerExists: false);
        final actual =
            () => dataFrame.sampleFromSeries(names: ['col_0', 'col_100']);

        expect(actual, throwsException);
      });
    });

    group('sampleFromRows', () {
      final data = [
        ['1', 2, 3, 0, 32],
        [10, 12, 323, 1.5, 1132],
        [-10, 202, 1000, '1.5', 0.005],
      ];
      final header = [
        'super_col_1',
        'super_col_2',
        'super_col_3',
        'super_col_4',
        'super_col_5',
      ];

      final dataFrame = DataFrame(data, headerExists: false);
      final dataFrameWithHeader =
          DataFrame(data, headerExists: false, header: header);

      test(
          'should return empty Dataframe if indices array is empty '
          '(headless dataframe)', () {
        final sampled = dataFrame.sampleFromRows([]);

        expect(sampled.rows, <dynamic>[]);
      });

      test(
          'should return a correct header for empty Dataframe if indices '
          'array is empty (headless dataframe)', () {
        final sampled = dataFrame.sampleFromRows([]);

        expect(sampled.header, dataFrame.header);
      });

      test('should return empty Dataframe if indices array is empty', () {
        final sampled = dataFrameWithHeader.sampleFromRows([]);

        expect(sampled.rows, <dynamic>[]);
        expect(sampled.header, header);
      });

      test(
          'should return a correct header for empty Dataframe if indices array '
          'is empty', () {
        final sampled = dataFrameWithHeader.sampleFromRows([]);

        expect(sampled.header, header);
      });

      test('should return a Dataframe sampled from non-repeating indices', () {
        final sampled = dataFrame.sampleFromRows([0, 2]);

        expect(sampled.rows, <dynamic>[data[0], data[2]]);
      });

      test('should return a Dataframe sampled from repeating indices', () {
        final sampled = dataFrame.sampleFromRows([1, 1, 1]);

        expect(sampled.rows, <dynamic>[data[1], data[1], data[1]]);
      });

      test('should return a Dataframe sampled from unordered indices', () {
        final sampled = dataFrame.sampleFromRows([2, 0, 1]);

        expect(sampled.rows, <dynamic>[data[2], data[0], data[1]]);
      });

      test(
          'should return a new Dataframe instance for the same set of '
          'indices', () {
        final sampled1 = dataFrame.sampleFromRows([2, 0, 1]);
        final sampled2 = dataFrame.sampleFromRows([2, 0, 1]);

        expect(sampled1, isNot(sampled2));
      });
    });

    group('addSeries', () {
      final series = Series('some new series', <num>[4000, 6000, 9000]);
      final invalidSeries1 =
          Series('invalid series', <num>[4000, 6000, 9000, 1000]);
      final invalidSeries2 = Series('invalid series', <num>[4000, 6000]);

      test('should add a new series', () {
        final dataFrame = DataFrame(data);
        final newDataFrame = dataFrame.addSeries(series);

        expect(newDataFrame.series.last, series);
      });

      test('should create a new dataframe', () {
        final dataFrame = DataFrame(data);
        final newDataFrame = dataFrame.addSeries(series);

        expect(newDataFrame, isNot(same(dataFrame)));
      });

      test('should change dimension of a new dataframe', () {
        final dataFrame = DataFrame(data);
        final newDataFrame = dataFrame.addSeries(series);

        expect(newDataFrame.shape, [3, 4]);
      });

      test(
          'should throw an exception if a series of invalid shape is '
          'provided, case 1', () {
        final dataFrame = DataFrame(data);
        final newDataFrame = () => dataFrame.addSeries(invalidSeries1);

        expect(newDataFrame, throwsA(isA<WrongSeriesShapeException>()));
      });

      test(
          'should throw an exception if a series of invalid shape is '
          'provided, case 2', () {
        final dataFrame = DataFrame(data);
        final newDataFrame = () => dataFrame.addSeries(invalidSeries2);

        expect(newDataFrame, throwsA(isA<WrongSeriesShapeException>()));
      });
    });

    group('shuffle', () {
      test('should return a new dataframe with the same header', () {
        final dataframe = DataFrame(data);
        final shuffled = dataframe.shuffle();

        expect(shuffled.header, dataframe.header);
      });

      test('should return a new dataframe with the same number of rows', () {
        final dataframe = DataFrame(data);
        final shuffled = dataframe.shuffle();

        expect(shuffled.rows, hasLength(dataframe.rows.length));
      });

      test('should return a new dataframe with the different order of rows',
          () {
        final dataframe = DataFrame(data);
        final shuffled = dataframe.shuffle();

        expect(shuffled.rows, isNot(equals(dataframe.rows)));
      });

      test('should return a new dataframe containing the same rows', () {
        final dataframe = DataFrame(data);
        final shuffled = dataframe.shuffle();

        dataframe.rows.forEach((row) {
          expect(shuffled.rows, contains(equals(row)));
        });
      });
    });

    group('serialization', () {
      final json = {
        dataFrameHeaderJsonKey: ['first', 'second', 'third'],
        dataFrameRowsJsonKey: [
          ['1', 2, 3],
          [10, 12, 323],
          [-10, 202, 1000],
        ],
        dataFrameNumericalConverterJsonKey: '',
      };

      final fileName = 'test/data_frame/data_frame.json';

      tearDown(() async {
        final file = File(fileName);
        if (await file.exists()) {
          await file.delete();
        }
      });

      test('should convert to serializable map', () {
        final dataFrame = DataFrame(data);
        final actualJson = dataFrame.toJson();

        expect(actualJson, equals(json));
      });

      test('should restore from json', () {
        final dataFrame = DataFrame.fromJson(json);

        expect(dataFrame.header, data[0]);
        expect(dataFrame.rows, data.skip(1));
      });

      test('should return a file pointer while saving as json', () async {
        final dataFrame = DataFrame(data);
        final file = await dataFrame.saveAsJson(fileName, rewrite: true);

        expect(file.existsSync(), isTrue);
      });

      test('should save serializable map to json file', () async {
        final dataFrame = DataFrame(data);

        await dataFrame.saveAsJson(fileName, rewrite: true);

        final file = File(fileName);

        expect(file.existsSync(), isTrue);
      });

      test('should save a correct json', () async {
        final dataFrame = DataFrame(data);

        await dataFrame.saveAsJson(fileName, rewrite: true);

        final file = File(fileName);
        final dataAsString = await file.readAsString();
        final actualJson = jsonDecode(dataAsString) as Map<String, dynamic>;

        expect(actualJson, json);
      });
    });

    group('map', () {
      test('should map numeric values according to the given function', () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.map<num, num>((value) => value * 2);

        expect(actual.rows, [
          [4, 40, 400],
          [6, 60, 600],
          [8, 80, 800],
        ]);
        expect(actual.header, data.header);
      });

      test('should convert values according to the given function', () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.map<num, String>((value) => value.toString());

        expect(actual.rows, [
          ['2', '20', '200'],
          ['3', '30', '300'],
          ['4', '40', '400'],
        ]);
        expect(actual.header, data.header);
      });
    });

    group('mapSeries', () {
      test(
          'should map numeric values according to the given function, name="col_1"',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual =
            data.mapSeries<num, num>((value) => value * 2, name: 'col_1');

        expect(actual.rows, [
          [4, 20, 200],
          [6, 30, 300],
          [8, 40, 400],
        ]);
        expect(actual.header, data.header);
      });

      test(
          'should map numeric values according to the given function, name="col_2"',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual =
            data.mapSeries<num, num>((value) => value * 2, name: 'col_2');

        expect(actual.rows, [
          [2, 40, 200],
          [3, 60, 300],
          [4, 80, 400],
        ]);
        expect(actual.header, data.header);
      });

      test(
          'should map numeric values according to the given function, name="col_3"',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual =
            data.mapSeries<num, num>((value) => value * 2, name: 'col_3');

        expect(actual.rows, [
          [2, 20, 400],
          [3, 30, 600],
          [4, 40, 800],
        ]);
        expect(actual.header, data.header);
      });

      test('should throw an error if the series does not exist', () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = () =>
            data.mapSeries<num, num>((value) => value * 2, name: 'col_33');

        expect(actual, throwsException);
      });

      test('should convert values according to the given function', () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.mapSeries<num, String>((value) => value.toString(),
            name: 'col_2');

        expect(actual.rows, [
          [2, '20', 200],
          [3, '30', 300],
          [4, '40', 400],
        ]);
        expect(actual.header, data.header);
      });

      test('should map numeric values according to the given function, index=0',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.mapSeries<num, num>((value) => value * 2, index: 0);

        expect(actual.rows, [
          [4, 20, 200],
          [6, 30, 300],
          [8, 40, 400],
        ]);
        expect(actual.header, data.header);
      });

      test('should map numeric values according to the given function, index=1',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.mapSeries<num, num>((value) => value * 2, index: 1);

        expect(actual.rows, [
          [2, 40, 200],
          [3, 60, 300],
          [4, 80, 400],
        ]);
        expect(actual.header, data.header);
      });

      test('should map numeric values according to the given function, index=2',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = data.mapSeries<num, num>((value) => value * 2, index: 2);

        expect(actual.rows, [
          [2, 20, 400],
          [3, 30, 600],
          [4, 40, 800],
        ]);
        expect(actual.header, data.header);
      });

      test('should throw an error if the index is out of range', () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual =
            () => data.mapSeries<num, num>((value) => value * 2, index: -1);

        expect(actual, throwsRangeError);
      });

      test(
          'should map numeric values according to the given function, discrete series',
          () {
        final data = DataFrame.fromSeries([
          Series('series_1', [1, 2, 3, 2, 1], isDiscrete: true),
          Series('series_2', [10, 22, 33, 44.3, 10]),
          Series('series_3', ['1', 'a', 'b', 'c', 'd']),
        ]);
        final actual =
            data.mapSeries<num, num>((value) => value * 2, name: 'series_1');

        expect(actual.rows, [
          [2, 10, '1'],
          [4, 22, 'a'],
          [6, 33, 'b'],
          [4, 44.3, 'c'],
          [2, 10, 'd'],
        ]);
        expect(actual.header, data.header);
      });

      test('should throw an error if neither "name" nor "index" are passed',
          () {
        final data = DataFrame([
          ['col_1', 'col_2', 'col_3'],
          [2, 20, 200],
          [3, 30, 300],
          [4, 40, 400],
        ]);
        final actual = () => data.mapSeries<num, num>((value) => value * 2);

        expect(actual, throwsException);
      });
    });

    test('should return a zero shape for an empty dataframe', () {
      final dataFrame = DataFrame([]);

      expect(dataFrame.shape, [0, 0]);
      expect(dataFrame.rows, isEmpty);
    });

    test('should preserve row count when the dataframe has no columns', () {
      final dataFrame = DataFrame(
        [<dynamic>[], <dynamic>[]],
        headerExists: false,
      );

      expect(dataFrame.shape, [2, 0]);
      expect(dataFrame.rows, [[], []]);
    });

    test('should return no rows for a dataframe created from no series', () {
      final dataFrame = DataFrame.fromSeries(<Series>[]);

      expect(dataFrame.shape, [0, 0]);
      expect(dataFrame.rows, isEmpty);
    });

    test('should shuffle a dataframe with one row without hanging', () {
      final dataFrame = DataFrame([
        ['value'],
        [42],
      ]);

      final shuffled = dataFrame.shuffle(seed: 1);

      expect(shuffled.header, ['value']);
      expect(shuffled.rows, [
        <dynamic>[42]
      ]);
    });

    test('should produce the same shuffle for the same seed', () {
      final dataFrame = DataFrame([
        ['value'],
        [1],
        [2],
        [3],
      ]);

      expect(
        dataFrame.shuffle(seed: 42).rows,
        dataFrame.shuffle(seed: 42).rows,
      );
    });

    test('should reject sampleFromRows indices outside the row range', () {
      final dataFrame = DataFrame([
        ['value'],
        [42],
      ]);

      expect(() => dataFrame.sampleFromRows([-1]), throwsRangeError);
      expect(() => dataFrame.sampleFromRows([1]), throwsRangeError);
    });

    test('should give index precedence over name in mapSeries', () {
      final dataFrame = DataFrame([
        ['first', 'second'],
        [1, 10],
        [2, 20],
      ]);

      final mapped = dataFrame.mapSeries<num, num>(
        (value) => value * 2,
        index: 0,
        name: 'second',
      );
      final mappedWithMissingName = dataFrame.mapSeries<num, num>(
        (value) => value * 2,
        index: 0,
        name: 'missing',
      );

      expect(mapped.rows, [
        [2, 10],
        [4, 20],
      ]);
      expect(mapped.rows, [
        [2, 10],
        [4, 20],
      ]);
      expect(mappedWithMissingName.rows, mapped.rows);
    });

    test('should cache matrices independently for each dtype', () {
      final dataFrame = DataFrame([
        ['value'],
        [1],
      ]);

      final float32Matrix = dataFrame.toMatrix(DType.float32);
      final float64Matrix = dataFrame.toMatrix(DType.float64);

      expect(dataFrame.toMatrix(DType.float32), same(float32Matrix));
      expect(dataFrame.toMatrix(DType.float64), same(float64Matrix));
      expect(float32Matrix.dtype, DType.float32);
      expect(float64Matrix.dtype, DType.float64);
    });

    test('should throw when converting non-numeric values to a matrix', () {
      final dataFrame = DataFrame([
        ['value'],
        ['not a number'],
      ]);

      expect(() => dataFrame.toMatrix(), throwsException);
    });

    test('should not overwrite an existing JSON file by default', () async {
      final directory = await Directory.systemTemp.createTemp(
        'ml_dataframe_edge_case_',
      );
      final file = File('${directory.path}/data.json');

      try {
        await file.writeAsString('existing content');
        final dataFrame = DataFrame([
          ['value'],
          [42],
        ]);

        await expectLater(dataFrame.saveAsJson(file.path), throwsException);
        expect(await file.readAsString(), 'existing content');
      } finally {
        await directory.delete(recursive: true);
      }
    });
  });
}
