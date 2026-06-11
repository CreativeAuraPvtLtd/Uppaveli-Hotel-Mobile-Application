import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/spa_model.dart';
import '../services/spa_service.dart';

final spaServiceProvider = Provider<SpaService>((ref) {
  return SpaService();
});

final spaListProvider = StreamProvider<List<SpaModel>>((ref) {
  final service = ref.watch(spaServiceProvider);
  return service.getSpaServicesStream();
});

final spaByIdProvider =
    FutureProvider.family<SpaModel?, String>((ref, id) async {
  final service = ref.watch(spaServiceProvider);
  return await service.getSpaServiceById(id);
});
