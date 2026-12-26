import 'package:flutter/services.dart';
import 'package:mizer/api/plugin/ffi/api.dart';
import 'package:mizer/api/plugin/ffi/bindings.dart';
import 'package:mizer/api/plugin/ffi/queries.dart';
import 'package:mizer/protos/ui.pb.dart';

import 'package:mizer/api/contracts/ui.dart';

class UiPluginApi implements UiApi {
  final MethodChannel channel = const MethodChannel("mizer.live/ui");
  final EventChannel showDialogEvents = const EventChannel("mizer.live/ui/dialog/show");
  final FFIBindings _bindings;

  UiPluginApi(this._bindings);

  @override
  Stream<ShowDialog> dialogRequests() {
    return showDialogEvents.receiveBroadcastStream()
        .map((buffer) => ShowDialog.fromBuffer(_convertBuffer(buffer)));
  }

  @override
  Future<TabularData> showTable(String table, List<String> arguments) async {
    var response = await this.channel.invokeMethod("showTable", [table, arguments]);

    return TabularData.fromBuffer(_convertBuffer(response));
  }

  static List<int> _convertBuffer(List<Object> response) {
    return response.map((dynamic e) => e as int).toList();
  }

  @override
  Future<void> commandLineExecute(String command) {
    return this.channel.invokeMethod("commandLineExecute", command);
  }

  @override
  Future<List<IssueDetails>> listIssues() async {
    List<dynamic>? response = await this.channel.invokeListMethod("listIssues");

    return response!.map((issue) => IssueDetails.fromBuffer(_convertBuffer(issue))).toList();
  }

  Future<QueriesPointer> openQueriesPointer() async {
    int pointer = await this.channel.invokeMethod("ffiApiHandle");
    return _bindings.openQueriesPointer(pointer);
  }
}
