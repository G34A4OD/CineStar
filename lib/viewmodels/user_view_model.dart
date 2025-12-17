
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../data/database_helper.dart';
import '../models/models.dart';

class UserViewModel extends ChangeNotifier {
  List<Pelicula> _peliculas = [];
  
  List<Pelicula> get peliculas => _peliculas;

  Future<void> loadPeliculas() async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('peliculas');
    _peliculas = maps.map((e) => Pelicula.fromMap(Map<String, dynamic>.from(e))).toList();
    notifyListeners();
  }

  Future<List<Funcion>> getFuncionesForPelicula(int peliculaId) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query(
      'funciones',
      where: 'pelicula_id = ?',
      whereArgs: [peliculaId],
    );
    return maps.map((e) => Funcion.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  Future<Map<String, dynamic>> checkAvailability(int funcionId) async {
    final db = await DatabaseHelper.instance.database;
    
    // Get Funcion & Sala info
     final fMaps = await db.query('funciones', where: 'id = ?', whereArgs: [funcionId]);
     if (fMaps.isEmpty) return {'available': 0, 'total': 0};
     final funcion = Funcion.fromMap(Map<String, dynamic>.from(fMaps.first));

     final sMaps = await db.query('salas', where: 'id = ?', whereArgs: [funcion.salaId]);
     if (sMaps.isEmpty) return {'available': 0, 'total': 0};
     final sala = Sala.fromMap(Map<String, dynamic>.from(sMaps.first));

     // Count Sold
     final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM tickets WHERE funcion_id = ?', [funcionId]
     )) ?? 0;

     return {
       'available': sala.capacidad - count,
       'total': sala.capacidad
     };
  }

  Future<String?> comprarTicket(User user, int funcionId, String asiento) async {
    final db = await DatabaseHelper.instance.database;

    // 1. Check if seat is occupied
    final ticketsConAsiento = await db.query(
      'tickets',
      where: 'funcion_id = ? AND asiento = ?',
      whereArgs: [funcionId, asiento],
    );

    if (ticketsConAsiento.isNotEmpty) {
      return "El asiento $asiento ya está ocupado.";
    }

    // 2. Check Capacity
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

    // 3. Create Ticket
    // Note: adminCreadorId is reused for "user buyer" here, effectively tracking who bought it.
    final newTicket = Ticket(
      funcionId: funcionId,
      asiento: asiento,
      fechaCompra: DateTime.now().toIso8601String(),
      adminCreadorId: user.id, // Storing user ID
      adminCreadorNombre: user.nombre, // Storing user Name
    );

    await db.insert('tickets', newTicket.toMap());
    notifyListeners();
    return null; // Success
  }
}
