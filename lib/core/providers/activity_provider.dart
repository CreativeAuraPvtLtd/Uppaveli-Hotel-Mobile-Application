import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import '../services/activity_service.dart';

final activityServiceProvider = Provider<ActivityService>((ref) {
  return ActivityService();
});

final activityListProvider = StreamProvider<List<ActivityModel>>((ref) {
  final activityService = ref.watch(activityServiceProvider);
  return activityService.getActivitiesStream();
});

final activityByIdProvider =
    FutureProvider.family<ActivityModel?, String>((ref, id) async {
  final activityService = ref.watch(activityServiceProvider);
  return await activityService.getActivityById(id);
});
