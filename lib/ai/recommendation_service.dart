class RecommendationEngine {
  // Dummy interests or logic
  static List<String> getRecommendations(
    List<Map<String, dynamic>> events,
    String interest,
  ) {
    return events
        .where(
          (event) =>
              event['name'].toLowerCase().contains(interest.toLowerCase()) ||
              event['detail'].toLowerCase().contains(interest.toLowerCase()),
        )
        .map((e) => e['name'] as String)
        .toList();
  }
}
