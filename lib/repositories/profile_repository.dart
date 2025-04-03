import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository(this._client);

  Future<Profile?> fetch() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return Profile.fromJson(data);
  }

  Future<void> updateName(String name) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('profiles')
        .update({'full_name': name.trim()})
        .eq('id', userId);
  }

  Future<void> updateCurrency(String symbol) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('profiles')
        .update({'currency': symbol})
        .eq('id', userId);
  }
}
