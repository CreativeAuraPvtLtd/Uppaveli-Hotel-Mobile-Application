enum SearchResultType {
  room,
  spa,
  activity,
}

class SearchResult {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final SearchResultType type;

  const SearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.type,
  });

  String get typeLabel {
    switch (type) {
      case SearchResultType.room:
        return 'Room';
      case SearchResultType.spa:
        return 'Spa Service';
      case SearchResultType.activity:
        return 'Activity';
    }
  }
}
