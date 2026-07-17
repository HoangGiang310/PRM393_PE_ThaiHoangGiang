import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper exposing the singleton Supabase client instance.
/// Supabase.initialize(...) is called once in main.dart before
/// runApp(); every service in the app reads the client from here.
class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;
}
