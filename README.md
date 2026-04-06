# StockTrackr

A real-time stock price tracking iOS app built with SwiftUI and Swift 6.

## Requirements

- macOS 14.0+
- Xcode 15.0+
- iOS 17.0+ deployment target

## Quick Start

```bash
# 1. Install dependencies (Homebrew, Mint, tools)
make setup

# 2. Generate Xcode project and open
make open
```

## Project Structure

```
StockPriceTracker/
├── App/                    # App entry point
├── Core/
│   ├── Configuration/      # App configuration, environment, region
│   ├── DI/                 # Dependency injection container
│   ├── Extensions/         # Swift extensions
│   ├── Networking/         # Network monitor, retry policies
├── Data/
│   ├── DataSources/        # Local data sources
│   ├── Repositories/       # Repository implementations
│   └── WebSocket/          # WebSocket service
├── Domain/
│   ├── Entities/           # Business models
│   ├── Protocols/          # Repository protocols
│   └── UseCases/           # Business logic
├── Presentation/
│   ├── Components/         # Reusable UI components
│   ├── Coordinator/        # Navigation coordinator
│   └── Screens/            # View + ViewModel pairs
└── Resources/
    ├── Assets.xcassets     # Images and colors
    ├── Info.plist          # App configuration
    └── Localizable.xcstrings # Localized strings
```

## Available Commands

| Command | Description |
|---------|-------------|
| `make setup` | Install dependencies (Homebrew, Mint, tools) |
| `make project` | Generate Xcode project from project.yml |
| `make open` | Generate and open project in Xcode |
| `make clean-project` | Clean and regenerate project |
| `make build` | Build the project |
| `make test` | Run unit tests |
| `make formatter` | Run SwiftFormat and SwiftLint |
| `make analyze` | Run Periphery to find unused code |
| `make install-hooks` | Install Git hooks |
| `make clean` | Remove generated files |

## Tools Used

| Tool | Version | Purpose |
|------|---------|---------|
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | 2.43.0 | Generate Xcode project from YAML |
| [SwiftLint](https://github.com/realm/SwiftLint) | 0.59.0 | Lint Swift code |
| [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) | 0.55.2 | Format Swift code |
| [Periphery](https://github.com/peripheryapp/periphery) | 3.2.0 | Detect unused code |
| [xcstrings-tool](https://github.com/liamnichols/xcstrings-tool) | 1.2.0 | Type-safe localized strings (Homebrew) |
| [Mint](https://github.com/yonaskolb/Mint) | latest | Swift tool package manager |

## Architecture

This project follows **Clean Architecture** with:

- **Presentation Layer**: SwiftUI Views + ViewModels (MVVM)
- **Domain Layer**: Use Cases + Entities + Protocols
- **Data Layer**: Repositories + Data Sources + Services

## Features

- Real-time stock price updates via WebSocket
- Localization support (English, Spanish, Arabic, Hebrew)
- RTL language support
- Swift 6 strict concurrency
- Unit tests with Swift Testing framework

## Localization

The app uses **String Catalogs** (`.xcstrings`) with [xcstrings-tool](https://github.com/liamnichols/xcstrings-tool) SPM plugin for type-safe string access. Supported languages:

- English (en) - Base
- Spanish (es)
- Arabic (ar) - RTL
- Hebrew (he) - RTL

### Usage

```swift
// SwiftUI Text
Text(.localizable(.appTitle))

// String conversion
String(localizable: .connectionStatusConnected)
```

### RTL Support

RTL detection uses the system `Locale.Language.characterDirection` API instead of hardcoded language lists. This ensures proper support for any RTL language the system recognizes.

### Adding New Strings

1. Add keys to `Localizable.xcstrings` in Xcode's String Catalog editor
2. Build the project - xcstrings-tool generates type-safe accessors automatically
3. Use via `.localizable(.yourNewKey)` syntax

## Conventional Commits

This project uses [Conventional Commits](https://www.conventionalcommits.org/). Commit messages must follow this format:

```
type(scope): subject

# Examples:
feat(auth): add biometric authentication
fix(websocket): resolve connection timeout
docs: update README
```

Git hooks are installed automatically during setup to validate commit messages.

## Code Quality

### Linting & Formatting

```bash
# Auto-fix all issues
make formatter

# Or run individually:
make format-fix  # SwiftFormat only
make lint-fix    # SwiftLint only
```

### Dead Code Analysis

```bash
make analyze
```

## Why XcodeGen?

We use XcodeGen instead of committing `.xcodeproj` because:

1. **Readable**: `project.yml` is human-readable YAML
2. **No merge conflicts**: xcodeproj files cause painful merge conflicts
3. **Reproducible**: Generate identical projects on any machine
