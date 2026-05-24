# 🏏 CricketPulse: Real-Time Cricket Fan Intelligence & Engagement

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Google Cloud Run](https://img.shields.io/badge/Google%20Cloud%20Run-4285F4?style=for-the-badge&logo=googlecloud&logoColor=white)](https://cloud.google.com/run)
[![Google Gemini](https://img.shields.io/badge/Google%20Gemini-8E75C2?style=for-the-badge&logo=googlegemini&logoColor=white)](https://deepmind.google/technologies/gemini/)

> **CricketPulse** is a scalable, real-time cricket fan intelligence and engagement platform built for the **GDG Cloud Hackathon**. Originally architected as a medical-grade high-reliability crisis triage system (**SwasthYogi**), CricketPulse repurposes this low-latency engine to triage live cricket match incidents under stadium-scale bursty traffic, executing stateless AI commentator commentary and interactive fan polls within `< 200ms`.

---

## 📌 Table of Contents
* [🏗️ The Triage-Architecture (Medical to Cricket Pivot)](#-the-triage-architecture-medical-to-cricket-pivot)
* [💡 The CricketPulse Ecosystem](#-the-cricketpulse-ecosystem)
* [🛡️ Cloud-Native Stateless Scale](#-cloud-native-stateless-scale)
* [🛠️ Technical Stack Matrix](#-technical-stack-matrix)
* [🚀 Google Cloud Infrastructure Setup](#-google-cloud-infrastructure-setup)
* [🎨 Hackathon Polish & Design Language](#-hackathon-polish--design-language)

---

## 🏗️ The Triage-Architecture (Medical to Cricket Pivot)

In medical emergency software, a **Triage Engine** must categorize incoming symptom files in real-time (HIGH, MODERATE, LOW risk) to allocate finite clinical resources and trigger alert channels immediately. 

In live sports entertainment, fan attention is extremely temporal and bursty. A dramatic wicket, a massive six, or a tense DRS review creates massive traffic spikes. To solve this, we adapted the **SwasthYogi Crisis Triage Engine** into the stateless **`MatchInsightEngine`** to process stadium-scale live events:

```text
       [Live Pitch Telemetry / Commentary Input]
                          │
                          ▼
            [MatchInsightEngine (Triage)]
                          │
     ┌────────────────────┼────────────────────┐
     ▼ (HIGH Intensity)   ▼ (MODERATE)         ▼ (LOW)
[Wickets, Sixes, DRS]  [Four, Milestone]     [Single, Dot]
     │                    │                    │
     ▼                    ▼                    ▼
[Google Cloud Run]     [Stadium Map Deals]  [Quiet Sync]
[Gemini 2.5 Flash]     [Sentiment Chart]    [Local Cache]
[Live Fan Polls]       [Amenities Finder]   [Scorecard]
```

### Adapting Clinical Logic to the Cricket Field:
* **🚨 HIGH Intensity (Triage: Wickets, Sixes, DRS, Close Finishes):** Triggers immediate, low-latency Firebase notification pipelines, pushes stadium screen flashes, and invokes Gemini 2.5 Flash to synthesize tactical analysis and live opinion polls (e.g., "Will the DRS stay Out or change to Not Out?").
* **⚡ MODERATE Intensity (Triage: Fours, Milestones, Crowd Roars):** Initiates active stadium facility map recommendations, food stand discounts, and updates the fan emotional sentiment tracker.
* **💤 LOW Intensity (Triage: Singles, Dot Balls, Normal Play):** Executes silent Firestore background syncs to conserve network bandwidth.

---

## 💡 The CricketPulse Ecosystem

We rebranded and refactored the entire user experience into a stadium-themed dark mode aesthetic:
* **🏟️ Live Match Incident Room (adapted from Crisis Coordination):** Tracks key moments with second-by-second telemetry updates.
* **📈 Fan Vitals & Sentiment Tracker (adapted from Vitals Screen):** Visualizes live crowd cheering decibels (dB), match momentum, and real-time win probability charts.
* **🧘 Pre-Over Tension Breathing (adapted from Breathing Screen):** Interactive deep-breathing module to help fans calm down during high-pressure last-over close finishes!
* **🎒 Stadium Fan Kit (adapted from Medication Kit):** Digital arsenal of stadium cheers, trivia collections, and merchandise codes.
* **🗺️ Stadium Facility Finder (adapted from Nearby Services):** Locates stadium gates, restaurants, rest zones, and first aid booths using interactive maps.
* **🎙️ Voice Match Diary (adapted from Journal Manager):** Features real-time voice-to-text recording, allowing fans to capture memories and commentate in their own voice.

---

## 🛡️ Cloud-Native Stateless Scale

Instead of heavy local processing, the **`MatchInsightEngine`** is fully stateless and built for containerized deployment on **Google Cloud Run**.

1. **Infinite Scale:** Under massive stadium-wide traffic spikes, Cloud Run scales container instances from 0 to 1000+ dynamically.
2. **Vertex AI Integration:** Communicates directly with **Gemini 2.5 Flash** using Google's native Generative AI SDK, achieving extremely fast commentary generation.
3. **Firestore Single Source of Truth (SSOT):** Firestore synchronizes match events, crowd sentiment, and fan diaries directly across all connected devices in real-time, eliminating local caching anomalies.

---

## 🛠️ Technical Stack Matrix

| Layer | Medical-Grade (SwasthYogi) | Cloud-Native Rebrand (CricketPulse) | Role in Architecture |
| :--- | :--- | :--- | :--- |
| **Client Frontend** | Flutter App | **Rebranded Flutter App** | Ultra-responsive cross-platform mobile client. |
| **Stateful DB** | Local SQLite Cache | **Firebase Firestore** | Real-time Multiplayer Sync & Single Source of Truth. |
| **Orchestration** | Local Processing | **Google Cloud Run (Node.js)** | Stateless microservice hosting `MatchInsightEngine`. |
| **AI Insights** | Gemini Pro | **Gemini 2.5 Flash** | Dynamic commentary & opinion poll generator. |
| **Security Layer** | Play Integrity | **Firebase App Check** | Hardened security API protection. |

---

## 🚀 Google Cloud Infrastructure Setup

For quick cloud setup and container deployment commands, please refer to the comprehensive guide:
📄 **[google-cloud-setup.md](google-cloud-setup.md)**

---

## 🎨 Hackathon Polish & Design Language

CricketPulse features a stadium-at-night premium visual theme:
* **Stadium Turf Green** (`#10B981`): Replaces generic medical blue.
* **Floodlight Cyan** (`#06B6D4`): Accent color representing live AI and technology features.
* **Stadium Gold** (`#F59E0B`): Highlights high-intensity wickets and match-turning boundaries.
* **Deep Stadium Sky Navy** (`#020617`): Premium background for a true dark-mode stadium experience.

---
*Built for the GDG Cloud Hackathon | Repurposing High-Reliability Triage for Stadium-Scale Fan Engagement.*
