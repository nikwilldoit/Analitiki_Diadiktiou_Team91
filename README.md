# ROAM — Your world, your story | Version 2 (HW2)

ROAM is an interactive mobile-app prototype. It connects a personal world passport (visited, wishlist and planned countries) with a content-based travel recommender, a destination catalogue and a community for travel stories and potential travel buddies.

V2 builds on the team's final HW1 `lib.zip`, preserves the navy/mint/purple/amber theme and existing recommendation feedback and Copilot, and addresses the team's consolidated HW2 feedback list. All account, recommendation, cost, review and buddy operations are simulated locally. No credentials, payments or booking APIs are needed. Session changes reset when the app restarts.

## Run the application

### For the existing ROAM Flutter project

1. Install the current stable Flutter SDK and Google Chrome. Verify `flutter --version` and `flutter doctor`. On Windows, add the Flutter SDK's `bin` folder to PATH and restart your IDE/terminal if needed.
2. Open the **Flutter project root** (the folder containing `pubspec.yaml`), not `lib/`. Keep the existing Android/web scaffolding and Git history.
3. Extract this archive. Replace the existing Dart files in `lib/` with **all 14 Dart files** in the archive's `lib/`. Copy `README.md`, `V2_CHANGES.md`, `run_web.ps1` and the optional `test/widget_test.dart` to the corresponding locations. The test file replaces the template counter test.
4. From the project root:

```powershell
flutter pub get
flutter run -d chrome
```

On Windows you may alternatively invoke `powershell -ExecutionPolicy Bypass -File .\run_web.ps1` (execution-policy override applies only to this invocation). The same two Flutter commands work on macOS and Linux. If web files are missing, run `flutter create --platforms=web .` from the existing Flutter root, then ensure the V2 `lib/` is still in place.

### For reviewers cloning the private repository

After receiving repository access, clone the team's repo, enter the directory that contains `pubspec.yaml` (it may be `roam_app/`), run `flutter pub get`, and run `flutter run -d chrome`. The team should commit the complete Flutter project including `pubspec.yaml`, `lib/`, and the generated `web/` and `android/` folders, not just Dart files. Do not commit `.dart_tool/`, `build/` or IDE caches. No API key, account or backend setup is required.

### If you only have the source ZIP (no existing Flutter project)

Create a fresh Flutter project in a **new folder**, then copy the supplied source files over the generated files:

```powershell
flutter create --project-name roam_app --platforms=android,web roam_app
```

Copy the archive's `lib/` contents to `roam_app/lib/`, its `test/widget_test.dart` to `roam_app/test/widget_test.dart`, and the README and launcher to the project root. Then:

```powershell
cd roam_app
flutter pub get
flutter run -d chrome
```

The prototype uses the Flutter SDK and standard Dart libraries only. Current stable Flutter is recommended (the code uses Dart 3 syntax and `Image.network`'s web HTML fallback). Use the default Flutter web JS build, not a WebAssembly-only build, because the optional web photo adapter uses `dart:html`. On Android release builds, enable the Android INTERNET permission if online photos are desired. Offline illustrations and the world map remain available without internet.

## V2 demonstration / acceptance checks

1. **Onboarding:** go through the four welcome screens, or Skip / Guest. Try Sign Up / Log In and use sample credentials (e.g. demo@example.com and a dummy password). These screens do not authenticate a real account.
2. **Home / Passport:** select Asia, Europe, North America, South America, Africa or Oceania in the map dropdown. Tap Japan, select Wishlist, and browse Kyoto, Tokyo or Osaka. The whole country changes colour and country counts stay consistent. Tap the achievements card to see existing milestones.
3. **Discover:** search `Japan`, filter the catalogue, open Kyoto. Check description, best season, cost estimate, attractions, activities, local tips and other cities. Use Plan a trip to Kyoto to open the planner with that city selected.
4. **Plan trip:** clear the selected destination if desired. Set a budget per person, date range or duration, companions, region, season, style, accommodation, comfort, arrival/local transport and activities. Generate ranked mock recommendations; check the cost breakdown and Why this trip? sections. More like this and Not for me change the feed. A land transport choice limits mock results to Europe; availability is not checked. Save a trip and inspect its stored choices in Profile.
5. **Travel buddy:** choose Community → Travel buddies. For a known sample, select Kyoto and 2027-04-15 to 2027-04-20, choose Culture Lovers, age 18–25 and budget up to €1,200. Elena should match. Toggle the demo request. From a saved Kyoto trip, Find a buddy pre-fills its city and selected trip dates, if present. No real person is contacted.
6. **Community:** change the story category, country/city, travel category, age, budget and trip dates; reset filters. Open a story and mark it helpful. Compose a Destination review, choose Japan then Tokyo from the dependent city dropdown, set stars, age, budget and date, and publish. Changing the country resets the available cities. An arbitrary or mismatched city cannot be submitted through this form.
7. **Profile:** edit name, demo email, origin and avatar. A public HTTPS photo URL is optional; no photo upload or file storage is simulated. Select preferences and observe Travel DNA. Inspect, remove or search for a buddy from a saved plan.
8. **Copilot:** open the floating Ask ROAM button, try Beach escape, Under €800, or Nature & adventure. Tap a suggested destination to open the ranked planner. This is the existing guided mock conversation, not an LLM.

## Source structure

| File | Role |
| --- | --- |
| `main.dart` | Theme, onboarding gate, navigation and shared app state |
| `core.dart` | Original models, demo data, expanded state and rule-based recommender |
| `components.dart` | Shared components, destination sheet and Copilot |
| `passport.dart` | Home, offline Natural Earth map, stamps and achievements |
| `discover.dart` | Streamlined destination browsing |
| `planner.dart` | Trip preferences, ranked recommendations and saved plan actions |
| `community.dart` | Community feed, story/review composer and filters |
| `account.dart` | Onboarding, mock authentication, profile and editor |
| `buddies.dart` | Buddy profiles, date/age/budget filters and requests |
| `v2_data.dart` | Expanded destination catalogue, travel categories and saved trips |
| `photos.dart` | Optional free-licensed Wikimedia photo lookup and attribution |
| `photo_stub.dart`, `photo_web.dart`, `photo_io.dart` | Platform-specific, dependency-free photo HTTP adapters |

All UI parts use `part of 'main.dart';`; the three HTTP adapter files are separate libraries and have their own imports. Do not add independent imports to part files.

## Data, sources and limitations

- 50 destination entries across 20 countries; city validation uses this finite, curated demo catalogue, not a global geocoder. The map shows simplified Natural Earth country geometry inherited from HW1 (Natural Earth public-domain data: https://www.naturalearthdata.com/).
- 18 fictional buddy profiles and four original fictional community posts. Sample travel dates are mostly in 2027. Requests, likes, reviews, credentials and profile changes are in-memory only. Do not enter real passwords or sensitive data.
- Optional city photos are fetched from the public MediaWiki PageImages endpoint with `pilicense=free`, then credit/license information is requested from Wikimedia Commons. Tap the photo credit to see the file source, author and licence. The app falls back to its original illustrations if a photo or metadata cannot be loaded. A country preview shows a representative city from the catalogue. Photos require network access, and their availability is not guaranteed. Docs: https://www.mediawiki.org/wiki/API:Pageimages and https://www.mediawiki.org/wiki/API:Imageinfo.
- Travel costs are illustrative **per-person** amounts with an assumed departure from Athens. They change with selected accommodation, comfort, duration, activities and transport but are not booking quotes, availability or real journey-feasibility checks. Seasonal tips and attraction descriptions are curated demo content, not live travel guidance.
- The recommender is deterministic and content-based; the percentages are mock match scores, not calibrated probabilities. Copilot is rule-based. There is no trained AI, real backend, messaging, user authentication or live booking.

## Verification

The supplied Dart source has been structurally checked (balanced delimiters, complete part/import paths, unique destination IDs and map-country relationships), but the build environment used to prepare this source did not contain Flutter or Dart. **No actual Flutter compile, widget test, network-photo test or device test has been executed there.** Before submission, run these in your own Flutter environment:

```powershell
flutter analyze
flutter test
flutter run -d chrome
```

`test/widget_test.dart` contains state-level smoke tests for the map/city catalogue, trip costs/saved plans, and buddy filtering. Run through the acceptance checks above before committing V2.

## HW2 submission

See `V2_CHANGES.md` for the implementation decisions corresponding to the consolidated feedback. It is not a substitute for the interview report: record the feedback of **each of the five assigned reviewer-teams** individually, and explain which suggestions were followed or deferred. After testing, commit the source and full project scaffold to the existing private GitHub repository, retain the instructor's collaborator access (`tedaueb`), and submit as instructed in e-class.
