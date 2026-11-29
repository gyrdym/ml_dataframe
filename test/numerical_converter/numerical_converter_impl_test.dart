import 'package:ml_dataframe/src/data_frame/data_frame.dart';
import 'package:ml_dataframe/src/numerical_converter/numerical_converter_impl.dart';
import 'package:test/test.dart';

void main() {
  group('NumericalConverterImpl', () {
    const converter = NumericalConverterImpl();

    test('should convert numbers, strings, booleans, and missing values', () {
      final converted = converter.convertRawData([
        [1, 2.5, '3.25', true, false, null, 'not a number'],
      ]);

      expect(converted, [
        [1.0, 2.5, 3.25, 1.0, 0.0, null, null],
      ]);
    });

    test('should strictly convert numbers and numeric strings', () {
      final converted = converter.convertRawDataStrict([
        [1, 2.5, '3.25'],
      ]);

      expect(converted, [
        [1.0, 2.5, 3.25],
      ]);
    });

    test('should reject invalid values in strict mode', () {
      for (final value in [true, false, null, 'invalid', Object()]) {
        expect(
          () => converter
              .convertRawDataStrict([
                [value],
              ])
              .single
              .single,
          throwsException,
          reason: 'Expected $value to be rejected',
        );
      }
    });

    test('should convert a dataframe and preserve its header', () {
      final source = DataFrame([
        ['number', 'numeric_string', 'invalid_string', 'boolean', 'missing'],
        [1, '2.5', 'not a number', true, null],
      ]);

      final converted = converter.convertDataFrame(source);

      expect(converted.header, source.header);
      expect(converted.rows, [
        [1.0, 2.5, null, 1.0, null],
      ]);
    });

    test('should convert empty input to empty output', () {
      expect(converter.convertRawData([]), isEmpty);
      expect(converter.convertRawDataStrict([]), isEmpty);
    });
  });
}
