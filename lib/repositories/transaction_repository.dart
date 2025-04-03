import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction.dart';

class TransactionRepository {
  final SupabaseClient _client;

  TransactionRepository(this._client);

  Future<List<Transaction>> fetchAll({
    String? type,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    // Apply filters on FilterBuilder, then ordering on TransformBuilder
    var filter = _client
        .from('transactions')
        .select('*, categories(name)');

    if (type != null) filter = filter.eq('type', type);
    if (from != null) filter = filter.gte('date', _dateStr(from));
    if (to != null) filter = filter.lte('date', _dateStr(to));

    var transform = filter
        .order('date', ascending: false)
        .order('created_at', ascending: false);

    if (limit != null) transform = transform.limit(limit);

    final data = await transform;
    return data.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.from('transactions').insert({
      ...data,
      'user_id': _client.auth.currentUser!.id,
    });
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.from('transactions').update(data).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  String _dateStr(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
