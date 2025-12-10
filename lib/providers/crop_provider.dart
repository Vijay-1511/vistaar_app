import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../services/crop_service.dart';
import 'auth_provider.dart';

// crop service provider
final cropServiceProvider = Provider((ref) => CropService());

/// Stream provider that depends on the current user
final userCropsStreamProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final auth = ref.watch(authProvider);
  final service = ref.read(cropServiceProvider);
  final user = auth.user;
  if (user == null) {
    return const Stream.empty();
  }
  return service.streamCropsFor(user.uid);
});

class CropNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  CropNotifier(this.ref) : super(const AsyncData(null));

  Future<void> addCrop(Map<String, dynamic> data) async {
    final user = ref.read(authProvider).user;
    if (user == null) throw Exception('Not authenticated');
    state = const AsyncLoading();
    try {
      await ref.read(cropServiceProvider).addCrop(user.uid, data);
      state = const AsyncData(null);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> deleteCrop(String id) async {
    state = const AsyncLoading();
    try {
      await ref.read(cropServiceProvider).deleteCrop(id);
      state = const AsyncData(null);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> updateCrop(String id, Map<String, dynamic> data) async {
    state = const AsyncLoading();
    try {
      await ref.read(cropServiceProvider).updateCrop(id, data);
      state = const AsyncData(null);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }
}

final cropProvider = StateNotifierProvider<CropNotifier, AsyncValue<void>>((ref) => CropNotifier(ref));
