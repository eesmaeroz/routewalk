# 🚶 RouteWalk

**RouteWalk** is a Flutter & Firebase walking app that plans a loop route around you, tracks your walk live, and tells you short AI-generated stories about historic places you pass.

Pick how far you want to walk, choose one of three themed routes, and start walking. RouteWalk records your distance, pace and calories, and saves every walk to your profile so you can share progress with friends.

<!-- Screenshots: add 3–4 images to a /screenshots folder and uncomment
<p align="center">
  <img src="screenshots/onboarding.png" width="200"/>
  <img src="screenshots/routes.png" width="200"/>
  <img src="screenshots/tracking.png" width="200"/>
  <img src="screenshots/social.png" width="200"/>
</p>
-->

## ✨ Features

- **Themed route suggestions:** enter a distance and get three loop routes that start and end at your location: *Historic Route*, *Nature & Parks* and *Quiet Streets*. Each one shows its distance, estimated time and difficulty (Easy / Medium / Hard).
- **Real walking routes:** routes are calculated on real streets and footpaths with the OSRM routing engine and drawn on an OpenStreetMap map.
- **Live activity tracking:** a GPS position stream measures distance, duration, pace and calories while you walk.
- **AI stories along the way:** RouteWalk finds the nearest historic place with the Overpass API (OpenStreetMap), and an LLM writes a 2–3 sentence story about it in Turkish.
- **Profile & history:** sign up with email, then edit your profile and see all your past walks.
- **Social:** search for users, send and accept friend requests, and see your friends.
- **Onboarding:** a short welcome flow on first launch.

## 🛠️ Tech Stack

| Area | Tools |
|---|---|
| Mobile | Flutter, Dart |
| Maps & location | flutter_map, OpenStreetMap, latlong2, geolocator |
| Routing | OSRM (foot profile) |
| Places | Overpass API |
| Backend | Firebase Authentication, Cloud Firestore, Cloud Functions (Node.js) |
| AI | Google Gemini API (in the app), Claude API (Cloud Function version) |
| Storage | shared_preferences |

## 🏗️ Project Structure

```
lib/
├── main.dart                  # App entry, onboarding/auth routing
├── constants/colors.dart      # Color palette
├── models/                    # Activity, RouteModel
├── screens/                   # Onboarding, login, register, home, route selection,
│                              # map, tracking, profile, social
├── services/
│   ├── route_service.dart     # Builds loop routes with OSRM
│   └── story_service.dart     # Overpass lookup + AI story generation
└── widgets/widgets.dart       # Reusable UI components
functions/
└── index.js                   # generateStory Cloud Function (keeps the API key on the server)
```

Firestore collections: `users`, `activities`, `friendRequests`, `friends`.

## 🚀 Getting Started

**Requirements:** Flutter SDK (Dart ^3.11), a Firebase project, and a Gemini API key.

```bash
git clone https://github.com/eesmaeroz/routewalk.git
cd routewalk
flutter pub get
```

1. Connect your own Firebase project with `flutterfire configure`. This regenerates `lib/firebase_options.dart`. Then enable **Email/Password** sign-in and **Cloud Firestore**.
2. Run the app with your Gemini key. The key is passed at build time and is never stored in the code:

```bash
flutter run --dart-define=GEMINI_API_KEY=your_key_here
```

**Optional (server-side stories):** deploy the Cloud Function so the API key stays on the server:

```bash
cd functions && npm install
firebase functions:config:set claude.api_key="your_key_here"
firebase deploy --only functions
```

## 🗺️ Roadmap

- Use real points of interest (historic sites, parks) as route waypoints for each theme
- Activity feed for friends
- Offline map tiles

## 👩‍💻 Author

**Esma Eröz**: [GitHub](https://github.com/eesmaeroz) · [LinkedIn](https://www.linkedin.com/in/esma-eröz-481a47296)
