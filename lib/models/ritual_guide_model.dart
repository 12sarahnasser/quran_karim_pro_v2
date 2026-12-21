class RitualStep {
  final String id;
  final String title;
  final String summary;
  final String details;
  final List<String> tips;

  const RitualStep({
    required this.id,
    required this.title,
    required this.summary,
    this.details = '',
    this.tips = const [],
  });

  factory RitualStep.fromJson(Map<String, dynamic> json) {
    return RitualStep(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      details: (json['details'] ?? '').toString(),
      tips: (json['tips'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }
}