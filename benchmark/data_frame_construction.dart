// Results for 50000x40 from `dart benchmark/data_frame_construction.dart` (seconds).
// Dart 3.12.2, macOS x64.
// DataFrame(rows): 0.614
// DataFrame(rows with header): 0.613
// DataFrame(rows; select 4 columns): 0.072
// DataFrame(rows; select columns by name): 0.456
// DataFrame.fromSeries(lazy wrapper): 0.000
// DataFrame.fromSeries + traverse rows: 0.042
// DataFrame.fromMatrix(lazy wrapper): 0.000
// DataFrame.fromMatrix + traverse rows: 0.011
// DataFrame.fromMatrix(select 4 columns): 0.005
// DataFrame.fromRawCsv: 1.104
// DataFrame.fromRawCsv(select 4 columns): 0.653
// DataFrame.fromJson(map): 0.191
// fromCsv(file): 1.110
// fromJson(file): 0.330

import 'dart:io';

import 'package:ml_dataframe/ml_dataframe.dart';

import 'benchmark_support.dart';

void main() async {
  ActionBenchmark(
    'DataFrame(rows) ${benchmarkRowCount}x$benchmarkColumnCount',
    () => BenchmarkData.createDataFrame(),
  ).report();

  ActionBenchmark(
    'DataFrame(rows with header) ${benchmarkRowCount}x$benchmarkColumnCount',
    () => DataFrame(BenchmarkData.rowsWithHeader),
  ).report();

  ActionBenchmark(
    'DataFrame(rows; select 4 columns)',
    () => DataFrame(
      BenchmarkData.rows,
      headerExists: false,
      header: BenchmarkData.header,
      columns: const [0, 2, 4, 6],
    ),
  ).report();

  ActionBenchmark(
    'DataFrame(rows; select columns by name)',
    () => DataFrame(
      BenchmarkData.rows,
      headerExists: false,
      header: BenchmarkData.header,
      columnNames: const ['column_0', 'column_2', 'column_4', 'column_6'],
    ),
  ).report();

  ActionBenchmark(
    'DataFrame.fromSeries(lazy wrapper) ${benchmarkRowCount}x$benchmarkColumnCount',
    () => DataFrame.fromSeries(BenchmarkData.series),
  ).report();

  ActionBenchmark(
    'DataFrame.fromSeries + traverse rows ${benchmarkRowCount}x$benchmarkColumnCount',
    () => BenchmarkData.consumeRows(
      DataFrame.fromSeries(BenchmarkData.series),
    ),
  ).report();

  ActionBenchmark(
    'DataFrame.fromMatrix(lazy wrapper) ${benchmarkRowCount}x$benchmarkColumnCount',
    () => DataFrame.fromMatrix(
      BenchmarkData.matrix,
      header: BenchmarkData.header,
    ),
  ).report();

  ActionBenchmark(
    'DataFrame.fromMatrix + traverse rows ${benchmarkRowCount}x$benchmarkColumnCount',
    () => BenchmarkData.consumeRows(
      DataFrame.fromMatrix(
        BenchmarkData.matrix,
        header: BenchmarkData.header,
      ),
    ),
  ).report();

  ActionBenchmark(
    'DataFrame.fromMatrix(select 4 columns)',
    () => DataFrame.fromMatrix(
      BenchmarkData.matrix,
      header: BenchmarkData.header,
      columns: const [0, 2, 4, 6],
    ),
  ).report();

  ActionBenchmark(
    'DataFrame.fromRawCsv ${benchmarkRowCount}x$benchmarkColumnCount',
    () => DataFrame.fromRawCsv(BenchmarkData.rawCsv),
  ).report();

  ActionBenchmark(
    'DataFrame.fromRawCsv(select 4 columns)',
    () => DataFrame.fromRawCsv(
      BenchmarkData.rawCsv,
      columns: const [0, 2, 4, 6],
    ),
  ).report();

  final jsonMap = BenchmarkData.createDataFrame().toJson();
  ActionBenchmark(
    'DataFrame.fromJson(map) ${benchmarkRowCount}x$benchmarkColumnCount',
    () => DataFrame.fromJson(jsonMap),
  ).report();

  final tempDir = await Directory.systemTemp.createTemp('ml_dataframe_bench_');
  final csvFile = File('${tempDir.path}/data.csv');
  final jsonFile = File('${tempDir.path}/data.json');

  try {
    await csvFile.writeAsString(BenchmarkData.rawCsv);
    await BenchmarkData.createDataFrame().saveAsJson(jsonFile.path);

    final fromCsvBenchmark = AsyncActionBenchmark(
      'fromCsv(file) ${benchmarkRowCount}x$benchmarkColumnCount',
      () => fromCsv(csvFile.path),
    );
    await fromCsvBenchmark.report();

    final fromJsonBenchmark = AsyncActionBenchmark(
      'fromJson(file) ${benchmarkRowCount}x$benchmarkColumnCount',
      () => fromJson(jsonFile.path),
    );
    await fromJsonBenchmark.report();
  } finally {
    await tempDir.delete(recursive: true);
  }
}
