const express = require('express');
const admin = require('firebase-admin');
const { GoogleGenerativeAI } = require('@google/generative-ai');
require('dotenv').config();

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 8080;

// Initialize Firebase Admin (resilient to local vs cloud environments)
let db;
try {
  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
  } else {
    // Automatically uses Application Default Credentials (ADC) on Google Cloud Run
    admin.initializeApp();
  }
  db = admin.firestore();
  console.log("Firebase Admin successfully initialized with Firestore.");
} catch (error) {
  console.warn("WARNING: Firebase Admin could not be initialized. Running in Mock DB mode.", error.message);
}

// Initialize Gemini 2.5 Flash client
const geminiApiKey = process.env.GEMINI_API_KEY || "";
let genAI;
if (geminiApiKey) {
  genAI = new GoogleGenerativeAI(geminiApiKey);
  console.log("Gemini Generative AI client initialized successfully.");
} else {
  console.warn("WARNING: GEMINI_API_KEY environment variable is not defined. AI insights will fall back to rule-based commentary.");
}

/**
 * Incident Intensity Triage Logic (Refactored Emergency Triage Engine)
 * Determines intensity and maps proper live fan triggers.
 */
function triageMatchEvent(eventType, description) {
  const input = `${eventType} ${description}`.toLowerCase();
  
  const highKeywords = ["wicket", "out", "bowled", "caught", "lbw", "six", "maximum", "drs", "review", "close finish", "last over", "thriller"];
  const moderateKeywords = ["four", "boundary", "fifty", "century", "milestone", "crowd roar", "cheer"];
  
  let intensity = "LOW";
  let recommendedAction = "Display Match Diary entry & update user scorecard";
  let triggers = [];

  for (const kw of highKeywords) {
    if (input.includes(kw)) {
      intensity = "HIGH";
      triggers.push(kw);
    }
  }

  if (intensity !== "HIGH") {
    for (const kw of moderateKeywords) {
      if (input.includes(kw)) {
        intensity = "MODERATE";
        triggers.push(kw);
      }
    }
  }

  if (intensity === "HIGH") {
    if (input.includes("wicket") || input.includes("out")) {
      recommendedAction = "Trigger Wicket Flash Cheer & Fan Emotion Tracker";
    } else if (input.includes("six") || input.includes("maximum")) {
      recommendedAction = "Trigger Max Roar Cheer & Virtual Wave Notification";
    } else if (input.includes("drs") || input.includes("review")) {
      recommendedAction = "Launch DRS Triage Poll & Real-Time Commentary Sync";
    } else {
      recommendedAction = "Deploy Pre-Over Tension Breathing & Live Win Probability Graph";
    }
  } else if (intensity === "MODERATE") {
    recommendedAction = "Launch Stadium Facilities Map & Food Vendor Deals";
  }

  return { intensity, triggers: [...new Set(triggers)], recommendedAction };
}

/**
 * POST /api/triage
 * Statelessly processes a match event, queries Gemini for fan intelligence,
 * syncs directly to Firestore, and triggers engagement hooks.
 */
app.post('/api/triage', async (req, res) => {
  const { eventId, eventType, description, metadata = {} } = req.body;

  if (!eventType || !description) {
    return res.status(400).json({ error: "Missing required fields 'eventType' and/or 'description'" });
  }

  const id = eventId || `evt_${Date.now()}`;
  const timestamp = new Date().toISOString();

  // 1. Triage the event intensity statelessly
  const triageResult = triageMatchEvent(eventType, description);

  // 2. Generate Real-time Fan Intelligence using Gemini 2.5 Flash
  let aiInsights = "";
  let fanEngagementPrompt = {};

  if (genAI) {
    try {
      const model = genAI.getGenerativeModel({ model: "gemini-1.5-flash" });
      
      const prompt = `
        You are 'CricketPulse AI', the state-of-the-art Lead Cricket Analyst AI for a GDG Cloud hackathon.
        We have just intercepted a live match incident.
        
        INCIDENT DATA:
        - Event Type: ${eventType}
        - Intensity: ${triageResult.intensity}
        - Description: ${description}
        - Metadata: ${JSON.stringify(metadata)}
        
        Please generate a JSON object with exactly two keys:
        1. "insight": A highly engaging, professional, witty, and tactical 2-sentence commentary insight about this event. Highlight tactical elements (e.g. bowler setup, batting technique, speed, match situation).
        2. "engagement": An interactive fan engagement prompt. It MUST be a JSON object containing:
           - "type": either "trivia", "opinion_poll", or "predictive_challenge"
           - "question": A highly catchy question based on this event (e.g., "Will the next ball be a dot, single, or boundary?", "Is DRS going to stay Out or change to Not Out?")
           - "options": an array of 3 or 4 options for the fan to select.
        
        Respond ONLY with the raw JSON. No markdown backticks, no other text.
      `;

      const result = await model.generateContent(prompt);
      const text = result.response.text().trim();
      
      // Clean up potential markdown formatting from AI output
      const cleanJsonStr = text.replace(/```json/g, '').replace(/```/g, '').trim();
      const parsedAi = JSON.parse(cleanJsonStr);
      
      aiInsights = parsedAi.insight;
      fanEngagementPrompt = parsedAi.engagement;
    } catch (err) {
      console.error("Gemini invocation failed, falling back to mock AI:", err.message);
      aiInsights = `AI Fallback: Exciting action! ${description} keeps the stadium alive.`;
      fanEngagementPrompt = {
        type: "opinion_poll",
        question: "How would you rate that play?",
        options: ["Incredible!", "Average", "Lucky shot"]
      };
    }
  } else {
    aiInsights = `Stadium Rule Commentary: Dynamic ${eventType} witnessed on-field! ${description}`;
    fanEngagementPrompt = {
      type: "opinion_poll",
      question: "Will this event shift the winning momentum?",
      options: ["Yes, absolutely", "Slightly", "No change"]
    };
  }

  const finalEventData = {
    eventId: id,
    timestamp,
    eventType,
    description,
    metadata,
    intensity: triageResult.intensity,
    triageTriggers: triageResult.triggers,
    recommendedAction: triageResult.recommendedAction,
    aiInsights,
    fanEngagementPrompt
  };

  // 3. Write directly to Firestore in real-time
  if (db) {
    try {
      await db.collection('match_events').doc(id).set(finalEventData);
      console.log(`Successfully synced match event ${id} to Firestore.`);
    } catch (err) {
      console.error("Failed to sync event to Firestore:", err.message);
    }
  }

  // 4. Return response
  res.json({
    status: "success",
    data: finalEventData
  });
});

/**
 * GET /api/insights
 * Fetches the latest live match insights from Firestore.
 */
app.get('/api/insights', async (req, res) => {
  if (!db) {
    return res.json({
      status: "mock",
      data: [
        {
          eventId: "mock_1",
          eventType: "six",
          intensity: "HIGH",
          description: "Massive pull shot for a 105m six!",
          aiInsights: "Tactical Insight: The bowler missed the length, landing short on leg-stump. The batsman shifted weight swiftly to execute a brutal pull shot.",
          fanEngagementPrompt: {
            type: "predictive_challenge",
            question: "Where will the next boundary be hit?",
            options: ["Off side", "Leg side", "Straight down the ground"]
          }
        }
      ]
    });
  }

  try {
    const snapshot = await db.collection('match_events')
      .orderBy('timestamp', 'desc')
      .limit(10)
      .get();
      
    const events = [];
    snapshot.forEach(doc => {
      events.push(doc.data());
    });
    
    res.json({
      status: "success",
      data: events
    });
  } catch (err) {
    res.status(500).json({ error: "Failed to fetch insights from Firestore: " + err.message });
  }
});

// Health check endpoint
app.get('/', (req, res) => {
  res.json({
    app: "CricketPulse MatchInsightEngine Backend",
    status: "healthy",
    deployment: "Google Cloud Run",
    architecture: "Stateless Triage Engine"
  });
});

app.listen(PORT, () => {
  console.log(`CricketPulse backend server running statelessly on port ${PORT}`);
});
