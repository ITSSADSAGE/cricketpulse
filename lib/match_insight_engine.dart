import 'match_event_model.dart';

class MatchInsightResult {
  final String intensity;
  final List<String> triggers;
  final String recommendedAction; // Fan engagement suggestion

  MatchInsightResult({
    required this.intensity,
    required this.triggers,
    required this.recommendedAction,
  });
}

class MatchInsightEngine {
  static final Map<String, String> cricketEventKeywords = {
    "wicket": "wicket",
    "out": "wicket",
    "bowled": "wicket",
    "caught": "wicket",
    "lbw": "wicket",
    "six": "six",
    "maximum": "six",
    "four": "four",
    "boundary": "four",
    "drs": "drs",
    "review": "drs",
    "decision": "drs",
    "century": "milestone",
    "fifty": "milestone",
    "milestone": "milestone",
    "crowd": "crowd_roar",
    "roar": "crowd_roar",
    "cheer": "crowd_roar",
    "close finish": "close_finish",
    "thriller": "close_finish",
    "last over": "close_finish",
    "final ball": "close_finish",
  };

  static MatchInsightResult triage(String input) {
    input = input.toLowerCase();
    List<String> matched = [];

    for (var entry in cricketEventKeywords.entries) {
      if (input.contains(entry.key)) {
        matched.add(entry.value);
      }
    }

    if (matched.contains("wicket") || matched.contains("six") || matched.contains("drs") || matched.contains("close_finish")) {
      String action = "Launch DRS Triage Poll & Real-Time Commentary Sync";
      if (matched.contains("wicket")) {
        action = "Trigger Wicket Flash Cheer & Fan Emotion Tracker";
      } else if (matched.contains("six")) {
        action = "Trigger Max Roar Cheer & Virtual Wave Notification";
      } else if (matched.contains("close_finish")) {
        action = "Deploy Pre-Over Tension Breathing & Live Win Probability Graph";
      }
      return MatchInsightResult(
        intensity: "HIGH",
        triggers: matched.toSet().toList(),
        recommendedAction: action,
      );
    }

    if (matched.contains("four") || matched.contains("milestone") || matched.contains("crowd_roar")) {
      return MatchInsightResult(
        intensity: "MODERATE",
        triggers: matched.toSet().toList(),
        recommendedAction: "Launch Stadium Facilities Map & Food Vendor Deals",
      );
    }

    if (matched.isNotEmpty) {
      return MatchInsightResult(
        intensity: "LOW",
        triggers: matched.toSet().toList(),
        recommendedAction: "Display Match Diary entry & update user scorecard",
      );
    }

    return MatchInsightResult(
      intensity: "UNKNOWN",
      triggers: [],
      recommendedAction: "Standby for the next ball delivery analytics",
    );
  }
}
