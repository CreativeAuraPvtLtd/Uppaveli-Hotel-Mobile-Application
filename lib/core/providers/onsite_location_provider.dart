import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/onsite_location_service.dart';
import '../models/onsite_location_model.dart';

final onSiteLocationServiceProvider = Provider<OnSiteLocationService>((ref) {
  return OnSiteLocationService();
});

// All locations
final onSiteLocationListProvider =
    StreamProvider<List<OnSiteLocationModel>>((ref) {
  final service = ref.watch(onSiteLocationServiceProvider);
  return service.getAllLocationsStream();
});

// Filtered providers
final diningLocationsProvider =
    StreamProvider<List<OnSiteLocationModel>>((ref) {
  final service = ref.watch(onSiteLocationServiceProvider);
  return service.getLocationsByTypeStream('dining');
});

final facilityLocationsProvider =
    StreamProvider<List<OnSiteLocationModel>>((ref) {
  final service = ref.watch(onSiteLocationServiceProvider);
  return service.getLocationsByTypeStream('facility');
});

final featuredLocationsProvider =
    StreamProvider<List<OnSiteLocationModel>>((ref) {
  final service = ref.watch(onSiteLocationServiceProvider);
  return service.getFeaturedLocationsStream();
});
