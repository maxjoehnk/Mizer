import 'package:mizer/api/plugin/ffi/queries.dart';
import 'package:mizer/protos/ui.pb.dart';

abstract class UiApi {
  Stream<ShowDialog> dialogRequests();

  Future<TabularData> showTable(String table, List<String> arguments);

  Future<void> commandLineExecute(String command);

  Future<QueriesPointer> openQueriesPointer();

  Future<List<IssueDetails>> listIssues();
}
