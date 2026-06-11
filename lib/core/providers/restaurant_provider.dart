import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/restaurant_model.dart';
import '../services/restaurant_service.dart';

final restaurantServiceProvider = Provider<RestaurantService>((ref) {
  return RestaurantService();
});

final restaurantListProvider = StreamProvider<List<RestaurantModel>>((ref) {
  final service = ref.watch(restaurantServiceProvider);
  return service.getRestaurantsStream();
});

final restaurantByIdProvider =
    FutureProvider.family<RestaurantModel?, String>((ref, id) async {
  final service = ref.watch(restaurantServiceProvider);
  return await service.getRestaurantById(id);
});

final restaurantStreamByIdProvider =
    StreamProvider.family<RestaurantModel?, String>((ref, id) {
  final service = ref.watch(restaurantServiceProvider);
  return service.getRestaurantStreamById(id);
});
