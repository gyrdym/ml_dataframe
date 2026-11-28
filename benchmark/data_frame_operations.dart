// Results for 50000x40 from `dart benchmark/data_frame_operations.dart` (seconds).
// Dart 3.12.2, macOS x64.
// DataFrame.shape: 0.000
// DataFrame.header: 0.000
// DataFrame.rows getter: 0.000
// DataFrame.series getter: 0.000
// DataFrame[index]: 0.000
// DataFrame[name]: 0.000
// DataFrame.sampleFromSeries(indices): 0.000
// DataFrame.sampleFromSeries(names): 0.000
// DataFrame.sampleFromRows (25000 rows): 0.642
// DataFrame.addSeries: 0.000
// DataFrame.dropSeries(indices): 0.000
// DataFrame.dropSeries(names): 0.000
// DataFrame.toMatrix(cached): 0.000
// DataFrame.toMatrix(cold; includes DataFrame creation): 1.068
// DataFrame.shuffle: 1.357
// DataFrame.map: 1.256
// DataFrame.mapSeries: 0.000
// DataFrame.toJson: 0.305
// DataFrame.toString: 0.003
// DataFrame.saveAsJson(file): 0.494

import 'dart:io';

import 'package:ml_dataframe/ml_dataframe.dart';
import 'package:ml_linalg/linalg.dart';

import 'benchmark_support.dart';

void main() async {
  final source = BenchmarkData.createDataFrame();
  final newSeries = Series(
    'new_column',
    List<num>.generate(benchmarkRowCount, (index) => index % 7),
  );
  final rowIndices = List<int>.generate(
    benchmarkRowCount ~/ 2,
    (index) => index * 2,
  );
  final seriesIndices = [0, 2, 4, 6];
  final seriesNames = [
    BenchmarkData.header[0],
    BenchmarkData.header[2],
    BenchmarkData.header[4],
    BenchmarkData.header[6],
  ];

  final benchmarks = <ActionBenchmark>[
    ActionBenchmark('DataFrame.shape', () => source.shape),
    ActionBenchmark('DataFrame.header', () => source.header),
    ActionBenchmark('DataFrame.rows getter', () => source.rows),
    ActionBenchmark('DataFrame.series getter', () => source.series),
    ActionBenchmark('DataFrame[index]', () => source[3]),
    ActionBenchmark('DataFrame[name]', () => source[BenchmarkData.header[3]]),
    ActionBenchmark(
      'DataFrame.sampleFromSeries(indices)',
      () => source.sampleFromSeries(indices: seriesIndices),
    ),
    ActionBenchmark(
      'DataFrame.sampleFromSeries(names)',
      () => source.sampleFromSeries(names: seriesNames),
    ),
    ActionBenchmark(
      'DataFrame.sampleFromRows (${rowIndices.length} rows)',
      () => source.sampleFromRows(rowIndices),
    ),
    ActionBenchmark('DataFrame.addSeries', () => source.addSeries(newSeries)),
    ActionBenchmark(
      'DataFrame.dropSeries(indices)',
      () => source.dropSeries(indices: seriesIndices),
    ),
    ActionBenchmark(
      'DataFrame.dropSeries(names)',
      () => source.dropSeries(names: seriesNames),
    ),
    ActionBenchmark(
      'DataFrame.toMatrix(cached)',
      () => source.toMatrix(DType.float32),
    ),
    ActionBenchmark(
      'DataFrame.toMatrix(cold; includes DataFrame creation)',
      () => BenchmarkData.createDataFrame().toMatrix(DType.float32),
    ),
    ActionBenchmark('DataFrame.shuffle', () => source.shuffle(seed: 42)),
    ActionBenchmark(
      'DataFrame.map',
      () => source.map<num, num>((value) => value + 1),
    ),
    ActionBenchmark(
      'DataFrame.mapSeries',
      () => source.mapSeries<num, num>(
        (value) => value + 1,
        index: 3,
      ),
    ),
    ActionBenchmark('DataFrame.toJson', () => source.toJson()),
    ActionBenchmark('DataFrame.toString', () => source.toString()),
  ];

  for (final benchmark in benchmarks) {
    benchmark.report();
  }

  final tempDir = await Directory.systemTemp.createTemp('ml_dataframe_bench_');
  final jsonFile = File('${tempDir.path}/output.json');
  try {
    final saveBenchmark = AsyncActionBenchmark(
      'DataFrame.saveAsJson(file)',
      () => source.saveAsJson(jsonFile.path, rewrite: true),
    );
    await saveBenchmark.report();
  } finally {
    await tempDir.delete(recursive: true);
  }
}
