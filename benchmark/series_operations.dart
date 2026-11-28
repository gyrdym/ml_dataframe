// Results for 50000000 values from `dart benchmark/series_operations.dart` (seconds).
// Dart 3.12.2, macOS x64.
// Series(data): 0.000
// Series(data, isDiscrete: true): 0.552
// Series.fromJson: 0.553
// Series.name: 0.000
// Series.data: 0.000
// Series.isDiscrete: 0.000
// Series.discreteValues: 0.000
// Series.toJson: 0.402
// Series.toString: 3.215

import 'package:ml_dataframe/ml_dataframe.dart';

import 'benchmark_support.dart';

const rowCount = 50000000;

void main() {
  final data = List<num>.generate(rowCount, (index) => index % 1000);
  final continuousSeries = Series('continuous', data);
  final discreteSeries = Series('discrete', data, isDiscrete: true);
  final discreteJson = discreteSeries.toJson();

  final benchmarks = <ActionBenchmark>[
    ActionBenchmark(
      'Series(data) $rowCount values',
      () => Series('continuous', data),
    ),
    ActionBenchmark(
      'Series(data, isDiscrete: true) $rowCount values',
      () => Series('discrete', data, isDiscrete: true),
    ),
    ActionBenchmark('Series.fromJson', () => Series.fromJson(discreteJson)),
    ActionBenchmark('Series.name', () => continuousSeries.name),
    ActionBenchmark('Series.data', () => continuousSeries.data),
    ActionBenchmark('Series.isDiscrete', () => discreteSeries.isDiscrete),
    ActionBenchmark(
      'Series.discreteValues',
      () => discreteSeries.discreteValues,
    ),
    ActionBenchmark('Series.toJson', () => discreteSeries.toJson()),
    ActionBenchmark('Series.toString', () => continuousSeries.toString()),
  ];

  for (final benchmark in benchmarks) {
    benchmark.report();
  }
}
