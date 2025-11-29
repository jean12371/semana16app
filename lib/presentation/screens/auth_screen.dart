import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cocherajean/config/constants.dart'; // Importa la instancia 'supabase'

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSigningUp = false; // Alterna entre Iniciar Sesión y Registrarse
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    setState(() {
      _isLoading = true;
    });

    // 🔑 CORRECCIÓN EXTREMA: Eliminar todos los espacios en blanco, tabulaciones y saltos de línea.
    // Esto asegura que Supabase reciba una cadena perfectamente limpia.
    final email = _emailController.text.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    final password = _passwordController.text.trim();

    try {
      if (_isSigningUp) {
        // --- REGISTRO ---
        await supabase.auth.signUp(
          email: email,
          password: password,
        );
        _showSnackbar('✅ Registro exitoso. Revisa tu correo electrónico para confirmar.', color: Colors.green);
      } else {
        // --- INICIO DE SESIÓN ---
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
        // Si tiene éxito, la redirección se maneja en el widget principal (main.dart)
      }
    } on AuthException catch (e) {
      // Muestra el mensaje de error específico de Supabase
      _showSnackbar('Error de Autenticación: ${e.message}', color: Colors.red);
    } catch (e) {
      _showSnackbar('Ocurrió un error inesperado: ${e.toString()}', color: Colors.red);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackbar(String message, {Color color = Colors.grey}) {
    // Verificar si el widget está montado antes de mostrar el Snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSigningUp ? '👤 Registrar Operador' : '🔑 Iniciar Sesión'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 4, // Añade una ligera sombra
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isSigningUp ? 'Crea una cuenta de operador' : 'Bienvenido de vuelta',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Correo Electrónico',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _handleAuth,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 5,
                ),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isSigningUp ? 'Registrarse' : 'Iniciar Sesión', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              
              const SizedBox(height: 20),
              
              TextButton(
                onPressed: () {
                  setState(() {
                    _isSigningUp = !_isSigningUp;
                  });
                },
                child: Text(
                  _isSigningUp 
                      ? '¿Ya tienes cuenta? Inicia Sesión'
                      : '¿Eres un nuevo operador? Regístrate aquí',
                  style: const TextStyle(color: Colors.blueGrey, decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}