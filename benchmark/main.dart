import 'data_frame_construction.dart' as data_frame_construction;
import 'data_frame_operations.dart' as data_frame_operations;
import 'series_operations.dart' as series_operations;

Future<void> main() async {
  await data_frame_construction.main();
  await data_frame_operations.main();
  series_operations.main();
}
