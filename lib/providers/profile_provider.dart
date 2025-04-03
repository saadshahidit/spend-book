import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/supabase_client.dart';
import '../models/profile.dart';
import '../repositories/profile_repository.dart';

part 'profile_provider.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) => ProfileRepository(supabase);

@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  Future<Profile?> build() =>
      ref.read(profileRepositoryProvider).fetch();

  Future<void> updateName(String name) async {
    await ref.read(profileRepositoryProvider).updateName(name);
    ref.invalidateSelf();
  }

  Future<void> updateCurrency(String symbol) async {
    await ref.read(profileRepositoryProvider).updateCurrency(symbol);
    ref.invalidateSelf();
  }
}

final currencySymbolProvider = Provider<String>((ref) {
  return ref.watch(profileProvider).asData?.value?.currency ?? '\$';
});
