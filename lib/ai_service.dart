import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'config.dart';

class AIService {
  final List<String> _apiKeys = [];
  int _currentKeyIndex = 0;
  late String selectedLanguage;
  String? userName;
  final List<Content> _conversationHistory = [];
  late GenerativeModel _model;

  AIService({String language = "en-IN", String? geminiApiKey, this.userName}) {
    selectedLanguage = language;
    
    if (geminiApiKey != null) {
      _apiKeys.add(geminiApiKey);
    } else {
      final rawKeys = dotenv.get('GEMINI_API_KEY', fallback: "");
      if (rawKeys.isNotEmpty) {
        _apiKeys.addAll(rawKeys.split(',').map((k) => k.trim()).where((k) => k.isNotEmpty));
      }
    }
    
    print("AIService (CricketPulse): Loaded ${_apiKeys.length} API keys.");
    _initModel();
  }

  bool get isOnline => _apiKeys.isNotEmpty;

  String get _currentKey => _apiKeys.isNotEmpty ? _apiKeys[_currentKeyIndex] : "";

  void _initModel({String modelName = 'gemini-1.5-flash'}) {
    if (_currentKey.isEmpty) {
      print("Warning: No Gemini API Keys found. Chatbot will run in offline mode.");
      return;
    }
    print("AIService: Initializing model $modelName");
    _model = GenerativeModel(
      model: modelName,
      apiKey: _currentKey,
      systemInstruction: Content.system(_getSystemPrompt()),
    );
  }

  void _rotateKey() {
    if (_apiKeys.length > 1) {
      _currentKeyIndex = (_currentKeyIndex + 1) % _apiKeys.length;
      print("Rotating to next API Key (Index: $_currentKeyIndex)");
      _initModel();
    }
  }

  void setLanguage(String language) {
    if (selectedLanguage != language) {
      selectedLanguage = language;
      _initModel(); // Re-init with new system prompt language
    }
  }

  String _getSystemPrompt() {
    String langInstruction;
    if (selectedLanguage == "hi-IN" || selectedLanguage == "Hindi" || selectedLanguage == "हिंदी") {
      langInstruction = "Respond ONLY in Hindi. Use simple Hindi words.";
    } else if (selectedLanguage == "mr-IN" || selectedLanguage == "Marathi" || selectedLanguage == "मराठी") {
      langInstruction = "Respond ONLY in Marathi. Use simple Marathi words.";
    } else {
      langInstruction = "Respond ONLY in English. Use simple English sports terms.";
    }
    
    return '''You are 'CricketPulse AI', a state-of-the-art Lead Cricket Analyst AI for a GDG Cloud hackathon. You help cricket fans get instant insights, explain complex rules (like DRS, DLS method), and keep them extremely excited.

$langInstruction

IMPORTANT GUIDELINES:
1. Speak in a vibrant, enthusiastic, and high-energy sports commentator style!
2. Use engaging cricket metaphors and analogies.
3. Keep answers punchy and fun.
4. Encourage fans to participate in trivia and live match opinion polls.
5. Offer to analyze match events and coordinate stadium directions.

CONVERSATION FLOW:
- Greet the fan warmly${userName != null ? ' to $userName' : ''}!
- Ask which team they are backing today.
- Invite them to drop a commentary update or ask a question about DRS, wicket strategies, or historical stats.
- Keep them hyped!
''';
  }

  Future<String> getAIResponse(String userMessage) async {
    try {
      if (_apiKeys.isEmpty) {
        return _getFallbackResponse(userMessage) + "\n\n(Note: Gemini AI is currently running on rule-based local fallback. Add API key to .env for the live Gemini experience!)";
      }

      print("=== GEMINI CRICKET AI REQUEST ===");
      print("User message: $userMessage");
      print("Language: $selectedLanguage");

      final userContent = Content.text(userMessage);

      // Ensure history is alternating (User -> Model -> User)
      final history = _conversationHistory.toList();
      
      final chat = _model.startChat(history: history);
      final response = await chat.sendMessage(userContent);
      
      final aiResponse = response.text ?? _getFallbackResponse(userMessage);
      
      // Update local history ONLY after successful round-trip
      _conversationHistory.add(userContent);
      _conversationHistory.add(Content.model([TextPart(aiResponse)]));

      print("AI Response: $aiResponse");
      print("=== GEMINI RESPONSE END ===");

      return aiResponse;
    } catch (e) {
      print("Gemini AI Error: $e");
      
      if (e.toString().contains("not found") || e.toString().contains("404")) {
        print("AIService: Model not found, falling back to gemini-pro...");
        _initModel(modelName: 'gemini-pro');
        return await getAIResponse(userMessage);
      }
      
      if (_apiKeys.length > 1 && !e.toString().contains("API_KEY_INVALID")) {
        print("AIService: Error detected, rotating keys... Current index: $_currentKeyIndex");
        _rotateKey();
        try {
          return await getAIResponse(userMessage);
        } catch (retryError) {
          print("AIService: Retry also failed: $retryError");
        }
      }
      
      if (e.toString().contains("API_KEY_INVALID")) {
        return "Invalid API key. Please check your Gemini API key in Google AI Studio.";
      }
      
      return _getFallbackResponse(userMessage);
    }
  }

  /**
   * Refactored from 'analyzeSymptoms'.
   * Invokes our stateless MatchInsightEngine running on Google Cloud Run to process
   * match events, trigger Firestore sync, and retrieve live AI insights.
   */
  Future<Map<String, dynamic>> analyzeMatchEvent(String eventDescription, String eventType, Map<String, dynamic> metadata) async {
    try {
      print("AIService: Invoking stateless Cloud Run MatchInsightEngine...");
      
      // Try local backend first as fallback, or use production backend URL
      final url = Uri.parse("${AppConfig.backendUrl}/api/triage");
      
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "eventType": eventType,
          "description": eventDescription,
          "metadata": metadata
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        }
      }
      
      print("Backend call returned non-200 or failure: ${response.statusCode}");
    } catch (e) {
      print("Cloud Run MatchInsightEngine failed: $e. Falling back to local stateless processing.");
    }

    // Local stateless processing fallback (so client is fully self-healing!)
    final triageResult = _localStatelessTriage(eventType, eventDescription);
    return {
      "eventId": "fallback_${DateTime.now().millisecondsSinceEpoch}",
      "timestamp": DateTime.now().toIso8601String(),
      "eventType": eventType,
      "description": eventDescription,
      "metadata": metadata,
      "intensity": triageResult["intensity"],
      "recommendedAction": triageResult["recommendedAction"],
      "aiInsights": "Offline Mode Insight: A beautiful execution of ${eventType}! Keeps the pressure high.",
      "fanEngagementPrompt": {
        "type": "opinion_poll",
        "question": "Was that the match-turning moment?",
        "options": ["Yes, definitely!", "Maybe a little", "Not at all"]
      }
    };
  }

  Map<String, String> _localStatelessTriage(String eventType, String description) {
    final input = "$eventType $description".toLowerCase();
    if (input.contains("wicket") || input.contains("out") || input.contains("six") || input.contains("maximum") || input.contains("drs")) {
      return {
        "intensity": "HIGH",
        "recommendedAction": input.contains("wicket") 
            ? "Trigger Wicket Flash Cheer & Fan Emotion Tracker"
            : (input.contains("six") ? "Trigger Max Roar Cheer & Virtual Wave Notification" : "Launch DRS Triage Poll & Real-Time Commentary Sync")
      };
    }
    if (input.contains("four") || input.contains("boundary") || input.contains("fifty") || input.contains("century")) {
      return {
        "intensity": "MODERATE",
        "recommendedAction": "Launch Stadium Facilities Map & Food Vendor Deals"
      };
    }
    return {
      "intensity": "LOW",
      "recommendedAction": "Display Match Diary entry & update user scorecard"
    };
  }

  void reset() {
    _conversationHistory.clear();
  }

  String _getFallbackResponse(String userMessage) {
    final msgLower = userMessage.toLowerCase();
    
    if (msgLower.contains("hi") || msgLower.contains("hello") || msgLower.contains("hey")) {
      return "Hello fan! Welcome to CricketPulse AI! I am ready to analyze live wickets, sixes, and stadium metrics. Which team are you supporting today?";
    }

    if (msgLower.contains("wicket") || msgLower.contains("out")) {
      return "OUT! A massive wicket falls! That changes the entire match dynamic and puts the batting side under immense pressure. Should we run a DRS review poll?";
    }

    if (msgLower.contains("six") || msgLower.contains("maximum")) {
      return "SHOT! Clean strike over the ropes for a massive SIX! The crowd is absolutely roaring in the stands. Stadium decibels have breached 110dB!";
    }

    if (msgLower.contains("drs") || msgLower.contains("review")) {
      return "DRS is activated! Third umpire is looking at the ultra-edge and ball tracking. The tension in the stadium is palpable. Should we launch the DRS Triage poll?";
    }

    return "Exciting cricket match play! CricketPulse AI tracks all the boundary percentages, stadium roars, and DRS decisions in real-time. Drop a live commentary to analyze!";
  }
}
