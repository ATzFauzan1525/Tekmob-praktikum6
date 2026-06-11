import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/rekam_lapangan.dart';

class PenyimpananLokal {
  static Database? _db;
  static const String _namaDb = 'rekam_lapangan.db';
  static const String _namaTable = 'rekaman';

  PenyimpananLokal._();
  static final PenyimpananLokal instance = PenyimpananLokal._();

  Future<Database> get db async {
    _db ??= await _bukaDb();
    return _db!;
  }

  Future<Database> _bukaDb() async {
    final lokasi = await getDatabasesPath();
    final path = join(lokasi, _namaDb);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_namaTable (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            judul     TEXT    NOT NULL,
            catatan   TEXT    NOT NULL,
            lat       REAL    NOT NULL,
            lng       REAL    NOT NULL,
            foto_path TEXT,
            waktu     TEXT    NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> simpan(RekamLapangan data) async {
    final koneksi = await db;
    return await koneksi.insert(
      _namaTable,
      data.keMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<RekamLapangan>> ambilSemua() async {
    final koneksi = await db;
    final hasil = await koneksi.query(_namaTable, orderBy: 'id DESC');
    return hasil.map((e) => RekamLapangan.dariMap(e)).toList();
  }

  Future<RekamLapangan?> ambilSatu(int id) async {
    final koneksi = await db;
    final hasil = await koneksi.query(
      _namaTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (hasil.isEmpty) return null;
    return RekamLapangan.dariMap(hasil.first);
  }

  Future<int> hapus(int id) async {
    final koneksi = await db;
    return await koneksi.delete(
      _namaTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> jumlahData() async {
    final koneksi = await db;
    final hasil = await koneksi.rawQuery('SELECT COUNT(*) FROM $_namaTable');
    return Sqflite.firstIntValue(hasil) ?? 0;
  }
}
