// lib/config/constants.dart

import 'package:supabase_flutter/supabase_flutter.dart';

// 1. Define tu URL del proyecto Supabase
const String supabaseUrl = 'https://wkleplrtqhqhxfuihsnj.supabase.co';

// 2. Define tu clave 'anon public'
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndrbGVwbHJ0cWhxaHhmdWloc25qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQzNzM2NTMsImV4cCI6MjA3OTk0OTY1M30.qwXXu4K99gNY7ozrxXZFlTOHyZmKSUqoSCY0YvOyhQI';

// 3. Inicializa el cliente Supabase
// Debe ser inicializado antes de ser usado, generalmente en main() o en la clase principal de la app.
final supabase = Supabase.instance.client;