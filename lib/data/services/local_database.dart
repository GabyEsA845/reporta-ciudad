import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Abre (y crea la primera vez) la base SQLite local de la app.
class LocalDatabase {
  LocalDatabase._();

  static const _nombre = 'reporta_ciudad.db';
  static const _version = 1;

  static Database? _db;

  static Future<Database> get instancia async =>
      _db ??= await openDatabase(
        join(await getDatabasesPath(), _nombre),
        version: _version,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE favoritos (
            id TEXT NOT NULL,
            usuario_id TEXT NOT NULL,
            titulo TEXT NOT NULL,
            categoria TEXT NOT NULL,
            latitud REAL NOT NULL,
            longitud REAL NOT NULL,
            imagen_url TEXT,
            guardado_en TEXT NOT NULL,
            PRIMARY KEY (id, usuario_id)
          )
        '''),
      );
}
