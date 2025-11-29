// lib/data/models/user_profile.dart

import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole { admin, client }

class UserProfile {
  final String id;
  final String? username;
  final UserRole role;

  UserProfile({
    required this.id,
    this.username,
    required this.role,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    // Asegurar que 'id' sea un String
    final id = map['id'] is String ? map['id'] : map['id'].toString();
    
    // Mapeo seguro del rol
    UserRole role;
    switch (map['role']) {
      case 'admin':
        role = UserRole.admin;
        break;
      case 'client':
      default:
        role = UserRole.client;
        break;
    }

    return UserProfile(
      id: id,
      username: map['username'] as String?,
      role: role,
    );
  }

  // Método para obtener el rol como String (útil para la UI)
  String get roleString => role.name;
}