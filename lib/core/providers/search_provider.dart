import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/search_result_model.dart';
import '../services/global_search_service.dart';

// Provider for the search service
final searchServiceProvider = Provider<GlobalSearchService>((ref) {
  return GlobalSearchService();
});

// StateProvider for search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// FutureProvider for search results
final searchResultsProvider = FutureProvider<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isEmpty) {
    return [];
  }

  final searchService = ref.watch(searchServiceProvider);
  return await searchService.search(query);
});
