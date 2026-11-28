import 'package:benchmark_harness/benchmark_harness.dart';
import 'package:ml_dataframe/ml_dataframe.dart';
import 'package:ml_linalg/linalg.dart';

const benchmarkRowCount = 50000;
const benchmarkColumnCount = 40;

class BenchmarkData {
  static final List<String> header = List.generate(
    benchmarkColumnCount,
    (index) => 'column_$index',
    growable: false,
  );

  static final List<List<num>> rows = List.generate(
    benchmarkRowCount,
    (row) => List<num>.generate(
      benchmarkColumnCount,
      (column) => (row + column) % 1000,
      growable: false,
    ),
    growable: false,
  );

  static final List<List<dynamic>> rowsWithHeader = <List<dynamic>>[
    header,
    ...rows,
  ];

  static final List<Series> series = List.generate(
    benchmarkColumnCount,
    (column) => Series(
      header[column],
      List<num>.generate(
        benchmarkRowCount,
        (row) => (row + column) % 1000,
        growable: false,
      ),
    ),
    growable: false,
  );

  static final Matrix matrix = Matrix.fromList(
    rows.map((row) => row.map((value) => value.toDouble()).toList()).toList(),
  );

  static final String rawCsv = <String>[
    header.join(','),
    ...rows.map((row) => row.join(',')),
  ].join('\n');

  static DataFrame createDataFrame() => DataFrame(
        rows,
        headerExists: false,
        header: header,
      );

  static int consumeRows(DataFrame dataFrame) {
    var valuesCount = 0;
    for (final row in dataFrame.rows) {
      for (final _ in row) {
        valuesCount++;
      }
    }
    return valuesCount;
  }
}

/// Stores the output so the operation's result escapes the timed call.
class ActionBenchmark extends BenchmarkBase {
  ActionBenchmark(String name, this._action) : super(name);

  final Object? Function() _action;
  Object? _result;

  @override
  void run() {
    _result = _action();
  }

  @override
  void exercise() => run();
}

class AsyncActionBenchmark extends AsyncBenchmarkBase {
  AsyncActionBenchmark(String name, this._action) : super(name);

  final Future<Object?> Function() _action;
  Object? _result;

  @override
  Future<void> run() async {
    _result = await _action();
  }
}
