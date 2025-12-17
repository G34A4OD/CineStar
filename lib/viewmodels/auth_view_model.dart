
import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/models.dart';

class AuthViewModel extends ChangeNotifier {
  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<bool> loginAdmin(String id, String nombre, String password) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query(
      'users',
      where: 'id = ? AND nombre = ? AND password = ? AND role = ?',
      whereArgs: [id, nombre, password, 'ADMIN'],
    );

    if (maps.isNotEmpty) {
      _currentUser = User.fromMap(Map<String, dynamic>.from(maps.first));
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> loginUser(String id, String nombre, String apellido) async {
    final db = await DatabaseHelper.instance.database;
    // Check if user exists
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      // User exists, log them in (simple verification for "USER")
       final user = User.fromMap(Map<String, dynamic>.from(maps.first));
       if(user.nombre == nombre && user.apellido == apellido && user.role == 'USER') {
          _currentUser = user;
          notifyListeners();
          return true;
       }
       return false; // ID found but name/lastname mismatch
    } else {
      // Register new user on the fly if not exists (Req says "Registro/Ingreso simple")
      final newUser = User(
        id: id,
        nombre: nombre,
        apellido: apellido,
        password: '', // No password for simple user
        role: 'USER',
      );
      await db.insert('users', newUser.toMap());
      _currentUser = newUser;
      notifyListeners();
      return true;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
