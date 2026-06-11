import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/activity_provider.dart';
import '../core/models/activity_model.dart';
import '../core/widgets/service_card_widget.dart';
import 'activityDetailP.dart';

class AllActivitiesPage extends ConsumerStatefulWidget {
  const AllActivitiesPage({super.key});

  @override
  ConsumerState<AllActivitiesPage> createState() => _AllActivitiesPageState();
}

class _AllActivitiesPageState extends ConsumerState<AllActivitiesPage> {
  String selectedCategory = 'All';

  List<ActivityModel> _getFilteredActivities(
      List<ActivityModel> allActivities) {
    if (selectedCategory == 'All') {
      return allActivities;
    }
    return allActivities
        .where((act) => act.category == selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsyncValue = ref.watch(activityListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Popular Experiences',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Category Filter (Sticky)
          Container(
            height: 50,
            color: Colors.white,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildCategoryChip('All'),
                _buildCategoryChip('Snorkeling'),
                _buildCategoryChip('Cultural Tour'),
                _buildCategoryChip('Adventure'),
                _buildCategoryChip('Dining'),
              ],
            ),
          ),

          // Activity Cards
          Expanded(
            child: activitiesAsyncValue.when(
              data: (activities) {
                final filtered = _getFilteredActivities(activities);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.explore_off,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        const Text(
                          "No activities found in this category",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final activity = filtered[index];
                    return ServiceCardWidget(
                      imageUrl: activity.imageUrl,
                      name: activity.name,
                      duration: activity.duration,
                      price: activity.price.toInt().toString(),
                      priceUnit: 'USD',
                      rating: activity.rating,
                      showPopularBadge: activity.rating >= 4.5,
                      category: activity.category,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ActivityDetailPage(activity: activity),
                          ),
                        );
                      },
                      buttonText: 'View Details',
                    );
                  },
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.gold)),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $err'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(activityListProvider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          category,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.charcoal,
          ),
        ),
      ),
    );
  }
}
