import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
// Desktop (Windows/macOS/Linux) FFI factory.
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
// Web factory (uses IndexedDB via sqlite3.wasm).
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    as ffi_web;

import '../../core/constants/app_constants.dart';
import '../models/photo.dart';
import '../models/project.dart';

/// Thin singleton wrapper around the sqflite database.
///
/// Owns opening the database, creating the schema, and applying migrations.
/// Repositories use [database] to run their queries.
///
/// Platform note: the default `sqflite` factory only works on Android/iOS.
/// On Windows/macOS/Linux we use `sqflite_common_ffi`, and on web
/// `sqflite_common_ffi_web`. [database] lazily installs the correct factory.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;
  bool _factoryReady = false;

  /// Installs the platform-appropriate database factory. Idempotent.
  Future<void> _ensureFactory() async {
    if (_factoryReady) return;

    if (kIsWeb) {
      // Web: use the WASM-backed factory. Loads sqlite3.wasm + drl file.
      databaseFactory = ffi_web.databaseFactoryFfiWeb;
    } else if (Platform.isWindows ||
        Platform.isLinux ||
        Platform.isMacOS) {
      // Desktop: native FFI.
      ffi.sqfliteFfiInit();
      databaseFactory = ffi.databaseFactoryFfi;
    }
    // On Android/iOS the default factory is correct, so we leave it.

    _factoryReady = true;
  }

  /// Lazily opens (and caches) the database connection.
  Future<Database> get database async {
    await _ensureFactory();
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, AppConstants.dbFileName);

    return openDatabase(
      fullPath,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        // Required for ON DELETE CASCADE on the photos foreign key.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(Project.createTableSql);
        await db.execute(Photo.createTableSql);
      },
      // Migrations for future schema versions go here.
      onUpgrade: (db, oldVersion, newVersion) async {},
    );
  }

  /// Closes the database. Mostly useful for tests.
  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
