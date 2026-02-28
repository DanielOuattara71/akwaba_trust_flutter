class OralStoryModel {
  final String id;
  final String title;
  final String storytellerName;
  final String storytellerSubtitle;
  final String storytellerImageUrl;
  final String locationImageUrl;
  final Duration totalDuration;
  final Duration currentPosition;
  final double tokenCost;
  final List<String> availableLanguages;
  final String selectedLanguage;

  const OralStoryModel({
    required this.id,
    required this.title,
    required this.storytellerName,
    required this.storytellerSubtitle,
    required this.storytellerImageUrl,
    required this.locationImageUrl,
    required this.totalDuration,
    required this.currentPosition,
    required this.tokenCost,
    required this.availableLanguages,
    required this.selectedLanguage,
  });
}
