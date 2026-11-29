import 'dart:math' as math;

import 'package:quiver/iterables.dart';

/// Returns a shuffled list of indices from `0` to [length] - 1.
///
/// For [length] greater than 1, the result is not in the original order.
/// Returns an empty list when [length] is `0`, and `[0]` when it is `1`.
/// Pass [seed] to initialize the random number generator.
///
/// Example:
///
/// ```dart
/// final indices = generateUnorderedIndices(4, 7);
/// // A shuffled permutation, for example: [2, 0, 3, 1]
/// ```
List<int> generateUnorderedIndices(int length, [int? seed]) {
  if (length <= 1) {
    return length == 0 ? [] : [0];
  }

  final generator = math.Random(seed);
  final orderedIndices = List.generate(length, (i) => i);
  final indices = [...orderedIndices].toList()..shuffle(generator);
  bool ensureIndicesAreUnordered() =>
      zip([indices, orderedIndices]).any((pair) => pair.first != pair.last);

  while (!ensureIndicesAreUnordered()) {
    indices.shuffle(generator);
  }

  return indices;
}
