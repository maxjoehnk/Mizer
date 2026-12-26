import 'dart:ffi';
import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';
import 'package:mizer/api/plugin/ffi/bindings.dart';
import 'package:mizer/api/plugin/ffi/ffi_pointer.dart';

class QueriesPointer extends FFIPointer<FFIApiHandle> {
  final FFIBindings _bindings;

  QueriesPointer(this._bindings, super.ptr);

  CountIssuesResult countIssues() {
    return _bindings.count_issues(ptr);
  }

  CountIssuesResult countNodeIssues(String path) {
    return using((arena) {
      var ffiId = path.toNativeUtf8(allocator: arena);
      var result = _bindings.count_node_issues(ptr, ffiId.cast<ffi.Char>());

      return result;
    });
  }

  @override
  void disposePointer(Pointer<FFIApiHandle> _ptr) {
  }
}
