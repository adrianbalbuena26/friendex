import 'dart:convert';
import 'dart:typed_data';

import 'web_io_stub.dart' if (dart.library.js_interop) 'web_io_web.dart';

class WebIoService {
  Future<void> downloadTextFile({
    required String content,
    required String fileName,
    required String mimeType,
  }) {
    return triggerFileDownload(
      bytes: Uint8List.fromList(utf8.encode(content)),
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  Future<void> downloadBinaryFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return triggerFileDownload(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  Future<Uint8List?> pickImageBytes() => pickLocalFileBytes(accept: 'image/*');

  Future<Uint8List?> pickZipBytes() =>
      pickLocalFileBytes(accept: '.zip,application/zip,application/octet-stream');
}
