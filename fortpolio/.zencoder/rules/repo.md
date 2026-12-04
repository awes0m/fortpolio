# Repository Overview

## Project Structure
- **lib/**: Main Flutter source code, including pages, widgets, providers, utilities, and theme configuration.
- **assets/**: Static resources such as images used throughout the application.
- **android/**, **ios/**, **linux/**, **macos/**, **web/**, **windows/**: Platform-specific Flutter scaffolding and configuration.
- **test/**: Flutter widget and unit tests.
- **build/**: Generated build artifacts (usually regenerated and not edited manually).

## Key Flutter Entry Points
- **lib/main.dart**: Application entry point configuring routing, state management, and theme.
- **lib/pages/**: Core UI screens (e.g., landing page, detail pages).
- **lib/widgets/**: Reusable components (e.g., `WalkmanAlbum`).
- **lib/providers/**: Riverpod providers for state management (e.g., gallery filtering).
- **lib/models/**: Data models such as `GalleryItem` and related enums.

## State Management & Dependencies
- **flutter_riverpod**: Primary state management solution across pages and widgets.
- **Material Design**: Flutter `MaterialApp`, theming, and components are heavily utilized.
- **Custom Providers**: `gallery_provider.dart` exposes filters and item lists consumed by multiple pages.

## Theming & Utilities
- **lib/theme/app_theme.dart**: Centralized theme configuration (colors, typography).
- **lib/utils/**: Shared helper functions and constants used across the UI.

## Build & Configuration Files
- **pubspec.yaml**: Declares Flutter dependencies, assets, and fonts.
- **analysis_options.yaml**: Static analysis and lint rules for the project.

## Notable UI Concepts
- Landing page currently combines a Walkman-style carousel for desktop and a grid layout for mobile.
- Detail pages for apps and paintings provide deeper dives into gallery items.

Use this overview to quickly locate relevant files when modifying features or fixing bugs.