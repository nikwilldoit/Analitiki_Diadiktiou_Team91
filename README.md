# ROAM - Your World, Your Story

> **Looking for Version 1 (HW1)?** The original source code can be found under [Releases](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/releases) and [Tags](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/tags). The `main` branch contains Version 2 (HW2).

ROAM is an interactive travel app prototype built with Flutter. It combines a personal travel passport, destination discovery, personalized trip recommendations and a travel community in one application.

## Features

- **Travel Passport:** Interactive world map with visited, wishlist and planned countries, continent zoom and travel statistics.
- **Discover:** Explore 50 cities across 20 countries, with photos, attractions, activities and travel tips.
- **Plan Trip:** Personalized destination recommendations based on budget, travel dates, interests, accommodation and transport preferences.
- **AI Copilot:** Interactive travel assistant for discovering destinations and refining recommendations.
- **Community:** Share travel experiences, review destinations and find potential travel companions using personalized filters.
- **Profile:** Manage travel preferences, personal information and saved trips, with mock sign-up, login and guest access.

## What's new in V2?

Version 2 was developed based on reviewer feedback collected during HW2. Key improvements include onboarding, clearer navigation, richer destination information, additional trip customization, travel buddy matching, expanded community filters and improved map navigation.

V2 Report: [`V2 Report`](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/blob/main/version_two_report.pdf)

The original design and core functionalities have been preserved.

## Getting started

**Requirements:** Flutter SDK and Google Chrome.

Clone the repository:

```bash
git clone https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91.git
cd Analitiki_Diadiktiou_Team91
cd roam_app
```

Open the Flutter project folder containing `pubspec.yaml` (`roam_app/` if the project is nested), then run:

```bash
flutter pub get
flutter run -d chrome
```

No additional packages, API keys or backend configuration are required. An internet connection is optional for loading destination photos; offline illustrations are available as a fallback.

## Prototype scope

ROAM is an interactive academic prototype. Recommendations, authentication, estimated travel costs and travel buddy interactions use mock data. Changes are stored in memory during the session. No real bookings, payments or authentication take place.

The world map uses Natural Earth geographical data. Destination photographs are retrieved from Wikimedia where available.

## Project information

**Course:** Analitiki Diadiktiou - Athens University of Economics and Business (AUEB)  
**Team:** 91  
**Technologies:** Flutter, Dart  
**Current version:** V2 (HW2)
