class MatchEventModel {
  final String eventId;
  final String timestamp;
  final String eventType; // e.g., "wicket", "six", "four", "drs", "milestone", "crowd_roar", "close_finish", "dot"
  final String description; // Commentary or visual description
  final Map<String, dynamic> metadata; // Batsman, bowler, over, score, crowdDb, winProbability
  final String intensity; // HIGH, MODERATE, LOW, UNKNOWN

  MatchEventModel({
    required this.eventId,
    required this.timestamp,
    required this.eventType,
    required this.description,
    required this.metadata,
    required this.intensity,
  });

  factory MatchEventModel.fromJson(Map<String, dynamic> json) {
    return MatchEventModel(
      eventId: json['eventId'] ?? '',
      timestamp: json['timestamp'] ?? '',
      eventType: json['eventType'] ?? '',
      description: json['description'] ?? '',
      metadata: json['metadata'] ?? {},
      intensity: json['intensity'] ?? 'LOW',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'timestamp': timestamp,
      'eventType': eventType,
      'description': description,
      'metadata': metadata,
      'intensity': intensity,
    };
  }
}
