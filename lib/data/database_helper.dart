
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cinestar.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const integerType = 'INTEGER';
    const integerPKType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT';
    const realType = 'REAL';

    // Users
    await db.execute('''
    CREATE TABLE users (
      id $idType,
      nombre $textType,
      apellido $textType,
      password $textType,
      role $textType
    )
    ''');

    // Peliculas
    await db.execute('''
    CREATE TABLE peliculas (
      id $integerPKType,
      titulo $textType,
      genero $textType,
      duracion $integerType,
      imagen_url $textType
    )
    ''');

    // Salas
    await db.execute('''
    CREATE TABLE salas (
      id $integerPKType,
      nombre $textType,
      capacidad $integerType
    )
    ''');

    // Funciones
    await db.execute('''
    CREATE TABLE funciones (
      id $integerPKType,
      pelicula_id $integerType,
      sala_id $integerType,
      fecha $textType,
      hora $textType,
      precio $realType,
      FOREIGN KEY (pelicula_id) REFERENCES peliculas (id),
      FOREIGN KEY (sala_id) REFERENCES salas (id)
    )
    ''');

    // Tickets
    await db.execute('''
    CREATE TABLE tickets (
      id $integerPKType,
      funcion_id $integerType,
      asiento $textType,
      fecha_compra $textType,
      admin_creador_id $textType,
      admin_creador_nombre $textType,
      FOREIGN KEY (funcion_id) REFERENCES funciones (id)
    )
    ''');

    // SEED DATA
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Admin
    await db.insert('users', User(
      id: 'ADM01', 
      nombre: 'Admin', 
      apellido: 'Super', 
      password: '1234', 
      role: 'ADMIN'
    ).toMap());

    // Some Movies
    await db.insert('peliculas', Pelicula(
      titulo: 'Inception', 
      genero: 'Sci-Fi', 
      duracion: 148, 
      imagenUrl: 'https://placeholder.com/inception'
    ).toMap());
    
    await db.insert('peliculas', Pelicula(
      titulo: 'The Dark Knight', 
      genero: 'Action', 
      duracion: 152, 
      imagenUrl: 'https://placeholder.com/tdk'
    ).toMap());

    // Some Salas
    await db.insert('salas', Sala(
      nombre: 'Sala IMAX', 
      capacidad: 5
    ).toMap()); // Small capacity to test 'sold out' logic easily

     await db.insert('salas', Sala(
      nombre: 'Sala 2D', 
      capacidad: 50
    ).toMap());
  }

  Future<void> close() {
    final db = _database;
    if (db != null) {
      return db.close();
    }
    return Future.value();
  }
}
