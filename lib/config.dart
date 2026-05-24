/// Configuration for CricketPulse Stadium Services
class AppConfig {
  // Stateless Cloud Run Backend URL
  static const String backendUrl = "https://cricketpulse-matchinsightengine-backend-xxx.a.run.app";
  static const String localBackendUrl = "http://localhost:8080";
  
  // Search parameters for stadiums and amenities
  static const int defaultSearchRadiusMeters = 5000; // 5km around stadium
  static const String stadiumSearchKeywords = "stadium|arena|sports_centre|playground|food_court|restaurant|cafe|toilets";
  
  // Cache settings
  static const int cacheExpiryHours = 6;
  
  // Attribution
  static const String osmAttribution = "Data © OpenStreetMap contributors, refined by CricketPulse AI";
}

