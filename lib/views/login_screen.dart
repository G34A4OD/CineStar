
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_view_model.dart';
import 'admin_dashboard.dart';
import 'user_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isAdmin = false;

  // Controllers
  final _idController = TextEditingController();
  final _nombreController = TextEditingController(); // Used as Name or Name field
  final _apellidoController = TextEditingController(); // Only for User
  final _passwordController = TextEditingController(); // Only for Admin

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.movie_creation_outlined, size: 80, color: Color(0xFFD32F2F)),
              const SizedBox(height: 16),
              const Text(
                'CineStar',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 48),
              
              // Role Switch
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Usuario'),
                    selected: !_isAdmin,
                    onSelected: (selected) {
                      setState(() {
                        _isAdmin = !selected;
                        _clearControllers();
                      });
                    },
                  ),
                  const SizedBox(width: 16),
                  ChoiceChip(
                    label: const Text('Admin'),
                    selected: _isAdmin,
                    onSelected: (selected) {
                      setState(() {
                        _isAdmin = selected;
                         _clearControllers();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Form
              TextField(
                controller: _idController,
                decoration: const InputDecoration(labelText: 'ID / Documento'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 16),
              
              if (!_isAdmin) ...[
                TextField(
                  controller: _apellidoController,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                ),
              ],

              if (_isAdmin) ...[
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                ),
              ],
              
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  child: Text(_isAdmin ? 'INGRESAR COMO ADMIN' : 'INGRESAR'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearControllers() {
    _idController.clear();
    _nombreController.clear();
    _apellidoController.clear();
    _passwordController.clear();
  }

  Future<void> _handleLogin() async {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    bool success = false;

    if (_isAdmin) {
      if (_idController.text.isEmpty || _nombreController.text.isEmpty || _passwordController.text.isEmpty) {
        _showError('Por favor complete todos los campos.');
        return;
      }
      success = await authVM.loginAdmin(
        _idController.text.trim(),
        _nombreController.text.trim(),
        _passwordController.text.trim(),
      );
    } else {
      if (_idController.text.isEmpty || _nombreController.text.isEmpty || _apellidoController.text.isEmpty) {
        _showError('Por favor complete todos los campos.');
        return;
      }
      success = await authVM.loginUser(
        _idController.text.trim(),
        _nombreController.text.trim(),
        _apellidoController.text.trim(),
      );
    }

    if (success) {
      if (!mounted) return;
      if (_isAdmin) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UserDashboard()));
      }
    } else {
      if (!mounted) return;
      _showError('Credenciales incorrectas');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }
}
