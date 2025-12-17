
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import '../viewmodels/admin_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../models/models.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminViewModel>(context, listen: false).loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);
    final user = authVM.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin: ${user?.nombre} ${user?.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authVM.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.movie), text: 'Películas'),
            Tab(icon: Icon(Icons.room), text: 'Salas'),
            Tab(icon: Icon(Icons.calendar_today), text: 'Funciones'),
            Tab(icon: Icon(Icons.confirmation_number), text: 'Venta'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          PeliculasTab(),
          SalasTab(),
          FuncionesTab(),
          VentaTab(),
        ],
      ),
    );
  }
}

// --- TABS ---

class PeliculasTab extends StatelessWidget {
  const PeliculasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final adminVM = Provider.of<AdminViewModel>(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPeliculaDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: adminVM.peliculas.length,
        itemBuilder: (ctx, i) {
          final p = adminVM.peliculas[i];
          return ListTile(
            leading: const Icon(Icons.movie),
            title: Text(p.titulo),
            subtitle: Text('${p.genero} - ${p.duracion} mins'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditPeliculaDialog(context, p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deletePelicula(context, p),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddPeliculaDialog(BuildContext context) {
    final tituloCtrl = TextEditingController();
    final generoCtrl = TextEditingController();
    final duracionCtrl = TextEditingController(); // Parse to int
    final imgCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva Película'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 8),
            TextField(controller: generoCtrl, decoration: const InputDecoration(labelText: 'Género')),
            const SizedBox(height: 8),
            TextField(controller: duracionCtrl, decoration: const InputDecoration(labelText: 'Duración (min)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'URL Imagen')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final dur = int.tryParse(duracionCtrl.text) ?? 0;
              if (tituloCtrl.text.isNotEmpty && dur > 0) {
                Provider.of<AdminViewModel>(context, listen: false).addPelicula(Pelicula(
                  titulo: tituloCtrl.text,
                  genero: generoCtrl.text,
                  duracion: dur,
                  imagenUrl: imgCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          )
        ],
      ),
    );
  }

  void _showEditPeliculaDialog(BuildContext context, Pelicula p) {
    final tituloCtrl = TextEditingController(text: p.titulo);
    final generoCtrl = TextEditingController(text: p.genero);
    final duracionCtrl = TextEditingController(text: p.duracion.toString());
    final imgCtrl = TextEditingController(text: p.imagenUrl);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Película'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título')),
            const SizedBox(height: 8),
            TextField(controller: generoCtrl, decoration: const InputDecoration(labelText: 'Género')),
            const SizedBox(height: 8),
            TextField(controller: duracionCtrl, decoration: const InputDecoration(labelText: 'Duración (min)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'URL Imagen')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final dur = int.tryParse(duracionCtrl.text) ?? 0;
              if (tituloCtrl.text.isNotEmpty && dur > 0) {
                Provider.of<AdminViewModel>(context, listen: false).updatePelicula(Pelicula(
                  id: p.id,
                  titulo: tituloCtrl.text,
                  genero: generoCtrl.text,
                  duracion: dur,
                  imagenUrl: imgCtrl.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Actualizar'),
          )
        ],
      ),
    );
  }

  void _deletePelicula(BuildContext context, Pelicula p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Película'),
        content: Text('¿Seguro que deseas eliminar "${p.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Provider.of<AdminViewModel>(context, listen: false).deletePelicula(p.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }
}

class SalasTab extends StatelessWidget {
  const SalasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final adminVM = Provider.of<AdminViewModel>(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSalaDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: adminVM.salas.length,
        itemBuilder: (ctx, i) {
          final s = adminVM.salas[i];
          return ListTile(
            leading: const Icon(Icons.chair),
            title: Text(s.nombre),
            subtitle: Text('Capacidad: ${s.capacidad}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditSalaDialog(context, s),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteSala(context, s),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddSalaDialog(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final capCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva Sala'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre Sala')),
            const SizedBox(height: 8),
            TextField(controller: capCtrl, decoration: const InputDecoration(labelText: 'Capacidad'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final cap = int.tryParse(capCtrl.text) ?? 0;
              if (nombreCtrl.text.isNotEmpty && cap > 0) {
                Provider.of<AdminViewModel>(context, listen: false).addSala(Sala(
                  nombre: nombreCtrl.text,
                  capacidad: cap,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          )
        ],
      ),
    );
  }

  void _showEditSalaDialog(BuildContext context, Sala s) {
    final nombreCtrl = TextEditingController(text: s.nombre);
    final capCtrl = TextEditingController(text: s.capacidad.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Sala'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre Sala')),
            const SizedBox(height: 8),
            TextField(controller: capCtrl, decoration: const InputDecoration(labelText: 'Capacidad'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final cap = int.tryParse(capCtrl.text) ?? 0;
              if (nombreCtrl.text.isNotEmpty && cap > 0) {
                Provider.of<AdminViewModel>(context, listen: false).updateSala(Sala(
                  id: s.id,
                  nombre: nombreCtrl.text,
                  capacidad: cap,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Actualizar'),
          )
        ],
      ),
    );
  }

  void _deleteSala(BuildContext context, Sala s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Sala'),
        content: Text('¿Seguro que deseas eliminar "${s.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Provider.of<AdminViewModel>(context, listen: false).deleteSala(s.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }
}

class FuncionesTab extends StatelessWidget {
  const FuncionesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final adminVM = Provider.of<AdminViewModel>(context);
    // Helper to get names
    String getPeliculaName(int id) => adminVM.peliculas.firstWhere((p) => p.id == id, orElse: () => Pelicula(titulo: '?', genero: '', duracion: 0, imagenUrl: '')).titulo;
    String getSalaName(int id) => adminVM.salas.firstWhere((s) => s.id == id, orElse: () => Sala(nombre: '?', capacidad: 0)).nombre;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFuncionDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: adminVM.funciones.length,
        itemBuilder: (ctx, i) {
          final f = adminVM.funciones[i];
          return ListTile(
            leading: const Icon(Icons.calendar_month),
            title: Text(getPeliculaName(f.peliculaId)),
            subtitle: Text('${getSalaName(f.salaId)} - ${f.fecha} ${f.hora} - \$${f.precio}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditFuncionDialog(context, f),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteFuncion(context, f),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddFuncionDialog(BuildContext context) {
    final adminVM = Provider.of<AdminViewModel>(context, listen: false);
    // Simple state for dropdowns
    int? selectedPelicula;
    int? selectedSala;
    final fechaCtrl = TextEditingController(text: '2025-12-16');
    final horaCtrl = TextEditingController(text: '18:00');
    final precioCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Nueva Función'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedPelicula,
                    hint: const Text('Película'),
                    items: adminVM.peliculas.map((p) => DropdownMenuItem(value: p.id, child: Text(p.titulo))).toList(),
                    onChanged: (v) => setState(() => selectedPelicula = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: selectedSala,
                    hint: const Text('Sala'),
                    items: adminVM.salas.map((s) => DropdownMenuItem(value: s.id, child: Text(s.nombre))).toList(),
                    onChanged: (v) => setState(() => selectedSala = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: fechaCtrl, decoration: const InputDecoration(labelText: 'Fecha (YYYY-MM-DD)')),
                  const SizedBox(height: 8),
                  TextField(controller: horaCtrl, decoration: const InputDecoration(labelText: 'Hora (HH:MM)')),
                  const SizedBox(height: 8),
                  TextField(controller: precioCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () {
                  final precio = double.tryParse(precioCtrl.text) ?? 0.0;
                  if (selectedPelicula != null && selectedSala != null && precio > 0) {
                    adminVM.addFuncion(Funcion(
                      peliculaId: selectedPelicula!,
                      salaId: selectedSala!,
                      fecha: fechaCtrl.text,
                      hora: horaCtrl.text,
                      precio: precio,
                    ));
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Guardar'),
              )
            ],
          );
        }
      ),
    );
  }

  void _showEditFuncionDialog(BuildContext context, Funcion f) {
    final adminVM = Provider.of<AdminViewModel>(context, listen: false);
    int? selectedPelicula = f.peliculaId;
    int? selectedSala = f.salaId;
    final fechaCtrl = TextEditingController(text: f.fecha);
    final horaCtrl = TextEditingController(text: f.hora);
    final precioCtrl = TextEditingController(text: f.precio.toString());

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Editar Función'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedPelicula,
                    hint: const Text('Película'),
                    items: adminVM.peliculas.map((p) => DropdownMenuItem(value: p.id, child: Text(p.titulo))).toList(),
                    onChanged: (v) => setState(() => selectedPelicula = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: selectedSala,
                    hint: const Text('Sala'),
                    items: adminVM.salas.map((s) => DropdownMenuItem(value: s.id, child: Text(s.nombre))).toList(),
                    onChanged: (v) => setState(() => selectedSala = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: fechaCtrl, decoration: const InputDecoration(labelText: 'Fecha (YYYY-MM-DD)')),
                  const SizedBox(height: 8),
                  TextField(controller: horaCtrl, decoration: const InputDecoration(labelText: 'Hora (HH:MM)')),
                  const SizedBox(height: 8),
                  TextField(controller: precioCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () {
                  final precio = double.tryParse(precioCtrl.text) ?? 0.0;
                  if (selectedPelicula != null && selectedSala != null && precio > 0) {
                    adminVM.updateFuncion(Funcion(
                      id: f.id,
                      peliculaId: selectedPelicula!,
                      salaId: selectedSala!,
                      fecha: fechaCtrl.text,
                      hora: horaCtrl.text,
                      precio: precio,
                    ));
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Actualizar'),
              )
            ],
          );
        }
      ),
    );
  }

  void _deleteFuncion(BuildContext context, Funcion f) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Función'),
        content: Text('¿Seguro que deseas eliminar esta función?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Provider.of<AdminViewModel>(context, listen: false).deleteFuncion(f.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }
}

class VentaTab extends StatefulWidget {
  const VentaTab({super.key});

  @override
  State<VentaTab> createState() => _VentaTabState();
}

class _VentaTabState extends State<VentaTab> {
  int? _selectedFuncionId;
  final _asientoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final adminVM = Provider.of<AdminViewModel>(context);
    // Helpers
     Pelicula? getPelicula(int id) => adminVM.peliculas.where((p) => p.id == id).firstOrNull;
     Sala? getSala(int id) => adminVM.salas.where((s) => s.id == id).firstOrNull;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          DropdownButtonFormField<int>(
            value: _selectedFuncionId,
            hint: const Text('Seleccionar Función'),
            isExpanded: true,
            items: adminVM.funciones.map((f) {
              final p = getPelicula(f.peliculaId);
              final s = getSala(f.salaId);
              return DropdownMenuItem(
                value: f.id,
                child: Text('${p?.titulo} - ${s?.nombre} (${f.hora})'),
              );
            }).toList(),
            onChanged: (v) => setState(() { _selectedFuncionId = v; }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _asientoController,
            decoration: const InputDecoration(
              labelText: 'Asiento (ej: A1)',
              prefixIcon: Icon(Icons.event_seat),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text('GENERAR TICKET'),
              onPressed: () => _venderTicket(context),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _venderTicket(BuildContext context) async {
    if (_selectedFuncionId == null || _asientoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione función y asiento')));
      return;
    }

    final adminVM = Provider.of<AdminViewModel>(context, listen: false);
    final user = Provider.of<AuthViewModel>(context, listen: false).currentUser!;

    final error = await adminVM.venderTicket(
      user, 
      _selectedFuncionId!, 
      _asientoController.text.toUpperCase()
    );

    if (!mounted) return;

    if (error != null) {
      _showErrorDialog(context, error);
    } else {
      // Success - Show Receipt
      _showReciboDialog(context, _selectedFuncionId!, _asientoController.text.toUpperCase(), user);
      _asientoController.clear();
    }
  }

  void _showErrorDialog(BuildContext context, String msg) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Error'),
      content: Text(msg, style: const TextStyle(color: Colors.red)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ));
  }

  void _showReciboDialog(BuildContext context, int funcionId, String asiento, User admin) {
     final adminVM = Provider.of<AdminViewModel>(context, listen: false);
     final funcion = adminVM.funciones.firstWhere((f) => f.id == funcionId);
     final pelicula = adminVM.peliculas.firstWhere((p) => p.id == funcion.peliculaId);
     final sala = adminVM.salas.firstWhere((s) => s.id == funcion.salaId);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              const Text('TICKET GENERADO', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(height: 32),
              _row('Película:', pelicula.titulo),
              _row('Género:', pelicula.genero),
              _row('Sala:', '${sala.nombre} (ID: ${sala.id})'),
              _row('Fecha:', '${funcion.fecha} ${funcion.hora}'),
              _row('Asiento:', asiento, isBold: true),
              _row('Precio:', '\$${funcion.precio}'),
              const Divider(height: 32),
              const Text('Atendido por:', style: TextStyle(color: Colors.grey)),
              Text('${admin.nombre} (ID: ${admin.id})', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
