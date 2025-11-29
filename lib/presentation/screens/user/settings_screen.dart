// lib/presentation/screens/user/settings_screen.dart

import 'package:flutter/material.dart';
// 1. CORRECCIÓN: Ajustar las rutas del paquete a 'cocherajean'
import 'package:cocherajean/data/services/auth_service.dart';
// 2. CORRECCIÓN: Importar constantes para acceder a 'supabase'
import 'package:cocherajean/config/constants.dart';


class SettingsScreen extends StatelessWidget {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    // Es seguro usar `!` aquí porque esta pantalla solo se accede post-login.
    final currentUserId = supabase.auth.currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        title: Text('Configuración y Cuenta 👤'),
      ),
      body: ListView(
        children: [
          // Sección de Perfil
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Ver mi Perfil'),
            // Usamos la variable local para el ID
            subtitle: Text('ID de usuario: $currentUserId'), 
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Funcionalidad de perfil en desarrollo.')),
              );
            },
          ),
          Divider(),
          // Opción de Cerrar Sesión
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () async {
              await _authService.signOut();
              // La redirección es automática tras el cierre de sesión
            },
          ),
        ],
      ),
    );
  }
}