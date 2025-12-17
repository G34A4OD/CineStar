
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/user_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../models/models.dart';
import 'login_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserViewModel>(context, listen: false).loadPeliculas();
    });
  }

  @override
  Widget build(BuildContext context) {
     final authVM = Provider.of<AuthViewModel>(context);
     final user = authVM.currentUser;
     final userVM = Provider.of<UserViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${user?.nombre} ${user?.apellido}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authVM.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: userVM.peliculas.length,
        itemBuilder: (ctx, i) {
          final p = userVM.peliculas[i];
          return GestureDetector(
            onTap: () => _showFuncionesSheet(context, p),
            child: Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.grey[800],
                      child: Icon(Icons.movie, size: 64, color: Colors.white24), 
                      // In a real app we would use Image.network
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(p.genero, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        Text('${p.duracion} min', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFuncionesSheet(BuildContext context, Pelicula pelicula) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => FuncionesSheet(peliculaId: pelicula.id!, peliculaTitle: pelicula.titulo),
    );
  }
}

class FuncionesSheet extends StatefulWidget {
  final int peliculaId;
  final String peliculaTitle;

  const FuncionesSheet({super.key, required this.peliculaId, required this.peliculaTitle});

  @override
  State<FuncionesSheet> createState() => _FuncionesSheetState();
}

class _FuncionesSheetState extends State<FuncionesSheet> {
  late Future<List<Funcion>> _funcionesFuture;

  @override
  void initState() {
    super.initState();
    _funcionesFuture = Provider.of<UserViewModel>(context, listen: false).getFuncionesForPelicula(widget.peliculaId);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.peliculaTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text('Funciones Disponibles:', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Funcion>>(
              future: _funcionesFuture,
              builder: (ctx, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.isEmpty) return const Center(child: Text('No hay funciones programadas.'));

                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (ctx, i) {
                    final f = snapshot.data![i];
                    return FuncionAvailabilityItem(funcion: f);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FuncionAvailabilityItem extends StatefulWidget {
  final Funcion funcion;
  const FuncionAvailabilityItem({super.key, required this.funcion});

  @override
  State<FuncionAvailabilityItem> createState() => _FuncionAvailabilityItemState();
}

class _FuncionAvailabilityItemState extends State<FuncionAvailabilityItem> {
  Map<String, dynamic>? _availability;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final av = await Provider.of<UserViewModel>(context, listen: false).checkAvailability(widget.funcion.id!);
    if (mounted) setState(() => _availability = av);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.funcion;
    return Card(
      color: Colors.black38,
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _showPurchaseDialog(context, f),
        child: ListTile(
          leading: const Icon(Icons.confirmation_number_outlined, color: Colors.red),
          title: Text('${f.fecha} - ${f.hora}'),
          subtitle: Text('Precio: \$${f.precio}'),
          trailing: _availability == null 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_availability!['available']} libres', 
                    style: TextStyle(
                      color: (_availability!['available'] as int) > 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold
                    )
                  ),
                  Text('de ${_availability!['total']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
        ),
      ),
    );
  }

  void _showPurchaseDialog(BuildContext context, Funcion f) {
    final seatCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Comprar Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Función: ${f.fecha} @ ${f.hora}'),
            const SizedBox(height: 16),
            TextField(
              controller: seatCtrl, 
              decoration: const InputDecoration(
                labelText: 'Elige tu asiento (Ej: A1)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (seatCtrl.text.isEmpty) return;
              
              final user = Provider.of<AuthViewModel>(context, listen: false).currentUser;
              if (user == null) return;
              
              final error = await Provider.of<UserViewModel>(context, listen: false)
                  .comprarTicket(user, f.id!, seatCtrl.text.toUpperCase());
                  
              if (!mounted) return;
              Navigator.pop(ctx);
              
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Compra exitosa!'), backgroundColor: Colors.green));
                _check(); // Refresh availability
              }
            },
            child: const Text('Comprar'),
          )
        ],
      ),
    );
  }
}
