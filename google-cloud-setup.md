# 🛠️ Google Cloud Infrastructure Setup Guide

Welcome to the **CricketPulse** infrastructure setup guide. As a Lead Cloud Architect at Google, I have designed this deployment plan to ensure maximum scalability, stateless execution on **Google Cloud Run**, and real-time multiplayer sync with **Firebase Firestore**.

---

## 1. Services to Enable in Google Cloud Console

Before running any deployment commands, enable the following APIs in your Google Cloud Project:

1. **Cloud Run API** (`run.googleapis.com`): Host our stateless Express/Gemini container.
2. **Artifact Registry API** (`artifactregistry.googleapis.com`): Manage our secure Docker images.
3. **Cloud Build API** (`cloudbuild.googleapis.com`): Automatically compile and build our container images.
4. **Vertex AI API** (`aiplatform.googleapis.com`): Access the Gemini 2.5 Flash model API with ultra-low latency.
5. **Firestore API** (`firestore.googleapis.com`): Powers the real-time Single Source of Truth database.

---

## 2. Command Line Interface (gcloud CLI) Deployment

Ensure you have the [Google Cloud SDK](https://cloud.google.com/sdk) installed and configured on your machine, then run these steps:

### Step 1: Login & Configure Project
```powershell
# Authenticate with your Google account
gcloud auth login

# Set your active hackathon Google Cloud project ID
gcloud config set project YOUR_PROJECT_ID
```

### Step 2: Enable Services via CLI
```powershell
gcloud services enable `
    run.googleapis.com `
    artifactregistry.googleapis.com `
    cloudbuild.googleapis.com `
    aiplatform.googleapis.com `
    firestore.googleapis.com
```

### Step 3: Initialize Firestore Database
Ensure Firestore is initialized in Native Mode.
```powershell
# Create a Native Firestore database in your region (e.g., us-central1)
gcloud firestore databases create --location=us-central1
```

### Step 4: Build and Deploy Stateless backend to Cloud Run
Navigate to the `backend/` directory in your terminal and execute:

```powershell
cd backend

# Build the container securely on Google Cloud Build
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/cricketpulse-backend:v1

# Deploy the container statelessly to Google Cloud Run
gcloud run deploy cricketpulse-matchinsightengine-backend `
    --image gcr.io/YOUR_PROJECT_ID/cricketpulse-backend:v1 `
    --platform managed `
    --region us-central1 `
    --allow-unauthenticated `
    --set-env-vars GEMINI_API_KEY="YOUR_GEMINI_API_KEY"
```

> [!NOTE]
> On Cloud Run, the backend automatically utilizes the built-in **Compute Engine Default Service Account** which is pre-authorized to read and write to Firestore. No complex credentials keys are needed, enforcing solid security hygiene!

---

## 3. Firebase Frontend Hosting Setup (Optional)

To publish your Flutter Web client to **Firebase Hosting**:

```powershell
# Install the Firebase CLI tool globally
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Hosting inside your Flutter project root
firebase init hosting
```
- Select your project: `YOUR_PROJECT_ID`
- What do you want to use as your public directory? `build/web`
- Configure as a single-page app? `Yes`

Compile and deploy your frontend client:
```powershell
# Build Flutter Web client
flutter build web --web-renderer canvaskit

# Deploy to Firebase Hosting
firebase deploy --only hosting
```
