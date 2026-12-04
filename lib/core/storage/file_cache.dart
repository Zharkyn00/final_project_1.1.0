import 'dart:developer' as developer;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Whole-file text cache for API responses (the rates catalogue).
abstract interface class CacheStore {
  Future<String?> read(String name);
  Future<void> write(String name, String contents);
}

class FileCacheStore implements CacheStore {
  FileCacheStore(this._directory);

  factory FileCacheStore.appSupport() =>
      FileCacheStore(getApplicationSupportDirectory());

  final Future<Directory> _directory;

  Future<File> _file(String name) async =>
      File('${(await _directory).path}/$name');

  @override
  Future<String?> read(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      return await file.readAsString();
    } on FileSystemException catch (error) {
      developer.log('Cache read failed: $error', name: 'finwise.cache');
      return null;
    }
  }

  @override
  Future<void> write(String name, String contents) async {
    try {
      final file = await _file(name);
      await file.writeAsString(contents, flush: true);
    } on FileSystemException catch (error) {
      developer.log('Cache write failed: $error', name: 'finwise.cache');
    }
  }
}

class MemoryCacheStore implements CacheStore {
  final Map<String, String> files = {};

  @override
  Future<String?> read(String name) async => files[name];

  @override
  Future<void> write(String name, String contents) async {
    files[name] = contents;
  }
}
