# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [Unreleased] - 2026-12-30 (Android Release Build)

- **Status**: Uncommitted working-tree progression after `7805c87`; commit-hash entry to be finalized on commit.

### Progression Summary
Configured Filevia for Android release: set `android:label="Filevia"` and added `INTERNET` / `ACCESS_NETWORK_STATE` permissions in `android/app/src/main/AndroidManifest.xml`, set `applicationId = "com.filevia.app"`, `compileSdk = 37`, and enabled core library desugaring (`com.android.tools:desugar_jdk_libs:2.1.4`) in `android/app/build.gradle.kts`.
Built `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (55.7 MB) with `flutter build apk --release` and documented APK build and `adb install` instructions in `README.md`.

---

## [79a6b11] - 2026-12-30 (UI Polish)

- **Status**: Uncommitted working-tree progression after `c7566ae`; commit-hash entry to be finalized on commit.

### Progression Summary
Audited all Filevia screens and widgets for placeholders, spacing, alignment, typography, icons, responsiveness, and animations.
Added smooth `AnimatedSwitcher` cross-fade transitions for the main shell AppBar title (`lib/screens/main_shell_screen.dart`) while preserving `IndexedStack` tab state.
Verified `flutter analyze` (0 issues) and `flutter test` (46/46 passing).

---

## [7c5f889] - 2026-12-30 (Full Suite Verification)

- **Status**: Verified all Filevia screens, navigation, buttons, search, naming helper, PDF export, saved documents, offline support, notifications, and security features.

### Progression Summary
Ran `flutter analyze` (0 issues) and `flutter test` (46/46 tests passing across `widget_test.dart`, `notification_test.dart`, `offline_support_test.dart`, and `security_test.dart`) with no bugs found.

---

## [a1d6676] - 2026-12-30 (Security Hardening)

- **Status**: Uncommitted working-tree progression after `c6941e6`; commit-hash entry to be finalized on commit.

### Progression Summary
Added `InputSanitizer` (`lib/services/input_sanitizer.dart`) for control-character stripping, length clamping, folder sanitization, title/note validation, and crash-safe JSON decoding (`tryDecodeJsonList` / `tryDecodeJsonMap`).
Hardened local storage services (`ProfileStorageService`, `SettingsStorageService`, `HistoryStorageService`, `ChecklistStorageService`, `SavedDocumentsStorageService`, `GuidanceStorageService`) against malformed JSON, and added global `FlutterError.onError`, `PlatformDispatcher.instance.onError` (`lib/main.dart`), and `ErrorWidget.builder` (`lib/app.dart`) crash boundaries.
Added `PrivacyStorageService` (`lib/services/privacy_storage_service.dart`) and **Clear All Local Data** in `SettingsScreen` (`lib/screens/settings_screen.dart`).
Added `test/security_test.dart`, updated `README.md`, and verified `flutter analyze` and `flutter test`.

---

## [4448f23] - 2026-12-30 12:08:48 IST

- **Progression**: `1a636df` --> `f6aef7b` --> `4448f23`
- **Old Commit Hash**: `1a636df`
- **New Commit Hash**: `4448f23`
- **Timestamp (IST)**: `2026-12-30 12:08:48 IST`
- **Commit Message**: `feat(offline): cache document guidance locally and add connectivity notices`

### Progression Summary
Added `GuidanceStorageService` (`lib/services/guidance_storage_service.dart`, persisted under `filevia_guidance_cache_v1`) to cache all 20 document guidance entries locally on startup via `FileviaApp`.
Added `ConnectivityProvider` (`lib/providers/connectivity_provider.dart`) to track offline/online state and `Offline-Only Mode`, and updated `DocumentGuidanceView` (`lib/widgets/document_guidance_view.dart`) with a clear online-only notice and connectivity-aware copy message for `.gov.in` portal links.
Confirmed all core modules (guidance, saved documents, checklists, history, profile, settings, reminders) persist locally via `shared_preferences` and function offline.
Added `test/offline_support_test.dart`, updated `README.md`, and verified `flutter analyze` (0 issues) and `flutter test` (42/42 passed).

### Keylogger Report
The newest log in `setup/keylogger/Windows/logs/` remains `2026-12-29__19-02-00.log` (114 bytes, 1 window transition in VS Code `PROMPT.md - app final`).
No new keylogger entries were written during this offline-support session, so no manual keystroke traces matched the 8 committed files.
No secret or credential patterns matched in the scanned log snapshot.
All committed files and tests match the verified working tree.

---

## [1a636df] - 2026-12-30 11:59:42 IST

- **Progression**: `4e80865` --> `aff31b9` --> `1a636df`
- **Old Commit Hash**: `4e80865`
- **New Commit Hash**: `1a636df`
- **Timestamp (IST)**: `2026-12-30 11:59:42 IST`
- **Commit Message**: `feat(notifications): add multilingual support and local document reminders`

### Progression Summary
Completed EN/TA/HI multilingual support (`AppLocalizations`, `AppLocalizationsScope`, `GlobalCupertinoLocalizations.delegate` from `cupertino_ui`) translating navigation, buttons, menus, instructions, and messages across Filevia.
Added `flutter_local_notifications: ^23.2.0` and `timezone: ^0.11.2`, `DocumentReminder` / `ReminderKind` / `notificationIdFor` (`lib/models/document_reminder.dart`), `ReminderStorageService`, `NotificationService` / `LocalNotificationService`, and `NotificationProvider` with permission checks, checklist daily 9:00 AM alerts, and custom reminder CRUD.
Created `NotificationsScreen` (`lib/screens/notifications_screen.dart`), wired `/notifications`, AppBar bell badge, and `SettingsScreen` master + per-kind toggles, and updated `AndroidManifest.xml` with notification/exact-alarm/boot permissions and receivers.
Updated `README.md`, added `test/notification_test.dart`, and verified `flutter analyze` (0 issues) and `flutter test` (39/39 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__19-02-00.log` (114 bytes, 1 window transition in VS Code `PROMPT.md - app final`).
Earlier rotated session logs (`2026-12-29__13-02-47.log` through `2026-12-29__19-02-00.log`) were also included in the index during this commit.
No secret or credential patterns matched in the scanned log snapshot.
All committed files and tests remain consistent with the verified working tree.

---

## [4e80865] - 2026-12-29 19:07:34 IST

- **Progression**: `ba9901c` --> `13cbd31` --> `4e80865`
- **Old Commit Hash**: `ba9901c`
- **New Commit Hash**: `4e80865`
- **Timestamp (IST)**: `2026-12-29 19:07:34 IST`
- **Commit Message**: `feat(settings): add persistent theme, language, font, notification, and privacy settings`

### Progression Summary
Added `AppLanguage`, `FontSizeOption`, and `AppSettings` (`lib/models/app_settings.dart`), `SettingsStorageService` (`lib/services/settings_storage_service.dart`, persisted under `filevia_app_settings_v1`), and `SettingsProvider` (`lib/providers/settings_provider.dart`).
Built `SettingsScreen` (`lib/screens/settings_screen.dart`) with Light/System/Dark theme selector, live Font Size scaling (90%-124%), Language selection (English, Hindi, Tamil, Malayalam) with greeting preview, Notification preferences, Privacy & Data toggles (including Clear Activity History), and Reset All Settings to Defaults.
Wired `SettingsProvider` into `FileviaApp` (applying live `MediaQuery.textScaler` scaling and syncing theme + `HistoryProvider.trackingEnabled`), `MainShellScreen` AppBar gear icon, `ProfileScreen` (`Application Settings`), and named route `/settings`.
Updated `README.md` and `widget_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (30/30 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__19-02-00.log` (114 bytes, 1 window transition at 19:02 IST).
It records brief VS Code (`PROMPT.md - app final`) activity rather than manual edits to the 15 settings files committed here.
No secret or credential patterns matched in the scanned log snapshot.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [ba9901c] - 2026-12-29 19:00:14 IST

- **Progression**: `2a978df` --> `aac5b41` --> `ba9901c`
- **Old Commit Hash**: `2a978df`
- **New Commit Hash**: `ba9901c`
- **Timestamp (IST)**: `2026-12-29 19:00:14 IST`
- **Commit Message**: `feat(profile): implement validated user profile, usage stats, and activity summary`

### Progression Summary
Added `UserProfile` (`lib/models/user_profile.dart`), `ProfileStorageService` (`lib/services/profile_storage_service.dart`, persisted under `filevia_user_profile_v1`), and `ProfileProvider` (`lib/providers/profile_provider.dart`) with name (2-60 chars) and email regex validation, role options, and reset support.
Upgraded `ProfileScreen` with an initials avatar header, **Edit Profile** validated form dialog, **Reset** action, live **Application Usage Statistics** (Saved Items, Activity Events, Checklist Ready %, Folders), and **Saved Activity Summary** with type counts and recent entries.
Wired `ProfileProvider` through `FileviaApp` and `MainShellScreen` so profile changes and live workspace stats update reactively across the app.
Updated `README.md` and `widget_test.dart` (adding unit/widget tests and `ensureVisible` before tapping History in `ProfileScreen`); verified `flutter analyze` (0 issues) and `flutter test` (28/28 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__18-51-54.log` (322 bytes, 3 window transitions from 18:51 to 18:58 IST).
It records brief VS Code (`PROMPT.md - app final`, `Antigravity Settings`) and lock-screen transitions rather than manual edits to the 11 profile module files.
No secret or credential patterns matched in the scanned log snapshot.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [2a978df] - 2026-12-29 15:52:55 IST

- **Progression**: `b4ed05e` --> `d67e6ae` --> `2a978df`
- **Old Commit Hash**: `b4ed05e`
- **New Commit Hash**: `2a978df`
- **Timestamp (IST)**: `2026-12-29 15:52:55 IST`
- **Commit Message**: `feat(pdf): add PDF report generation, preview, save, and share`

### Progression Summary
Added `pdf: ^3.14.0` and `printing: ^6.0.0` dependencies (`pubspec.yaml`, `pubspec.lock`) and created `PdfReportService` (`lib/services/pdf_report_service.dart`) to generate clean, government-services styled A4 PDF reports for both document guidance pages and Document Naming Helper results.
Preserved clear `Verified Info`, `Example Only`, and `General Guidance` labels, structured tables, navy headers, and page-numbered footers, with `safePdfFileName` sanitization for exported files.
Built `PdfPreviewScreen` (`lib/screens/pdf_preview_screen.dart`) supporting in-app preview, save/print, and share actions, and wired **Export PDF Report** / **Export PDF** buttons into `DocumentGuidanceView` and `DocumentNamingHelperScreen`.
Updated `README.md` and `widget_test.dart` (verifying valid `%PDF-` bytes for verified guidance, general guides, and naming reports); verified `flutter analyze` (0 issues) and `flutter test` (26/26 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (4,597 bytes, 9 window transitions from 15:19 to 15:49 IST).
It reflects switching between Microsoft Edge and Visual Studio Code (`PROMPT.md - app final`) during session re-authentication and prompt confirmation rather than manual edits to the 10 PDF feature files.
No secret or credential patterns matched in the scanned log snapshot.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [b4ed05e] - 2026-12-29 15:34:29 IST

- **Progression**: `40db5e4` --> `929c509` --> `b4ed05e`
- **Old Commit Hash**: `40db5e4`
- **New Commit Hash**: `b4ed05e`
- **Timestamp (IST)**: `2026-12-29 15:34:29 IST`
- **Commit Message**: `feat(history): implement locally persisted user activity history`

### Progression Summary
Added `ActivityType` / `ActivityEntry` (`lib/models/activity_entry.dart`), `HistoryStorageService` (`lib/services/history_storage_service.dart`, persisted under `filevia_activity_history_v1`), and `HistoryProvider` (`lib/providers/history_provider.dart`) with deduplicated tracking capped at 100 entries.
Upgraded `HistoryScreen` with type filter chips (`All`, `Viewed`, `Searches`, `Filenames`, `Checklists`), tap-to-reopen actions (including re-copying generated filenames), individual **Delete entry** with **Undo**, and **Clear All** with confirmation dialog.
Wired automatic tracking for viewed documents (`GovernmentServiceDetailScreen`, `CategoryDocumentDetailScreen`), searches (`SearchScreen`), copied generated filenames (`DocumentNamingHelperScreen`), and completed checklists (`ChecklistProvider.onChecklistCompleted`).
Updated `README.md` and `widget_test.dart` (also deferring `SearchScreen` initial-query history recording via `addPostFrameCallback`); verified `flutter analyze` (0 issues) and `flutter test` (25/25 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (870 bytes, 5 window transitions).
It grew by 16 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 20 history files.
No secret or credential patterns are referenced in the committed changes.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [40db5e4] - 2026-12-29 15:27:32 IST

- **Progression**: `4d329ec` --> `4a474ce` --> `40db5e4`
- **Old Commit Hash**: `4d329ec`
- **New Commit Hash**: `40db5e4`
- **Timestamp (IST)**: `2026-12-29 15:27:32 IST`
- **Commit Message**: `feat(saved): implement locally persisted bookmarks and folder organization`

### Progression Summary
Added `SavedEntryType` / `SavedEntry` (`lib/models/saved_entry.dart`), `SavedDocumentsStorageService` (`lib/services/saved_documents_storage_service.dart`, persisted under `filevia_saved_entries_v1`), and `SavedDocumentsProvider` (`lib/providers/saved_documents_provider.dart`) with 3 starter bookmarks seeded on first launch.
Upgraded `SavedDocumentsScreen` with save custom document dialog, direct open-to-view navigation, folder organization (`Move to folder` + custom folders), remove with **Undo** snackbar, and type/folder filter chips.
Wired `savedProvider` through `FileviaApp`, `MainShellScreen`, `HomeScreen`, `ExploreScreen`, `SearchScreen`, and `ProfileScreen`, adding live bookmark toggles to `GovernmentServiceDetailScreen`, `CategoryDocumentDetailScreen`, and `DocumentCategoriesScreen`.
Updated `README.md` and `widget_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (23/23 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (854 bytes, 5 window transitions).
It reflects brief session switching and prompt confirmation rather than manual edits to the 18 Saved Documents files committed here.
No secret or credential patterns are referenced in the committed changes.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [4d329ec] - 2026-12-29 15:10:53 IST

- **Progression**: `5fb3b1e` --> `ba7d271` --> `4d329ec`
- **Old Commit Hash**: `5fb3b1e`
- **New Commit Hash**: `4d329ec`
- **Timestamp (IST)**: `2026-12-29 15:10:53 IST`
- **Commit Message**: `feat(checklist): add interactive document checklists with local persistence`

### Progression Summary
Added `shared_preferences: ^2.5.6`, `ChecklistItem` / `DocumentChecklist` models (`lib/models/document_checklist.dart`), `ChecklistStorageService` (`lib/services/checklist_storage_service.dart`), and `ChecklistProvider` (`lib/providers/checklist_provider.dart`) with full offline CRUD, automatic local persistence (`filevia_checklists_v1`), and 2 starter checklists on first launch.
Built `ChecklistsScreen` (overall progress hero card, template creation dialog, summary cards with progress bars and edit/delete controls) and `ChecklistDetailScreen` (interactive checkboxes, edit metadata, add/edit/delete items with quick government-service chips).
Extracted dialog forms into dedicated `StatefulWidget`s so `TextEditingController`s dispose cleanly after closing animations, and guarded `ChecklistProvider` with `_isDisposed`.
Wired `/checklists` route from Home (`Checklists` quick action) and Profile (`Document Checklists`), updated `README.md` and `widget_test.dart`, and verified `flutter analyze` (0 issues) and `flutter test` (21/21 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (31 bytes, 0 window transitions).
It grew by 14 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 18 checklist files.
No secret or credential patterns are referenced in the committed changes.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [5fb3b1e] - 2026-12-29 15:04:37 IST

- **Progression**: `8ccc3dc` --> `1a11c90` --> `5fb3b1e`
- **Old Commit Hash**: `8ccc3dc`
- **New Commit Hash**: `5fb3b1e`
- **Timestamp (IST)**: `2026-12-29 15:04:37 IST`
- **Commit Message**: `feat(compare): add side-by-side government document comparison table`

### Progression Summary
Added `DocumentComparisonScreen` (`lib/screens/document_comparison_screen.dart`) allowing users to select two or more of the 8 verified government documents using `FilterChip` selectors or quick presets (**Aadhaar vs PAN**, **Identity Trio**, **Income vs Community**).
Built a clean, horizontally scrollable zebra-striped comparison table displaying Category, Issuing Authority, Purpose, Required Documents, Validity, Accepted Formats, Common Usage, and verified Official Portals, plus tap-header navigation to full guidance and **Copy Summary** clipboard export.
Wired named route `/compare-documents` and added entry points in `HomeScreen` (responsive side-by-side card alongside Document Naming Helper), `ExploreScreen` (`Compare` button), and `ProfileScreen`.
Updated `README.md` and `widget_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (19/19 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (17 bytes, 0 window transitions).
It grew by 14 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 9 comparison files.
No secret or credential patterns are referenced in the committed changes.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [8ccc3dc] - 2026-12-29 15:01:12 IST

- **Progression**: `290c4ed` --> `fd551e0` --> `8ccc3dc`
- **Old Commit Hash**: `290c4ed`
- **New Commit Hash**: `8ccc3dc`
- **Timestamp (IST)**: `2026-12-29 15:01:12 IST`
- **Commit Message**: `feat(guidance): add structured document guidance screens with verified labels`

### Progression Summary
Added `DocumentGuidance` (`lib/models/document_guidance.dart`) and `DocumentGuidanceService` (`lib/services/document_guidance_service.dart`) generating structured guidance for both the 8 verified government portal services and the 12 general category document guides without fabricating third-party URLs.
Built reusable `DocumentGuidanceView` (`lib/widgets/document_guidance_view.dart`) displaying Document Purpose, Required Information, numbered Preparation Steps, copyable Naming Examples (using placeholder `"Arjun Kumar"` with a one-tap **Try in Naming Helper** action), Accepted Formats, and Official Application Links.
Added an explicit label legend distinguishing `Verified Info` (official URLs and issuing authorities), `Example Only` (placeholder filenames), and `General Guidance` (preparation tips and format notes).
Upgraded `GovernmentServiceDetailScreen` and `CategoryDocumentDetailScreen`, added `initialRequest` prefill support to `DocumentNamingHelperScreen`, updated `README.md` and `widget_test.dart`, and verified `flutter analyze` (0 issues) and `flutter test` (18/18 passed).

### Keylogger Report
The newest rotated log in `setup/keylogger/Windows/logs/` is `2026-12-29__15-00-53.log` (3 bytes, 0 window transitions recorded yet).
Prior session activity resides in `2026-12-29__14-00-50.log`, `2026-12-29__13-02-47.log`, and `2026-12-29__12-01-32.log`, all kept local and unstaged.
Because the newest file captured only the commit confirmation, no detailed keystroke traces matched the 11 guidance files committed here.
No secret or credential patterns are referenced in the committed changes.

---

## [290c4ed] - 2026-12-29 14:57:15 IST

- **Progression**: `531f23b` --> `8320adc` --> `290c4ed`
- **Old Commit Hash**: `531f23b`
- **New Commit Hash**: `290c4ed`
- **Timestamp (IST)**: `2026-12-29 14:57:15 IST`
- **Commit Message**: `feat(naming): build Document Naming Helper with live preview and clipboard copy`

### Progression Summary
Added `NamingStyle`, `FileExtensionOption`, `DocumentNamingRequest`, and `GeneratedFileName` models (`lib/models/naming_request.dart`) along with `DocumentNamingService` (`lib/services/document_naming_service.dart`) to sanitize illegal characters, strip duplicate extensions, validate issue years, suggest folder paths, and format filenames in 4 styles (`Organized`, `snake_case`, `kebab-case`, `Compact`).
Built `DocumentNamingHelperScreen` with live navy preview card, character-length safety badge, document/person/type/year/purpose inputs with preset chips, copy-filename and copy-full-path buttons, and an all-format comparison list.
Wired named route `/naming-helper`, added a featured **Document Naming Helper** card on `HomeScreen`, and added a quick link in `ProfileScreen`.
Updated `README.md` and `widget_test.dart` (including mocked `Clipboard.setData` payload verification); verified `flutter analyze` (0 issues) and `flutter test` (16/16 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (1,476 bytes, 8 window transitions).
It grew by 16 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 12 Naming Helper files.
No secret or credential patterns are referenced in the committed changes.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [531f23b] - 2026-12-29 14:52:36 IST

- **Progression**: `8e2629a` --> `b27f86b` --> `531f23b`
- **Old Commit Hash**: `8e2629a`
- **New Commit Hash**: `531f23b`
- **Timestamp (IST)**: `2026-12-29 14:52:36 IST`
- **Commit Message**: `feat(search): add offline document search with suggestions and recent history`

### Progression Summary
Added `SearchResultItem` (`lib/models/search_result.dart`), `DocumentSearchService` (`lib/services/document_search_service.dart`), and `SearchProvider` (`lib/providers/search_provider.dart`) supporting ranked offline search across all 20 categorized documents and 8 verified government portals by name, category, subtitle, and keywords.
Built `SearchScreen` (`lib/screens/search_screen.dart`) with clear button, category filter chips, live and default search suggestions, session-scoped recent searches (per-item remove and clear all), and a dedicated no-results screen with recovery suggestions.
Wired named route `/search`, added an AppBar search icon across all 5 tabs in `MainShellScreen`, and routed `HomeScreen` search bar submissions directly into `SearchScreen`.
Updated `README.md` and `widget_test.dart` with search unit and widget tests; verified `flutter analyze` (0 issues) and `flutter test` (14/14 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (1,460 bytes, 8 window transitions from 14:23 to 14:46 IST).
It reflects switching between Visual Studio Code (`PROMPT.md - app final`), Quick settings, and Microsoft Edge before returning to VS Code for the search request.
No secret or credential patterns were matched in the scanned log snapshot.
All active and rotated session log files remain local and unstaged in the working tree.

---

## [8e2629a] - 2026-12-29 14:37:57 IST

- **Progression**: `b9d433a` --> `7421851` --> `8e2629a`
- **Old Commit Hash**: `b9d433a`
- **New Commit Hash**: `8e2629a`
- **Timestamp (IST)**: `2026-12-29 14:37:57 IST`
- **Commit Message**: `feat(categories): add 5-category document directory and detail navigation`

### Progression Summary
Added `DocumentCategoryItem` and `CategoryDocumentItem` models (`lib/models/document_category.dart`) and `DocumentCategoryCatalog` (`lib/services/document_category_catalog.dart`) organizing 20 documents into Identity, Education, Financial, Address Proof, and Government Certificates.
Built `DocumentCategoriesScreen` with search, category filter chips, grouped icon/description cards, and responsive 1-col / 2-col document rows, plus `CategoryDocumentDetailScreen` for guide documents.
Linked documents matching the 8 central government portals directly to `GovernmentServiceDetailScreen`, and wired `/document-categories` from Home (`See all`) and Profile (`Document Categories`).
Updated `README.md` and `widget_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (12/12 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (210 bytes, 2 window transitions).
It grew by 16 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 13 category files.
All active and rotated session log files remain local and unstaged in the working tree.
No secret or credential patterns are referenced in the committed changes.

---

## [b9d433a] - 2026-12-29 14:34:13 IST

- **Progression**: `0f03f17` --> `b3074b6` --> `b9d433a`
- **Old Commit Hash**: `0f03f17`
- **New Commit Hash**: `b9d433a`
- **Timestamp (IST)**: `2026-12-29 14:34:13 IST`
- **Commit Message**: `feat(services): add Government Services module with 8 verified portals`

### Progression Summary
Added `OfficialLink` and `GovernmentService` models (`lib/models/government_service.dart`) and the offline `GovernmentServiceCatalog` (`lib/services/government_service_catalog.dart`) covering Aadhaar, PAN, Passport, Voter ID, Driving Licence, Ration Card, Income Certificate, and Community Certificate with verified HTTPS official portal links.
Built `GovernmentServiceDetailScreen` displaying issuing authority, summary, validity, processing guidance, common uses, required documents checklist, safety note, and offline copy-to-clipboard official link cards.
Wired all 8 services into `ExploreScreen` and updated `HomeScreen` category counts and Popular Documents to open detail views directly; hardened `StatusBadge` against narrow-screen overflow.
Updated `README.md` with the verified official portals table and expanded `widget_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (10/10 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (194 bytes, 2 window transitions).
It grew by 14 bytes since the previous commit, reflecting only brief confirmation input rather than manual edits to the 12 module files.
All active and rotated session log files remain local and unstaged in the working tree.
No secret or credential patterns are referenced in the committed changes.

---

## [0f03f17] - 2026-12-29 14:29:17 IST

- **Progression**: `c088f2d` --> `e878e0b` --> `0f03f17`
- **Old Commit Hash**: `c088f2d`
- **New Commit Hash**: `0f03f17`
- **Timestamp (IST)**: `2026-12-29 14:29:17 IST`
- **Commit Message**: `feat(home): build responsive Filevia home dashboard and reusable cards`

### Progression Summary
Added immutable dashboard models (`ServiceCategoryItem`, `PopularDocumentItem`, `RecentDocumentItem`) in `lib/models/document_entry.dart`.
Built reusable `QuickActionButton`, `CategoryTile`, and `DocumentListTile` widgets under `lib/widgets/` and exported them via `widgets.dart`.
Rebuilt `HomeScreen` as a responsive Filevia dashboard with welcome banner, live search bar, quick actions, 6 government service categories, popular documents, and recently viewed items, wired through `NavigationProvider.openExplore(...)` to `ExploreScreen`.
Updated `README.md` and `widget_test.dart` (fixing narrow-screen welcome badge overflow); verified `flutter analyze` (0 issues) and `flutter test` (8/8 passed).

### Keylogger Report
The newest active log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (180 bytes, 2 window transitions).
It captures minimal confirmation activity rather than manual edits to the 12 dashboard files committed here.
All active and rotated session log files remain local and unstaged in the working tree.
Future checkpoints can summarize any additional session activity recorded after this commit.

---

## [c088f2d] - 2026-12-29 14:14:25 IST

- **Progression**: `453ef4f` --> `2919dff` --> `c088f2d`
- **Old Commit Hash**: `453ef4f`
- **New Commit Hash**: `c088f2d`
- **Timestamp (IST)**: `2026-12-29 14:14:25 IST`
- **Commit Message**: `feat(nav): add 5-tab bottom navigation and core screens`

### Progression Summary
Added `AppDestination` and `NavigationProvider` (`ChangeNotifier`) plus named routes (`/`, `/explore`, `/saved`, `/history`, `/profile`) wired in `FileviaApp`.
Created `MainShellScreen` with a shared navy `AppBar`, `IndexedStack` preserving per-tab state, and a bordered Material 3 bottom `NavigationBar` for Home, Explore, Saved Documents, History, and Profile.
Built `ExploreScreen` (live search + category chips), `SavedDocumentsScreen` (`FileItem` list + bookmark toggle), `HistoryScreen` (chronological ledger + filters), and `ProfileScreen` (local profile, Light/System/Dark theme selector, quick links), and wired Home actions/cards to navigate across tabs.
Fixed narrow-viewport AppBar title overflow (`Flexible` + ellipsis) and compact theme selector spacing, updated `README.md`, and verified `flutter analyze` (0 issues) and `flutter test` (6/6 passed).

### Keylogger Report
The newest rotated log in `setup/keylogger/Windows/logs/` is `2026-12-29__14-00-50.log` (16 bytes, 0 window transitions recorded yet).
Earlier rotated logs (`2026-12-29__12-01-32.log` and `2026-12-29__13-02-47.log`) remain local and unstaged in this commit.
Because the newest file holds only minimal confirmation input, it does not contain detailed keystroke traces matching the 14 navigation files changed here.
All active and rotated session log files remain untouched in the working tree.

---

## [453ef4f] - 2026-12-29 13:03:24 IST

- **Progression**: `ff3fe85` --> `7b94415` --> `453ef4f`
- **Old Commit Hash**: `ff3fe85`
- **New Commit Hash**: `453ef4f`
- **Timestamp (IST)**: `2026-12-29 13:03:24 IST`
- **Commit Message**: `feat(ui): add navy government-services design system and responsive components`

### Progression Summary
Added a modern government-services color palette (`app_colors.dart`), offline-first typography scale (`app_typography.dart`), responsive breakpoint helpers (`app_breakpoints.dart`), and full Material 3 light/dark themes (`app_theme.dart`).
Created reusable UI components under `lib/widgets/`: `SurfaceCard`, `ServiceCard`, `IconTile`, `StatusBadge`, `SectionHeader`, `ResponsiveContainer`, and refreshed `EmptyStateView`.
Updated `HomeScreen` to showcase the responsive navy-and-white design system across 1/2/3-column layouts, palette swatches, typography, inputs, buttons, and status badges, and documented the system in `README.md`.
Expanded `widget_test.dart` for mobile (`390x844`), desktop (`1280x900`), theme toggling, and breakpoints; verified `flutter analyze` (0 issues) and `flutter test` (4/4 passed).

### Keylogger Report
The newest rotated log in `setup/keylogger/Windows/logs/` is `2026-12-29__13-02-47.log` (8 bytes, 0 window transitions recorded yet).
Session activity for the design system request was captured in the prior active log `2026-12-29__12-01-32.log`, which stays local and unstaged in this commit.
Because the newest file contains only the commit confirmation moment, no detailed keystroke content matched the 17 design-system files changed here.
Both log files remain untouched in the working tree for future checkpoints.

---

## [ff3fe85] - 2026-12-29 12:46:40 IST

- **Progression**: `5e2ecd2` --> `ff3fe85`
- **Old Commit Hash**: `5e2ecd2`
- **New Commit Hash**: `ff3fe85`
- **Timestamp (IST)**: `2026-12-29 12:46:40 IST`
- **Commit Message**: `feat(arch): scaffold Filevia Flutter project and layered architecture`

### Progression Summary
Replaced the stale `160000` `Common-Template` gitlink with tracked repository files, preserving all existing template files (`setup/`, `assets/`, `apk/`, `PROMPT.md`, `opencode.json`, `.gitignore`).
Scaffolded the Filevia Flutter project in `Source-Code/` (`android`, `web`, Flutter `3.50.3`) with organized `constants/`, `models/`, `providers/`, `screens/`, `services/`, `widgets/`, and `assets/` folders.
Added the starter Material 3 light/dark `FileviaApp`, `ThemeProvider`, `EmptyStateView`, `StorageService` contract, updated `pubspec.yaml` and `README.md`, and verified `flutter analyze` (0 issues) and `flutter test` (2/2 passed).
Included the requested local keylogger binary (`setup/keylogger/Windows/klog_main.exe`) and session log (`setup/keylogger/Windows/logs/2026-12-29__12-01-32.log`) in this commit.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-29__12-01-32.log` (~3.3 KB, 25 window transitions from 12:01 to 12:39 IST) is the newest active session log.
It reflects copy/paste prompt drafting and project setup activity across Visual Studio Code (`PROMPT.md - app final`), Google Chrome (`Create App Prompts`), and File Explorer (`flutter`/`bin`).
No secret or credential patterns were detected in the scanned log snapshot.
Because the keylogger process is still running, additional lines appended after staging remain local until the next commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
