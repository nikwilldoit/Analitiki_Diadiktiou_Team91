# ROAM V2 — feedback implementation log

This is the mapping from the consolidated change list supplied by the team to the V2 source. It does not invent team-specific interview findings, feedback quotes or reviewer identities. Use the actual interview notes for the required HW2 report.

| # | Feedback / change | V2 decision and rationale |
|---|---|---|
| 1 | Onboarding | Four short slides with skip/guest access. New users learn the map, wishlist, recommender and community without being forced into a login. |
| 2 | Discover | Removed the large editor's spotlight and redundant instructional card; search, region chips, wishlist filter and destination cards are the primary content. |
| 3 | Discover vs Plan Trip | Discover focuses on browsing; Plan Trip collects trip parameters and produces ranked, saveable plans. A deliberate CTA connects a chosen city to a targeted plan. |
| 4 | Planner customization | Added accommodation and comfort level, arrival/local transport, dates, duration and activity choices. They affect simulated costs or ranking rather than being decorative controls. |
| 5 | Destination details | Each curated destination has a description, sights, activities, sample costs, season and local tip; linked stories appear when present. Optional real city photos with attribution and illustrated fallback avoid shipping an unreliable large asset bundle. |
| 6 | Travel buddy | Separate Community mode with 18 fictional profiles, shared-interest ranking, date overlap, location filters, and simulated request/withdraw. Saved trip city and dates can pre-fill search. No actual messaging. |
| 7 | Community filters | Added destination, travel category, age, maximum budget and date range in a collapsible filter card. Kept story-topic filters and likes. |
| 8 | Travel categories | Seven requested categories are available in profile, community filters and review composer. Profile categories contribute to the existing four-vibe taste model. |
| 9 | Map zoom | Added continent dropdown for automatic geographic viewport fitting; preserved interactive country polygons, stamp colours, and pinch/drag. |
| 10 | More cities | Expanded from 15 destination entries to 50. Related cities share a country stamp and appear in country details. |
| 11 | Review validation | Country and dependent city dropdown, title/body validation, age, budget, date and optional star review. Validation is against the curated catalogue. |
| 12 | Authentication | Added simulated sign-up/login screens, basic demo field checks and continue as guest. No real authentication, credential storage or backend. |
| 13 | Personal profile | Added editable name, demo email, country, avatar/optional photo URL, travel preferences and saved trip snapshots; preserved achievements through Home. |
| 14 | Home | Clarified the value proposition and added quick access to Explore, Plan Trip, Community and Profile; retained the country map and stats. |
| 15 | Installation & README | Added reviewer-oriented instructions, an optional PowerShell launcher and state-level tests. Existing full Flutter project scaffold must be kept/committed. |

## Scope and implementation decisions

- Existing dark theme and shared components were retained. New UI is grouped into cards and collapsible filters instead of placing all controls on a single screen.
- Country colours remain country-level stamps, while recommendations and saved plans are city-level. This prevents a second city from duplicating a country in passport statistics.
- Mock data and session-local state remain the default. No real authentication, real buddy messaging, booking integrations or trained AI were introduced. Photo fetching is optional and is the only external service in the V2 app.
- Full offline image bundling and global city validation were not implemented; the prototype uses a free-photo lookup with fallback and a finite validated catalogue. These are engineering scope choices, not claims about what any reviewer said.
- The assignment requires feedback from five reviewer-teams. The supplied consolidated list describes four teams; the remaining team-specific feedback must be documented from real notes, not invented.

## Status of testing

Source structure was checked, but the Flutter SDK was unavailable in the preparation environment. The included tests and manual acceptance checklist must be run on the team's device before the GitHub submission. No GitHub commit was made on the team's behalf.
