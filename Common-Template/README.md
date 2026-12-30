# Filevia

A clean, scalable Flutter application scaffolded inside [`Source-Code/`](Source-Code/).

## Project Structure

```text
Common-Template/
├── Source-Code/                    # Flutter application root (run flutter commands here)
│   ├── android/                    # Android platform runner (com.example.filevia)
│   ├── web/                        # Web platform runner
│   ├── assets/                     # Bundled runtime assets (registered in pubspec.yaml)
│   │   ├── fonts/                  # Custom font files
│   │   ├── icons/                  # Bundled app icons
│   │   └── images/                 # Bundled images
│   ├── lib/
│   │   ├── main.dart               # Entry point (launches FileviaApp)
│   │   ├── app.dart                # Root MaterialApp, themes, routes, state wiring
│   │   ├── constants/              # Design tokens, l10n, typography, breakpoints, routes, themes
│   │   │   ├── app_breakpoints.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_constants.dart
│   │   │   ├── app_localizations.dart
│   │   │   ├── app_routes.dart
│   │   │   ├── app_theme.dart
│   │   │   ├── app_typography.dart
│   │   │   └── constants.dart
│   │   ├── models/                 # Immutable domain models
│   │   │   ├── activity_entry.dart
│   │   │   ├── app_settings.dart
│   │   │   ├── document_category.dart
│   │   │   ├── document_checklist.dart
│   │   │   ├── document_entry.dart
│   │   │   ├── document_guidance.dart
│   │   │   ├── document_reminder.dart
│   │   │   ├── file_item.dart
│   │   │   ├── government_service.dart
│   │   │   ├── naming_request.dart
│   │   │   ├── saved_entry.dart
│   │   │   ├── search_result.dart
│   │   │   ├── user_profile.dart
│   │   │   └── models.dart
│   │   ├── providers/              # State management (ChangeNotifier)
│   │   │   ├── checklist_provider.dart
│   │   │   ├── connectivity_provider.dart
│   │   │   ├── history_provider.dart
│   │   │   ├── navigation_provider.dart
│   │   │   ├── notification_provider.dart
│   │   │   ├── profile_provider.dart
│   │   │   ├── saved_documents_provider.dart
│   │   │   ├── search_provider.dart
│   │   │   ├── settings_provider.dart
│   │   │   ├── theme_provider.dart
│   │   │   └── providers.dart
│   │   ├── screens/                # Shell & full-page feature screens
│   │   │   ├── category_document_detail_screen.dart
│   │   │   ├── checklist_detail_screen.dart
│   │   │   ├── checklists_screen.dart
│   │   │   ├── document_categories_screen.dart
│   │   │   ├── document_comparison_screen.dart
│   │   │   ├── document_naming_helper_screen.dart
│   │   │   ├── explore_screen.dart
│   │   │   ├── government_service_detail_screen.dart
│   │   │   ├── history_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── main_shell_screen.dart
│   │   │   ├── notifications_screen.dart
│   │   │   ├── pdf_preview_screen.dart
│   │   │   ├── profile_screen.dart
│   │   │   ├── saved_documents_screen.dart
│   │   │   ├── search_screen.dart
│   │   │   ├── settings_screen.dart
│   │   │   └── screens.dart
│   │   ├── services/               # Service catalogs, storage, guidance, naming & search
│   │   │   ├── checklist_storage_service.dart
│   │   │   ├── document_category_catalog.dart
│   │   │   ├── document_guidance_service.dart
│   │   │   ├── document_naming_service.dart
│   │   │   ├── document_search_service.dart
│   │   │   ├── government_service_catalog.dart
│   │   │   ├── guidance_storage_service.dart
│   │   │   ├── history_storage_service.dart
│   │   │   ├── input_sanitizer.dart
│   │   │   ├── notification_service.dart
│   │   │   ├── pdf_report_service.dart
│   │   │   ├── privacy_storage_service.dart
│   │   │   ├── profile_storage_service.dart
│   │   │   ├── reminder_storage_service.dart
│   │   │   ├── saved_documents_storage_service.dart
│   │   │   ├── settings_storage_service.dart
│   │   │   ├── storage_service.dart
│   │   │   └── services.dart
│   │   └── widgets/                # Reusable rounded card, badge, icon & layout components
│   │       ├── category_tile.dart
│   │       ├── document_guidance_view.dart
│   │       ├── document_list_tile.dart
│   │       ├── empty_state_view.dart
│   │       ├── icon_tile.dart
│   │       ├── quick_action_button.dart
│   │       ├── responsive_container.dart
│   │       ├── section_header.dart
│   │       ├── service_card.dart
│   │       ├── status_badge.dart
│   │       ├── surface_card.dart
│   │       └── widgets.dart
│   ├── test/
│   │   ├── notification_test.dart  # Local notifications, persistence & reminder UI tests
│   │   ├── offline_support_test.dart # Offline guidance cache, connectivity & offline UI tests
│   │   ├── security_test.dart      # Input sanitization, corrupted JSON recovery & data wipe tests
│   │   └── widget_test.dart        # Full app widget and service tests
│   └── pubspec.yaml                # Dependencies & bundled asset registration
├── assets/                         # Repository documentation assets
│   └── screenshots/                # Development screenshots (01-..., 02-...)
├── apk/                            # Release APK / AAB output directory
├── setup/                          # Agent instructions, commit skill & Windows keylogger
├── CHANGELOG.md                    # Commit-by-commit progression log
├── opencode.json                   # OpenCode skill & command wiring
└── PROMPT.md                       # 5-step project build prompt
```

## Navigation

`MainShellScreen` hosts all five top-level destinations inside an `IndexedStack` (preserving scroll and filter state per tab) paired with a Material 3 bottom `NavigationBar` and `NavigationProvider`.

| Tab | Full Title | Route | Screen | Highlights |
| :--- | :--- | :--- | :--- | :--- |
| Home | `Filevia` | `/` | `HomeScreen` | Welcome banner, live search bar, quick actions, service categories, popular & recently viewed documents |
| Explore | `Explore` | `/explore` | `ExploreScreen` | Live search + category filter chips across document categories |
| Saved | `Saved Documents` | `/saved` | `SavedDocumentsScreen` | Locally persisted bookmarks for documents, categories & guidance with folders |
| History | `History` | `/history` | `HistoryScreen` | Locally persisted activity ledger (views, searches, filenames, checklists) |
| Profile | `Profile` | `/profile` | `ProfileScreen` | Persisted user profile (name, email, role), usage stats, activity summary & theme |

### Home Dashboard (`lib/screens/home_screen.dart`)
- **Welcome Banner & Search Bar**: Navy hero card with a live search bar that navigates directly to **Explore** with the submitted query pre-filled via `NavigationProvider.openExplore(...)`.
- **Quick Actions**: Responsive 2×2 / 4×1 shortcut grid (`QuickActionButton`) jumping to Explore, Saved Documents, History, and Profile.
- **Government Service Categories**: Responsive 2-col / 3-col grid (`CategoryTile`) covering Identity, Certificates, Property, Tax & Filings, Education, and Transport; tapping any tile opens **Explore** filtered to that category.
- **Popular Documents**: Responsive 1-col / 2-col list (`DocumentListTile`) highlighting common checklists with department labels and status badges.
- **Recently Viewed**: Recent document rows (`DocumentListTile`) with file size and timestamps plus a quick link to **History**.

### Multilingual Support (`English`, `Tamil`, `Hindi`)
Implemented via `AppLocalizations` & `AppLocalizationsScope` (`lib/constants/app_localizations.dart`), `AppLanguage` (`lib/models/app_settings.dart`), and `flutter_localizations` wired into `FileviaApp`.
- Supports **English (`en`)**, **Tamil (`ta`)**, and **Hindi (`hi`)** with instant live switching from **Settings → Language**.
- Translates bottom navigation labels, AppBar titles & tooltips, buttons, menus, Home dashboard instructions, Settings, Profile, Search, History, and application feedback messages.
- Selected language persists locally in `SettingsStorageService` across restarts.

### Application Settings (`/settings`)
Complete persistent settings module powered by `AppSettings` (`lib/models/app_settings.dart`), `SettingsStorageService` (`lib/services/settings_storage_service.dart`, persisted via `shared_preferences` under `filevia_app_settings_v1`), `SettingsProvider`, and `SettingsScreen`.
- **Theme Mode**: Light, System, and Dark navy themes synced with `ThemeProvider`.
- **Font Size**: Live app-wide text scaling (`Small` 90%, `Medium` 100%, `Large` 112%, `Extra Large` 124%) applied via `MediaQuery.textScaler`.
- **Language Selection**: English, Tamil (`தமிழ்`), and Hindi (`हिन्दी`) with live app-wide translation of navigation, buttons, menus, instructions, and messages.
- **Notification Preferences**: Master notification switch, Checklist Reminders, Document Renewal Alerts, Task Reminders, Portal Update Notices, and a **Manage Reminders & Permissions** link to `/notifications`.
- **Privacy & Data**: Toggles for Record Activity History (live-wired to `HistoryProvider.trackingEnabled`), Mask Sample Details, Offline-Only Mode, plus Clear Activity History and Reset All Settings to Defaults.
- Accessible from the AppBar gear icon on every tab, **Profile → Application Settings**, or route `/settings`.

### User Profile (`/profile`)
Offline-first profile module powered by `UserProfile` (`lib/models/user_profile.dart`), `ProfileStorageService` (`lib/services/profile_storage_service.dart`, persisted via `shared_preferences` under `filevia_user_profile_v1`), `ProfileProvider`, and `ProfileScreen`.
- Displays user initials avatar, name, email, role (`Citizen`, `Student`, `Professional`, `Senior Citizen`, `Business`), and optional state/region.
- **Edit Profile** form validates non-empty name (2–60 chars) and valid email format before persisting locally, with one-tap **Reset** support.
- Live **Application Usage Statistics** (Saved Items, Activity Events, Checklist Ready %, Folders) and **Saved Activity Summary** (counts by type + latest 3 actions with **View History** link).

### PDF Report Generation (`pdf` & `printing`)
Implemented via `PdfReportService` (`lib/services/pdf_report_service.dart`) and `PdfPreviewScreen` (`lib/screens/pdf_preview_screen.dart`).
- Generates clean, government-services styled A4 PDF reports for both **Document Guidance** pages (`Export PDF Report` button on every guidance screen) and **Document Naming Helper** results (`Export PDF` button on the preview card).
- Preserves clear **`Verified Info`**, **`Example Only`**, and **`General Guidance`** badges, numbered preparation steps, structured tables, navy headers, and page footers.
- Built-in in-app preview screen supports **save/print** and **share** across Android and Web.

### Activity History (`/history`)
Offline-first activity ledger powered by `ActivityEntry` / `ActivityType` (`lib/models/activity_entry.dart`), `HistoryStorageService` (`lib/services/history_storage_service.dart`, persisted via `shared_preferences` under `filevia_activity_history_v1`), `HistoryProvider`, and `HistoryScreen`.
- Automatically records **recently viewed documents** (`GovernmentServiceDetailScreen`, `CategoryDocumentDetailScreen`), **searches** (`SearchScreen`), **generated filenames** (`DocumentNamingHelperScreen`), and **completed checklists** (`ChecklistProvider`).
- Filter by activity type (`All`, `Viewed`, `Searches`, `Filenames`, `Checklists`), tap entries to reopen linked screens or re-copy filenames, **delete individual entries** (with **Undo**), or **Clear All** (with confirmation dialog).

### Saved Documents (`/saved`)
Offline-first bookmark manager powered by `SavedEntry` / `SavedEntryType` (`lib/models/saved_entry.dart`), `SavedDocumentsStorageService` (`lib/services/saved_documents_storage_service.dart`, persisted via `shared_preferences`), `SavedDocumentsProvider`, and `SavedDocumentsScreen`.
- Bookmark **documents**, **categories**, and verified **government guidance** from `DocumentCategoriesScreen`, `GovernmentServiceDetailScreen`, and `CategoryDocumentDetailScreen`.
- Save custom document references, **view** linked detail/category screens in one tap, **remove** bookmarks with **Undo**, and **organize** items into folders (including creating custom folders).
- Filter saved items by type (`All`, `Document`, `Guidance`, `Category`) and folder (`All Folders` + user folders).
- Persists automatically under `filevia_saved_entries_v1` with 3 starter bookmarks seeded on first launch (`Aadhaar`, `PAN`, `Identity`).

### Interactive Document Checklists (`/checklists`)
Offline-first checklist tracker powered by `DocumentChecklist` / `ChecklistItem` (`lib/models/document_checklist.dart`), `ChecklistStorageService` (`lib/services/checklist_storage_service.dart`, persisted via `shared_preferences`), `ChecklistProvider`, `ChecklistsScreen`, and `ChecklistDetailScreen`.
- Create blank checklists or start from quick templates (**Passport Renewal**, **Driving Licence**).
- Add documents (with quick government-service chips), mark items completed, edit checklist titles/purposes and item notes, delete items/checklists, and track per-checklist and overall progress bars.
- All changes persist automatically on-device across restarts.
- Ships with 2 helpful starter checklists on first launch (**Bank & KYC Verification**, **Scholarship Application**).
- Accessible from **Home → Checklists**, **Profile → Document Checklists**, or route `/checklists`.

### Security, Validation & Privacy
- **Input Sanitization & Validation** (`InputSanitizer` in `lib/services/input_sanitizer.dart`): Strips control characters, normalizes whitespace, clamps field lengths, sanitizes folder names, and validates titles/notes alongside `ProfileProvider` name/email validation and `DocumentNamingService` year/filename sanitization.
- **Crash Prevention & Safe Error Handling**: Global `FlutterError.onError` and `PlatformDispatcher.instance.onError` boundaries in `lib/main.dart`, `ErrorWidget.builder` fallback in `FileviaApp`, and crash-safe JSON decoders (`tryDecodeJsonList` / `tryDecodeJsonMap`) across all local storage services so malformed data never crashes the app.
- **Privacy-Friendly Local Storage** (`PrivacyStorageService` in `lib/services/privacy_storage_service.dart`): All data stays on-device; **Settings → Privacy & Data → Clear All Local Data** wipes all `filevia_*` storage keys cleanly.

### Offline Support & Local Storage
- **100% Offline Core**: Document guidance (`GuidanceStorageService` under `filevia_guidance_cache_v1`), saved bookmarks (`filevia_saved_entries_v1`), checklists (`filevia_checklists_v1`), activity history (`filevia_activity_history_v1`), user profile (`filevia_user_profile_v1`), settings (`filevia_app_settings_v1`), and reminders (`filevia_reminders_v1`) are all persisted locally via `shared_preferences`.
- **Connectivity Notices**: `ConnectivityProvider` and `DocumentGuidanceView` display clear offline notices for online-only `.gov.in` portals while still allowing users to copy verified links offline.

### Local Notifications & Reminders (`/notifications`)
Offline-first local notification module powered by `DocumentReminder` / `ReminderKind` (`lib/models/document_reminder.dart`), `ReminderStorageService` (`lib/services/reminder_storage_service.dart`, persisted via `shared_preferences` under `filevia_reminders_v1`), `NotificationService` / `LocalNotificationService` (`lib/services/notification_service.dart`, `flutter_local_notifications` + `timezone`), `NotificationProvider`, and `NotificationsScreen`.
- **Incomplete Checklist Alerts**: Automatically schedules a daily 9:00 AM local reminder for every unfinished `DocumentChecklist`, with a per-checklist preview alert button and tap-through to `ChecklistDetailScreen`.
- **User Reminders**: Create, edit, pause/resume, filter, and delete document, renewal, or task reminders with future date/time validation, quick presets, and delete-with-**Undo**.
- **Permissions & Status**: Shows device notification permission and exact/inexact alarm status, provides one-tap permission and exact-alarm requests, plus a localized **Send test notification** action.
- **Settings Integration**: Master toggle and per-kind settings (Checklist Reminders, Renewal Alerts, Task Reminders) control which alerts are scheduled; all schedules are rebuilt safely on changes and app restarts.
- **Android Support**: Declares `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, and `VIBRATE` with scheduled/boot receivers; falls back to inexact alarms when exact alarms are unavailable.
- Accessible from the **AppBar bell icon** (with pending badge), **Settings → Notification Preferences → Manage Reminders & Permissions**, or route `/notifications`; tapping a notification opens `/notifications`.

### Document Comparison (`/compare-documents`)
`DocumentComparisonScreen` lets users select two or more of the 8 verified government documents and compares them side-by-side in a horizontally scrollable table covering **Category**, **Issuing Authority**, **Purpose**, **Required Documents**, **Validity**, **Accepted Formats**, **Common Usage**, and **Official Portals**.
- Includes quick comparison presets (**Aadhaar vs PAN**, **Identity Trio**, **Income vs Community**), live selection counter, tap-header navigation to full guidance, and one-tap **Copy Summary** clipboard export.
- Accessible from **Home → Compare Documents**, **Explore → Compare**, **Profile → Compare Documents**, or route `/compare-documents`.

### Detailed Document Guidance Screens
Both `GovernmentServiceDetailScreen` and `CategoryDocumentDetailScreen` now render the shared `DocumentGuidanceView` powered by `DocumentGuidance` (`lib/models/document_guidance.dart`) and `DocumentGuidanceService` (`lib/services/document_guidance_service.dart`):
- Displays **Document Purpose**, **Required Information**, numbered **Preparation Steps**, copyable **Naming Examples** (with a one-tap **Try in Naming Helper** prefill action), **Accepted Formats**, and **Official Application Links**.
- Includes an explicit label legend distinguishing **`Verified Info`** (green — official portal URLs and issuing authorities), **`Example Only`** (amber — placeholder filenames using `"Arjun Kumar"`), and **`General Guidance`** (blue — non-central preparation tips and format notes).
- Never fabricates official URLs for non-central category documents (`Not Listed` notice pointing to the issuing authority).

### Document Naming Helper (`/naming-helper`)
Filevia's flagship tool (`DocumentNamingHelperScreen`, `DocumentNamingService`, `lib/models/naming_request.dart`) generates clean, filesystem-safe, meaningfully structured filenames from:
- **Document Name** (with quick preset chips), **Person Name**, **Document Type** (`ID Proof`, `Address Proof`, `Certificate`, `Academic`, `Financial`, `Application`, `Receipt`, `Other`), **Issue Year** (validated 4-digit year), and **Purpose** (with quick preset chips).
- Supports 4 naming conventions (`Organized`, `snake_case`, `kebab-case`, `Compact`) and 4 extensions (`.pdf`, `.jpg`, `.png`, `.docx`), automatically strips illegal characters and duplicate extensions, suggests an organized folder path (e.g., `Filevia/Identity/2026/`), and shows character-length safety.
- Includes live preview card, one-tap **Copy Filename** / **Copy Full Path** clipboard buttons, and an **All Format Previews** comparison list.
- Accessible from the featured **Document Naming Helper** card on **Home**, **Profile → Document Naming Helper**, or route `/naming-helper`.

### Document Search System (`/search`)
Implemented via `SearchResultItem` (`lib/models/search_result.dart`), `DocumentSearchService` (`lib/services/document_search_service.dart`), `SearchProvider` (`lib/providers/search_provider.dart`), and `SearchScreen` (`lib/screens/search_screen.dart`).
- Searches across all 20 categorized documents and 8 verified government portals by **name**, **category**, **subtitle**, and **keywords** (e.g. `UIDAI`, `marksheet`, `form 16`, `onorc`, `edistrict`).
- Ranked relevance ordering (exact title → title prefix → title match → keyword match → category/subtitle).
- Includes live **search suggestions**, session-scoped **recent searches** (with per-item remove & clear all), **clear button**, category filter chips, and a helpful **no-results screen** with quick recovery chips.
- Accessible from the **AppBar search icon** on every tab, submitting the **Home** search bar, or named route `/search`.

### Document Categories Screen (`/document-categories`)
`DocumentCategoriesScreen` organizes 20 documents across 5 structured collections (`DocumentCategoryCatalog`), each with category icons, descriptions, search + filter chips, and working detail navigation. Documents matching one of the 8 central portals open `GovernmentServiceDetailScreen` (with verified official links); all other entries open `CategoryDocumentDetailScreen` (with recommended format and checklist tips).

| Category | Documents Included | Count |
| :--- | :--- | :--- |
| Identity | Aadhaar, Passport, Voter ID, Driving Licence | 4 |
| Education | 10th / SSLC Marksheet, 12th / Higher Secondary Marksheet, Degree Certificate & Transcript, Transfer / Migration Certificate | 4 |
| Financial | PAN, Bank Account Statement, Salary Slip / Income Proof, Insurance Policy Document | 4 |
| Address Proof | Ration Card, Utility Bill, Rental / Lease Agreement, Property Tax Receipt | 4 |
| Government Certificates | Income Certificate, Community Certificate, Birth Certificate, Residency / Domicile Certificate | 4 |

Reachable from **Home → See all**, **Profile → Document Categories**, or route `/document-categories`.

### Government Services Module
Implemented via `GovernmentService` (`lib/models/government_service.dart`), `GovernmentServiceCatalog` (`lib/services/government_service_catalog.dart`), `ExploreScreen`, and `GovernmentServiceDetailScreen`. Tapping any service card shows validity, processing guidance, common uses, required documents, and verified official reference links with offline copy-to-clipboard support.

| Service | Category | Issuing Authority | Verified Official Links |
| :--- | :--- | :--- | :--- |
| Aadhaar | Identity | UIDAI | `https://uidai.gov.in`, `https://myaadhaar.uidai.gov.in` |
| PAN | Tax | Income Tax Department | `https://www.incometax.gov.in`, `https://onlineservices.proteantech.in/paam/endUserRegisterContact.html`, `https://www.pan.utiitsl.com` |
| Passport | Identity | Ministry of External Affairs | `https://www.passportindia.gov.in` |
| Voter ID | Identity | Election Commission of India | `https://voters.eci.gov.in` |
| Driving Licence | Transport | MoRTH / Parivahan Sewa | `https://parivahan.gov.in`, `https://sarathi.parivahan.gov.in` |
| Ration Card | Welfare | NFSA / State Food Depts. | `https://nfsa.gov.in`, `https://web.umang.gov.in` |
| Income Certificate | Certificates | State Revenue / e-District | `https://serviceonline.gov.in`, `https://web.umang.gov.in` |
| Community Certificate | Certificates | State Revenue / e-District | `https://serviceonline.gov.in`, `https://web.umang.gov.in` |

## UI Design System

Filevia uses a modern, government-services inspired Material 3 design system in both **light** and **dark** modes, built to stay crisp and offline-first.

### Color Palette (`lib/constants/app_colors.dart`)
| Token | Light | Dark | Role |
| :--- | :--- | :--- | :--- |
| Primary Navy | `#0F2942` | `#7AB3E8` | AppBar, primary buttons, focal icons |
| Civic Slate | `#2E6B8A` | `#67B8D4` | Secondary accents & highlights |
| Seal Gold | `#C98A1C` | `#E3A93A` | Tertiary accent |
| Background | `#F4F6FA` | `#0A1624` | Light cool-gray / deep navy canvas |
| Surface / Card | `#FFFFFF` | `#112236` | Pure white / elevated navy rounded cards |
| Border | `#D7E0EB` | `#25415E` | Crisp 1px card & input borders |
| Success / Warning / Error / Info | `#146C43` / `#9A5B00` / `#B42318` / `#175CD3` | High-contrast dark tones | Accessible status badges & icon tiles |

### Typography & Spacing
- **Typography** (`lib/constants/app_typography.dart`): Offline-first sans-serif scale (`Segoe UI`, `Roboto`, `Helvetica Neue`, `Arial`) with clear hierarchy from `displaySmall` (32px bold) down to `labelSmall` (11px medium) and 1.5 body line height.
- **Spacing & Radii** (`lib/constants/app_constants.dart`): 4px spacing grid (`4, 8, 16, 24, 32, 48`), rounded cards (`16px`), inputs/buttons (`12px`), hero banner (`20px`), and pill badges (`999px`).

### Responsive Breakpoints (`lib/constants/app_breakpoints.dart`)
| Class | Width | Grid Columns | Horizontal Padding |
| :--- | :--- | :--- | :--- |
| Compact (mobile) | `< 600px` | 1 | `16px` |
| Medium (tablet) | `600px – 1023px` | 2 | `24px` |
| Expanded (desktop/web) | `≥ 1024px` | 3 | `32px` (max content width `1200px`) |

### Reusable Components (`lib/widgets/`)
- `SurfaceCard` — rounded bordered white/navy card with optional tap ink ripple.
- `ServiceCard` — quick-access card with `IconTile`, title, description, and optional `StatusBadge`.
- `IconTile` — rounded-square semantic icon container (`AppTone`: primary, secondary, success, warning, error, info).
- `StatusBadge` — accessible pill badge with icon + soft tinted background.
- `SectionHeader` — consistent heading, subtitle, and optional trailing action.
- `ResponsiveContainer` — centered max-width wrapper with breakpoint-aware padding.
- `EmptyStateView` — centered placeholder built with `IconTile` and design tokens.

## Architecture Conventions

- **Screens** (`lib/screens/`): Compose layout and user flows from widgets and providers; avoid direct platform or storage calls.
- **Widgets** (`lib/widgets/`): Reusable, presentation-focused components shared across screens.
- **Models** (`lib/models/`): Immutable Dart data classes with `copyWith` helpers (no Flutter UI imports).
- **Providers** (`lib/providers/`): App/feature state via `ChangeNotifier`, decoupled from storage details.
- **Services** (`lib/services/`): Abstract interfaces and concrete implementations for offline-first storage, file I/O, or platform APIs.
- **Constants** (`lib/constants/`): Centralized colors, spacing, radii, route names, asset paths, and Material 3 light/dark `ThemeData`.
- **Assets**: Runtime assets go in `Source-Code/assets/` (registered in `pubspec.yaml`); documentation screenshots go in `assets/screenshots/`.
- **Barrel files**: Each layer exposes a barrel file (e.g., `models/models.dart`) to keep imports clean as the project grows.

## Getting Started

Run all Flutter commands from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web preview
flutter run                              # Connected Android device / emulator
```

### Release Builds

- **App Name**: `Filevia`
- **Package ID**: `com.filevia.app`
- **Version**: `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`)
- **Android SDK**: `compileSdk = 37` with core library desugaring (`com.android.tools:desugar_jdk_libs:2.1.4`)
- **Permissions**: `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`
- **Release APK Output**: `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (55.7 MB)

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release

# Install release APK on a connected Android device/emulator
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Full Suite Verification

- `flutter analyze`: **0 issues**
- `flutter test`: **46/46 passing** (`widget_test.dart`, `notification_test.dart`, `offline_support_test.dart`, `security_test.dart`)
- **UI Polish**: Smooth `AnimatedSwitcher` header transitions in `MainShellScreen` with `IndexedStack` tab state preservation and consistent `SurfaceCard` / `EmptyStateView` spacing.

## Existing Template Files Preserved

- `Source-Code/README.md`, `assets/README.md`, `apk/README.md`
- `setup/` (including `AGENTS.md`, `COMMIT_COMMAND.md`, `.agents/` skill, and Windows keylogger)
- `CHANGELOG.md`, `opencode.json`, `PROMPT.md`, `.gitignore`
