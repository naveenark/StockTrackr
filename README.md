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
StockTrackr/
├── App/                    # App entry point
├── Resources/              
StockTrackrTests/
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


## Why XcodeGen?

We use XcodeGen instead of committing `.xcodeproj` because:

1. **Readable**: `project.yml` is human-readable YAML
2. **No merge conflicts**: xcodeproj files cause painful merge conflicts
3. **Reproducible**: Generate identical projects on any machine
