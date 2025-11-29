import 'dart:async'; 

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Asegúrate de que esta ruta sea correcta para acceder a la instancia `supabase`
import 'package:cocherajean/config/constants.dart'; 

// Importa tus pantallas
import 'package:cocherajean/presentation/screens/check_in_out_screen.dart';
import 'package:cocherajean/presentation/screens/auth_screen.dart';
import 'package:cocherajean/presentation/screens/user/home_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Supabase usando las credenciales
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cocherajean App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        // Define el color de fondo (coincide con tus capturas)
        scaffoldBackgroundColor: const Color(0xFFF7F0FA), 
      ),
      home: const AuthRedirector(), // Usa el widget que maneja la redirección
    );
  }
}

// =================================================================
// WIDGET CORREGIDO: Maneja la redirección basada en la Sesión y el ROL
// =================================================================

class AuthRedirector extends StatefulWidget {
  const AuthRedirector({super.key});

  @override
  State<AuthRedirector> createState() => _AuthRedirectorState();
}

class _AuthRedirectorState extends State<AuthRedirector> {
  late final StreamSubscription<AuthState> _authStateSubscription;

  @override
  void initState() {
    super.initState();
    
    // Suscribirse para escuchar los eventos de autenticación
    _authStateSubscription = supabase.auth.onAuthStateChange.listen((data) {
      
      // La navegación debe ocurrir después de que el widget ha sido construido
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final session = data.session;
        final AuthChangeEvent event = data.event;
        
        // Diagnóstico útil en la consola
        print('--- EVENTO DE AUTH ---');
        print('Evento: $event');
        print('Sesión es NULL: ${session == null}');

        if (session != null) {
          // Sesión activa (signedIn o initialSession con usuario)
          if (event == AuthChangeEvent.initialSession || event == AuthChangeEvent.signedIn) {
            _checkUserRoleAndNavigate(session); 
          }
        } else {
          // No hay sesión (signedOut o initialSession sin usuario)
          if (event == AuthChangeEvent.initialSession || event == AuthChangeEvent.signedOut) {
             _navigateTo(AuthScreen()); // Eliminado 'const'
          }
        }
      });
    });
  }
  
  // FUNCIÓN: Determina a dónde enviar al usuario según su rol ('operador' o 'cliente').
  Future<void> _checkUserRoleAndNavigate(Session session) async {
    print('--- INICIANDO VERIFICACIÓN DE ROL ---'); 
    try {
      // 1. Obtener el rol del usuario de la tabla 'profiles'
      final profileData = await supabase
          .from('profiles')
          .select('role') 
          .eq('id', session.user.id)
          .single();

      // ❌ CORRECCIÓN FINAL: Limpiar y normalizar el rol para evitar fallos por espacios o mayúsculas
      final rawRole = profileData['role'] as String;
      final role = rawRole.trim().toLowerCase(); // Limpiar y estandarizar a minúsculas
      
      print('Rol leído (limpio): $role'); // Diagnóstico

      if (!mounted) return; 

      if (role == 'operador') {
        print('NAVEGACIÓN: -> CheckInOutScreen'); 
        _navigateTo(CheckInOutScreen()); // Eliminado 'const'
      } else if (role == 'cliente') {
        print('NAVEGACIÓN: -> HomeScreen');
        _navigateTo(HomeScreen()); // Eliminado 'const'
      } else {
        print('NAVEGACIÓN: -> AuthScreen (Rol desconocido)');
        _navigateTo(AuthScreen());
      }

    } on PostgrestException catch (e) {
      print('ERROR CRÍTICO: Fallo al consultar profiles. Mensaje: ${e.message}');
      // Si la consulta falla (ej: fila no existe), volvemos al login.
      _navigateTo(AuthScreen());
    } catch (e) {
      print('ERROR INESPERADO: ${e.toString()}');
      _navigateTo(AuthScreen());
    }
  }


  void _navigateTo(Widget screen) {
    if (mounted && ModalRoute.of(context)?.settings.name != screen.runtimeType.toString()) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => screen,
          settings: RouteSettings(name: screen.runtimeType.toString()), 
        ),
        (route) => false, 
      );
    }
  }

  @override
  void dispose() {
    // Importante: cancelar la suscripción al stream al destruir el widget.
    _authStateSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar una pantalla de carga mientras Supabase determina el estado inicial
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}