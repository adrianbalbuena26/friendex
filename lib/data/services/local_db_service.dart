import 'dart:convert';
import 'dart:typed_data';
import 'package:idb_shim/idb_shim.dart';

import 'idb_factory_stub.dart'
    if (dart.library.js_interop) 'idb_factory_web.dart';

/// 100% local on-device IndexedDB persistence for Friendex.
/// Stores structured JSON state and binary photo/avatar blobs with zero cloud sync.
class LocalDbService {
  LocalDbService({IdbFactory? factory})
      : _factory = factory ?? resolveIdbFactory();

  static const _dbName = 'friendex_local_db';
  static const _dbVersion = 1;
  static const _stateStore = 'state';
  static const _mediaStore = 'media';

  final IdbFactory _factory;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    _db = await _factory.open(
      _dbName,
      version: _dbVersion,
      onUpgradeNeeded: (VersionChangeEvent event) {
        final db = event.database;
        if (!db.objectStoreNames.contains(_stateStore)) {
          db.createObjectStore(_stateStore);
        }
        if (!db.objectStoreNames.contains(_mediaStore)) {
          db.createObjectStore(_mediaStore);
        }
      },
    );
    return _db!;
  }

  Future<String?> readStateJson(String key) async {
    final db = await _open();
    final txn = db.transaction(_stateStore, idbModeReadOnly);
    final raw = await txn.objectStore(_stateStore).getObject(key);
    await txn.completed;
    return raw as String?;
  }

  Future<void> writeStateJson(String key, String jsonValue) async {
    final db = await _open();
    final txn = db.transaction(_stateStore, idbModeReadWrite);
    await txn.objectStore(_stateStore).put(jsonValue, key);
    await txn.completed;
  }

  Future<void> saveMediaBytes(String id, Uint8List bytes) async {
    final db = await _open();
    final txn = db.transaction(_mediaStore, idbModeReadWrite);
    await txn.objectStore(_mediaStore).put(base64Encode(bytes), id);
    await txn.completed;
  }

  Future<Uint8List?> readMediaBytes(String id) async {
    final db = await _open();
    final txn = db.transaction(_mediaStore, idbModeReadOnly);
    final raw = await txn.objectStore(_mediaStore).getObject(id);
    await txn.completed;
    if (raw is String && raw.isNotEmpty) {
      return base64Decode(raw);
    }
    return null;
  }

  Future<Map<String, Uint8List>> readAllMedia() async {
    final db = await _open();
    final txn = db.transaction(_mediaStore, idbModeReadOnly);
    final store = txn.objectStore(_mediaStore);
    final result = <String, Uint8List>{};
    await for (final cursor in store.openCursor(autoAdvance: true)) {
      final key = cursor.key.toString();
      final val = cursor.value;
      if (val is String && val.isNotEmpty) {
        result[key] = base64Decode(val);
      }
    }
    await txn.completed;
    return result;
  }

  Future<void> clearAllMedia() async {
    final db = await _open();
    final txn = db.transaction(_mediaStore, idbModeReadWrite);
    await txn.objectStore(_mediaStore).clear();
    await txn.completed;
  }
}
