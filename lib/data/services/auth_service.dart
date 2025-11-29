// lib/data/services/auth_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
// Mantener este import, ya que usa la ruta completa del paquete:
import 'package:cocherajean/config/constants.dart'; // *Asegúrate de usar 'cocherajean' si ese es el nombre de tu proyecto*
import 'package:cocherajean/data/models/user_profile.dart'; // *Ajustar el nombre del paquete aquí también*

// ❌ ELIMINAR ESTE IMPORT DUPLICADO QUE CAUSA ADVERTENCIAS Y POSIBLES ERRORES DE COMPILACIÓN:
// import '../../config/constants.dart'; 

class AuthService {
  // 🚪 Iniciar Sesión con Email y Contraseña
  Future<void> signIn({required String email, required String password}) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // 📝 Registrar Nuevo Usuario
  Future<void> signUp({required String email, required String password}) async {
    // Nota: El trigger SQL en Supabase creará el perfil con rol 'client'
    await supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  // 🚪 Cerrar Sesión
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // 👤 Obtener Perfil del Usuario y su Rol
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      return null;
    }

    try {
      // Obtener el perfil de la tabla 'profiles'
      final response = await supabase
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .single();

      return UserProfile.fromMap(response);
    } on PostgrestException catch (e) {
      // Esto puede ocurrir si el trigger falló o el perfil no existe
      print('Error al obtener perfil: $e');
      return null;
    } catch (e) {
      print('Error desconocido al obtener perfil: $e');
      return null;
    }
  }

  // 🔑 Escucha de cambios de autenticación
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;
}