import 'package:ml_dataframe/ml_dataframe.dart';
import 'package:ml_dataframe/src/data_frame/data_frame_impl.dart';
import 'package:ml_dataframe/src/data_frame/helpers/get_header.dart';
import 'package:ml_dataframe/src/data_selector/data_selector.dart';
import 'package:ml_dataframe/src/numerical_converter/numerical_converter_impl.dart';
import 'package:quiver/iterables.dart';

DataFrame fromRawData(
  Iterable<Iterable<dynamic>> data, {
  bool headerExists = true,
  Iterable<String> predefinedHeader = const [],
  String autoHeaderPrefix = defaultHeaderPrefix,
  Iterable<int> columns = const [],
  Iterable<String> columnNames = const [],
}) {
  final selectedColumnIndices = columns.toList(growable: false);
  final customHeader = predefinedHeader.toList(growable: false);
  final selectedColumnNames =
      selectedColumnIndices.isEmpty && customHeader.isEmpty
          ? columnNames.toSet()
          : const <String>{};
  final hasData = data.isNotEmpty;
  final firstRow = hasData ? data.first : const <dynamic>[];
  final firstRowColumnCount = hasData ? firstRow.length : 0;
  final hasSelectedColumnIndices = selectedColumnIndices.isNotEmpty;

  final columnsNum = hasSelectedColumnIndices
      ? selectedColumnIndices.length
      : hasData
          ? firstRowColumnCount
          : customHeader.length;

  final header = getHeader(
    columnsNum,
    autoHeaderPrefix,
    headerExists && hasData
        ? firstRow.map((dynamic el) => el.toString())
        : const <String>[],
    customHeader,
  ).toList(growable: false);

  if (!hasSelectedColumnIndices &&
      customHeader.isEmpty &&
      selectedColumnNames.isNotEmpty) {
    final missingNames = selectedColumnNames.difference(header.toSet());

    if (missingNames.isNotEmpty) {
      throw ArgumentError.value(
        missingNames,
        'columnNames',
        'Columns do not exist',
      );
    }
  }

  final defaultColumnIndices = count(0).take(columnsNum);

  final filteredColumnIndices = enumerate(header)
      .where((indexedName) => selectedColumnNames.contains(indexedName.value))
      .map((indexedName) => indexedName.index);

  final Iterable<num> requestedColumnIndices;
  if (hasSelectedColumnIndices) {
    requestedColumnIndices = selectedColumnIndices;
  } else if (customHeader.isNotEmpty || selectedColumnNames.isEmpty) {
    requestedColumnIndices = defaultColumnIndices;
  } else {
    requestedColumnIndices = filteredColumnIndices;
  }

  final columnIndices = requestedColumnIndices.toList(growable: false);
  final columnIndexSet = columnIndices.toSet();

  final originalHeadlessData = headerExists ? data.skip(1) : data;

  final selectedData = DataSelector(columnIndexSet).select(
    originalHeadlessData,
    expectedColumnCount: hasData ? firstRowColumnCount : null,
  );

  final selectedHeader = (customHeader.isNotEmpty
          ? enumerate(header)
          : enumerate(header).where((indexedName) => columnIndexSet.isNotEmpty
              ? columnIndexSet.contains(indexedName.index)
              : true))
      .map((indexedName) => indexedName.value);

  return DataFrameImpl(
      selectedData, selectedHeader, const NumericalConverterImpl());
}
