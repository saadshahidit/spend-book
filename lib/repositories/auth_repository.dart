import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
    if (response.user != null) {
      try {
        await _seedDefaultCategories(response.user!.id);
      } catch (_) {
        // Non-fatal — user can add categories manually
      }
    }
    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> _seedDefaultCategories(String userId) async {
    final defaults = [
      'Food & Dining',
      'Transport',
      'Shopping',
      'Salary',
      'Other',
    ];
    await _client.from('categories').insert(
          defaults.map((name) => {'user_id': userId, 'name': name}).toList(),
        );
  }
}
