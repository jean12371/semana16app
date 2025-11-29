// lib/presentation/screens/auth/register_screen.dart

import 'package:flutter/material.dart';
// 1. CORRECCIÓN: Ajustar la ruta del paquete a 'cocherajean'
import 'package:cocherajean/data/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Llama al servicio de registro
      await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      // Muestra éxito y vuelve a la pantalla de Login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registro exitoso. ¡Inicie sesión ahora!')),
      );
      Navigator.of(context).pop(); 
      
    } catch (e) {
      String errorMessage = 'Error al registrar. Intente con otro email o una contraseña más fuerte.';
      
      // Manejo de errores específicos de Supabase (aunque no todos los errores se exponen como strings simples)
      final errorString = e.toString().toLowerCase();
      
      if (errorString.contains('email rate limit exceeded')) {
        errorMessage = 'Límite de registro excedido. Intente más tarde.';
      } else if (errorString.contains('invalid format') || errorString.contains('password should be at least 6 characters')) {
        errorMessage = 'Formato inválido: Verifique email y que la contraseña tenga 6 caracteres.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registro de Usuario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Contraseña (mín. 6 caracteres)'),
              obscureText: true,
            ),
            SizedBox(height: 24),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _signUp,
                    child: Text('Registrar'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}