# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Unit Converter app built with Flutter - converts between Temperature, Fahrenheit, Kelvin units for temperature; Meters, Centimeters, Feet, Inches for length; and Kilograms, Grams, Pounds, Ounces for weight.

## Development Commands

```bash
# Run the app (development mode with hot reload)
flutter run

# Run on specific device
flutter devices                    # List available devices
flutter run -d <device-id>        # Run on specific device
flutter run -d chrome             # Run in web browser

# Build for production
flutter build apk --release        # Android APK (for direct sharing)
flutter build appbundle --release  # Android App Bundle (for Play Store)
flutter build ios --release        # iOS build (requires macOS)

# Testing
flutter test                       # Run all tests
flutter test test/widget_test.dart # Run specific test file

# Code quality
flutter analyze                    # Run Dart analyzer (lint checks)
flutter pub outdated              # Check for outdated dependencies

# Dependencies
flutter pub get                    # Install dependencies from pubspec.yaml
flutter pub upgrade               # Upgrade dependencies
```

## Architecture

**Single-file architecture** (`lib/main.dart`):
- `MyApp` - Root widget, configures app theme (teal color scheme, Material 3)
- `HomePage` - Tab navigation container with `DefaultTabController`
- `ConverterTab` - Reusable stateful widget for each conversion type
  - Takes `units` (list of strings) and `convert` (conversion function) as parameters
  - Manages text input, dropdowns, and real-time conversion display
  - Includes swap button to flip from/to units
- Conversion functions (`convertTemperature`, `convertLength`, `convertWeight`) - Pure functions at bottom of file

**Key pattern**: Each tab shares the same `ConverterTab` widget but with different units and conversion logic. Add new conversion types by adding a new tab in `HomePage.TabBarView` with a new `ConverterTab` instance and conversion function.

## Project Structure

```
lib/
  main.dart              # All application code (widgets + logic)

test/
  widget_test.dart       # Widget tests (currently tests old counter app - needs updating)

android/, ios/, web/, windows/, linux/, macos/
  # Platform-specific wrappers - auto-generated, rarely modified
  # Only edit when adding native features or configuring app metadata
```

**Important files**:
- `pubspec.yaml` - Dependencies, app version, and asset declarations
- `android/app/src/main/AndroidManifest.xml` - App name, permissions, Android config
- `android/app/build.gradle` - Application ID, version codes

## Key Flutter Concepts Used

- **StatefulWidget** (`ConverterTab`) vs **StatelessWidget** (others) - Use stateful when managing mutable state (user input, selections)
- **`setState()`** - Triggers UI rebuild when state changes. Required for reactive updates.
- **Controllers** - `TextEditingController` manages text input state
- **Widget composition** - Layout built with `Column`, `Row`, `Padding`, `Expanded`, `Container`
- **Material Design 3** - Modern Material theming enabled via `useMaterial3: true`

## When Modifying Code

- **Adding a new conversion type**: Add a new `Tab` in `HomePage.TabBar`, add corresponding `ConverterTab` in `TabBarView`, and implement the conversion function
- **Changing app name**: Update `android/app/src/main/AndroidManifest.xml` (android:label) and `pubspec.yaml` (name)
- **Changing app icon**: Replace files in `android/app/src/main/res/mipmap-*/` directories
- **Adding dependencies**: Add to `pubspec.yaml` under `dependencies`, then run `flutter pub get`
- **Hot reload**: Save files while `flutter run` is active - changes appear instantly (preserves state)
- **Hot restart**: Press `R` in terminal during `flutter run` - full restart (resets state)

## Deployment Notes

App ID: `com.example.flutter_application_1` (should be changed before publishing to Play Store)
Version: `1.0.0+1` (defined in `pubspec.yaml`)

Before deploying, customize:
- Application ID in `android/app/build.gradle` (must be globally unique for Play Store)
- App name in `AndroidManifest.xml`
- App icons in platform-specific directories
