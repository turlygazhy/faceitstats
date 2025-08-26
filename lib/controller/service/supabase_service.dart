import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;

  // Players table helpers
  Future<List<Map<String, dynamic>>> fetchPlayers({int limit = 50}) async {
    final response = await client.from('players').select().limit(limit);
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<void> upsertPlayers(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    await client.from('players').upsert(rows);
  }
}


