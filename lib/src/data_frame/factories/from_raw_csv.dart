import 'package:csv/csv.dart';
import 'package:ml_dataframe/src/data_frame/data_frame.dart';
import 'package:ml_dataframe/src/data_frame/factories/from_raw_data.dart';

/// Creates a [DataFrame] from CSV text [rawContent].
///
/// - [fieldDelimiter] separates fields. Defaults to `,`.
/// - [textDelimiter] starts a quoted field. Defaults to `"`.
/// - [textEndDelimiter] ends a quoted field. Defaults to [textDelimiter].
/// - [eol] separates rows. Defaults to `\n`.
/// - [headerExists] indicates whether the first row contains column names.
///   Defaults to `true`.
/// - [header] supplies column names when [headerExists] is `false`.
/// - [autoHeaderPrefix] prefixes generated column names when [headerExists]
///   is `false` and [header] is empty.
/// - [columns] selects columns by zero-based index.
/// - [columnNames] selects columns by name when [columns] and [header] are
///   empty.
///
/// Example:
///
/// ```dart
/// final data = fromRawCsv('''
/// name,score
/// Ana,10
/// Ben,8
/// ''');
/// ```
DataFrame fromRawCsv(
  String rawContent, {
  String fieldDelimiter = defaultFieldDelimiter,
  String textDelimiter = defaultTextDelimiter,
  String? textEndDelimiter,
  String eol = '\n',
  bool headerExists = true,
  Iterable<String> header = const [],
  String autoHeaderPrefix = defaultHeaderPrefix,
  Iterable<int> columns = const [],
  Iterable<String> columnNames = const [],
}) {
  final converter = CsvToListConverter(
    fieldDelimiter: fieldDelimiter,
    textDelimiter: textDelimiter,
    textEndDelimiter: textEndDelimiter ?? textDelimiter,
    eol: eol,
    allowInvalid: false,
  );
  final data = converter.convert(rawContent);

  return fromRawData(
    data,
    headerExists: headerExists,
    predefinedHeader: header,
    autoHeaderPrefix: autoHeaderPrefix,
    columns: columns,
    columnNames: columnNames,
  );
}
