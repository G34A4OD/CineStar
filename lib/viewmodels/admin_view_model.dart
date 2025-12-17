
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../data/database_helper.dart';
import '../models/models.dart';

class AdminViewModel extends ChangeNotifier {
  List<Pelicula> _peliculas = [];
  List<Sala> _salas = [];
  List<Funcion> _funciones = [];
  
  List<Pelicula> get peliculas => _peliculas;
  List<Sala> get salas => _salas;
  List<Funcion> get funciones => _funciones;

  Future<void> loadData() async {
    final db = await DatabaseHelper.instance.database;
    
    final pMaps = await db.query('peliculas');
    _peliculas = pMaps.map((e) => Pelicula.fromMap(Map<String, dynamic>.from(e))).toList();

    final sMaps = await db.query('salas');
    _salas = sMaps.map((e) => Sala.fromMap(Map<String, dynamic>.from(e))).toList();

    final fMaps = await db.query('funciones');
    _funciones = fMaps.map((e) => Funcion.fromMap(Map<String, dynamic>.from(e))).toList();

    notifyListeners();
  }

  Future<void> addPelicula(Pelicula pelicula) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('peliculas', pelicula.toMap());
    await loadData();
  }

  Future<void> updatePelicula(Pelicula pelicula) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'peliculas',
      pelicula.toMap(),
      where: 'id = ?',
      whereArgs: [pelicula.id],
    );
    await loadData();
  }

  Future<void> deletePelicula(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('peliculas', where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  Future<void> addSala(Sala sala) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('salas', sala.toMap());
    await loadData();
  }

  Future<void> updateSala(Sala sala) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'salas',
      sala.toMap(),
      where: 'id = ?',
      whereArgs: [sala.id],
    );
    await loadData();
  }

  Future<void> deleteSala(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('salas', where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  Future<void> addFuncion(Funcion funcion) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('funciones', funcion.toMap());
    await loadData();
  }

  Future<void> updateFuncion(Funcion funcion) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'funciones',
      funcion.toMap(),
      where: 'id = ?',
      whereArgs: [funcion.id],
    );
    await loadData();
  }

  Future<void> deleteFuncion(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('funciones', where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  // --- LOGICA DE NEGOCIO AVANZADA (Vender Ticket) ---
  Future<String?> venderTicket(User admin, int funcionId, String asiento) async {
    final db = await DatabaseHelper.instance.database;

    // 1. Verificar si el asiento está ocupado
    final ticketsConAsiento = await db.query(
      'tickets',
      where: 'funcion_id = ? AND asiento = ?',
      whereArgs: [funcionId, asiento],
    );

    if (ticketsConAsiento.isNotEmpty) {
      return "El asiento $asiento ya está ocupado.";
    }

    // 2. Verificar Sala llena
    // Necesitamos la capacidad de la sala asociada aut la funcion
    // Unir o hacer querys por separado. Haremos por separado por simplicidad.
    final funcionMaps = await db.query('funciones', where: 'id = ?', whereArgs: [funcionId]);
    if (funcionMaps.isEmpty) return "Función no encontrada";
    final funcion = Funcion.fromMap(Map<String, dynamic>.from(funcionMaps.first));

    final salaMaps = await db.query('salas', where: 'id = ?', whereArgs: [funcion.salaId]);
    if (salaMaps.isEmpty) return "Sala no encontrada";
    final sala = Sala.fromMap(Map<String, dynamic>.from(salaMaps.first));

    final ticketsVendidos = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM tickets WHERE funcion_id = ?', [funcionId]
    ));

    if ((ticketsVendidos ?? 0) >= sala.capacidad) {
      return "La sala está llena.";
    }

    // 3. Crear el ticket
    final newTicket = Ticket(
      funcionId: funcionId,
      asiento: asiento,
      fechaCompra: DateTime.now().toIso8601String(),
      adminCreadorId: admin.id,
      adminCreadorNombre: admin.nombre,
    );

    await db.insert('tickets', newTicket.toMap());
    notifyListeners(); // Podria actualizar listas si mostramos conteos
    return null; // Null means success
  }
}
