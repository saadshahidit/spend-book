import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';

class CategoryRepository {
  final SupabaseClient _client;

  CategoryRepository(this._client);

  Future<List<Category>> fetchAll() async {
    final data = await _client
        .from('categories')
        .select()
        .order('name', ascending: true);
    return data.map((e) => Category.fromJson(e)).toList();
  }

  Future<void> create(String name) async {
    await _client.from('categories').insert({
      'name': name,
      'user_id': _client.auth.currentUser!.id,
    });
  }

  Future<void> update(String id, String name) async {
    await _client.from('categories').update({'name': name}).eq('id', id);
  }

  Future<int> transactionCount(String categoryId) async {
    final result = await _client
        .from('transactions')
        .select('id')
        .eq('category_id', categoryId)
        .count(CountOption.exact);
    return result.count;
  }

  Future<void> delete(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }
}
