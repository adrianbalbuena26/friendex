import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<void> triggerFileDownload({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  Future<void>.delayed(const Duration(seconds: 2), () {
    web.URL.revokeObjectURL(url);
  });
}

Future<Uint8List?> pickLocalFileBytes({required String accept}) async {
  final completer = Completer<Uint8List?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..style.display = 'none';

  void finish(Uint8List? result) {
    if (!completer.isCompleted) {
      completer.complete(result);
    }
    input.remove();
  }

  input.onchange = (web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      finish(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      finish(null);
      return;
    }
    final reader = web.FileReader();
    reader.onloadend = (web.ProgressEvent _) {
      final result = reader.result;
      if (result != null && result.isA<JSArrayBuffer>()) {
        final buf = (result as JSArrayBuffer).toDart;
        finish(buf.asUint8List());
      } else {
        finish(null);
      }
    }.toJS;
    reader.onerror = ((web.Event _) => finish(null)).toJS;
    reader.readAsArrayBuffer(file);
  }.toJS;

  input.oncancel = (web.Event _) {
    finish(null);
  }.toJS;

  web.document.body?.append(input);
  input.click();
  return completer.future;
}
