import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/supabase_client.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';

part 'category_provider.g.dart';

@riverpod
CategoryRepository categoryRepository(Ref ref) =>
    CategoryRepository(supabase);

@riverpod
class Categories extends _$Categories {
  @override
  Future<List<Category>> build() =>
      ref.read(categoryRepositoryProvider).fetchAll();

  Future<void> add(String name) async {
    await ref.read(categoryRepositoryProvider).create(name);
    ref.invalidateSelf();
  }

  Future<void> edit(String id, String name) async {
    await ref.read(categoryRepositoryProvider).update(id, name);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(categoryRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }
}
