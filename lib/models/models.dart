
class User {
  final String id;
  final String nombre;
  final String apellido;
  final String password;
  final String role; // 'ADMIN' or 'USER'

  User({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'password': password,
      'role': role,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      password: map['password'],
      role: map['role'],
    );
  }
}

class Pelicula {
  final int? id;
  final String titulo;
  final String genero;
  final int duracion; // in minutes
  final String imagenUrl;

  Pelicula({
    this.id,
    required this.titulo,
    required this.genero,
    required this.duracion,
    required this.imagenUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'genero': genero,
      'duracion': duracion,
      'imagen_url': imagenUrl,
    };
  }

  factory Pelicula.fromMap(Map<String, dynamic> map) {
    return Pelicula(
      id: map['id'],
      titulo: map['titulo'],
      genero: map['genero'],
      duracion: map['duracion'],
      imagenUrl: map['imagen_url'],
    );
  }
}

class Sala {
  final int? id;
  final String nombre;
  final int capacidad;

  Sala({
    this.id,
    required this.nombre,
    required this.capacidad,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'capacidad': capacidad,
    };
  }

  factory Sala.fromMap(Map<String, dynamic> map) {
    return Sala(
      id: map['id'],
      nombre: map['nombre'],
      capacidad: map['capacidad'],
    );
  }
}

class Funcion {
  final int? id;
  final int peliculaId;
  final int salaId;
  final String fecha; // YYYY-MM-DD
  final String hora; // HH:MM
  final double precio;

  Funcion({
    this.id,
    required this.peliculaId,
    required this.salaId,
    required this.fecha,
    required this.hora,
    required this.precio,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pelicula_id': peliculaId,
      'sala_id': salaId,
      'fecha': fecha,
      'hora': hora,
      'precio': precio,
    };
  }

  factory Funcion.fromMap(Map<String, dynamic> map) {
    return Funcion(
      id: map['id'],
      peliculaId: map['pelicula_id'],
      salaId: map['sala_id'],
      fecha: map['fecha'],
      hora: map['hora'],
      precio: map['precio'],
    );
  }
}

class Ticket {
  final int? id;
  final int funcionId;
  final String asiento;
  final String fechaCompra;
  final String adminCreadorId;
  final String adminCreadorNombre;

  Ticket({
    this.id,
    required this.funcionId,
    required this.asiento,
    required this.fechaCompra,
    required this.adminCreadorId,
    required this.adminCreadorNombre,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'funcion_id': funcionId,
      'asiento': asiento,
      'fecha_compra': fechaCompra,
      'admin_creador_id': adminCreadorId,
      'admin_creador_nombre': adminCreadorNombre,
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'],
      funcionId: map['funcion_id'],
      asiento: map['asiento'],
      fechaCompra: map['fecha_compra'],
      adminCreadorId: map['admin_creador_id'],
      adminCreadorNombre: map['admin_creador_nombre'],
    );
  }
}
