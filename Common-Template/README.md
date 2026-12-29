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
│   │   ├── constants/              # Design tokens, app constants, routes, Material 3 themes
│   │   │   ├── app_colors.dart
│   │   │   ├── app_constants.dart
│   │   │   ├── app_routes.dart
│   │   │   ├── app_theme.dart
│   │   │   └── constants.dart
│   │   ├── models/                 # Immutable domain models
│   │   │   ├── file_item.dart
│   │   │   └── models.dart
│   │   ├── providers/              # State management (ChangeNotifier)
│   │   │   ├── theme_provider.dart
│   │   │   └── providers.dart
│   │   ├── screens/                # Full-page feature screens
│   │   │   ├── home_screen.dart
│   │   │   └── screens.dart
│   │   ├── services/               # Storage & platform service contracts
│   │   │   ├── storage_service.dart
│   │   │   └── services.dart
│   │   └── widgets/                # Reusable UI components
│   │       ├── empty_state_view.dart
│   │       └── widgets.dart
│   ├── test/
│   │   └── widget_test.dart        # Starter widget smoke tests
│   └── pubspec.yaml                # Dependencies & bundled asset registration
├── assets/                         # Repository documentation assets
│   └── screenshots/                # Development screenshots (01-..., 02-...)
├── apk/                            # Release APK / AAB output directory
├── setup/                          # Agent instructions, commit skill & Windows keylogger
├── CHANGELOG.md                    # Commit-by-commit progression log
├── opencode.json                   # OpenCode skill & command wiring
└── PROMPT.md                       # 5-step project build prompt
```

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

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

## Existing Template Files Preserved

- `Source-Code/README.md`, `assets/README.md`, `apk/README.md`
- `setup/` (including `AGENTS.md`, `COMMIT_COMMAND.md`, `.agents/` skill, and Windows keylogger)
- `CHANGELOG.md`, `opencode.json`, `PROMPT.md`, `.gitignore`
