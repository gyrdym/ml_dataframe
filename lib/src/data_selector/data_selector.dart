import 'package:quiver/iterables.dart';

class DataSelector {
  DataSelector(this._columnIndices);

  final Set<num> _columnIndices;

  /// Selects columns from [headlessData] and returns the rows lazily.
  ///
  /// Selected values stay in their original order. If no column indices were
  /// set, all values are returned. When [expectedColumnCount] is set, a row
  /// with a different number of values causes an [ArgumentError] during
  /// iteration.
  ///
  /// Example:
  ///
  /// ```dart
  /// final selector = DataSelector({1});
  /// final rows = selector
  ///     .select([[10, 20, 30], [40, 50, 60]], expectedColumnCount: 3)
  ///     .toList();
  /// // rows: [[20], [50]]
  /// ```
  Iterable<Iterable<dynamic>> select(
    Iterable<Iterable<dynamic>> headlessData, {
    int? expectedColumnCount,
  }) sync* {
    var rowIndex = 0;

    for (final row in headlessData) {
      final rowValues = row is List ? row : row.toList(growable: false);

      if (expectedColumnCount != null &&
          rowValues.length != expectedColumnCount) {
        throw ArgumentError(
          'Row $rowIndex has ${rowValues.length} columns; '
          'expected $expectedColumnCount.',
        );
      }

      yield _filterRow(rowValues);
      rowIndex++;
    }
  }

  Iterable<dynamic> _filterRow(Iterable<dynamic> row) =>
      _columnIndices.isNotEmpty
          ? enumerate<dynamic>(row)
              .where((indexed) => _columnIndices.contains(indexed.index))
              .map<dynamic>((indexed) => indexed.value)
          : row;
}
