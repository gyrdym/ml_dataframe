import 'package:ml_dataframe/src/data_frame/series.dart';

/// Converts [series] from columns to rows, preserving the order of values.
///
/// Each output row contains values at the same index from every series.
/// Conversion stops when the shortest series ends. Returns no rows when
/// [series] is empty or any series has no values.
///
/// Example:
///
/// ```dart
/// final rows = convertSeriesToRows([
///   Series('name', ['Ana', 'Ben']),
///   Series('score', [10, 8]),
/// ]);
/// // rows: [(Ana, 10), (Ben, 8)]
/// ```
Iterable<Iterable<dynamic>> convertSeriesToRows(Iterable<Series> series) sync* {
  final iterators =
      series.map((series) => series.data.iterator).toList(growable: false);

  while (iterators.isNotEmpty &&
      iterators.fold(true, (isActive, iterator) => iterator.moveNext())) {
    yield iterators.map((iterator) => iterator.current).toList(growable: false);
  }
}
